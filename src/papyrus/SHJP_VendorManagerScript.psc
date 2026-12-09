ScriptName SHJP_VendorManagerScript extends Quest
{ Sam's Horizon Jobs Pack Vendor Management
  QUST SHJP_VendorManager

  Detects if Workshop Framework is available. If so, register the vendors via RegisterCustomVendor.
  Without WSFW, they're regular degular.

  SPDX-FileCopyrightText: 2026 Samantha Quinones <ieatkillerbees@gmail.com>
  SPDX-License-Identifier: MIT
}

; props
GlobalVariable Property SHJP_WSFWInstalled Auto Const Mandatory
FormList[] Property VendorChestLists Auto Const Mandatory
Faction[] Property VendorFactions Auto Const Mandatory
Keyword Property VendorFoodKeyword Auto Const Mandatory

; consts
String Property sWSFWPlugin = "WorkshopFramework.esm" AutoReadOnly
Int Property iWorkshopParentID = 0x0002058E AutoReadOnly ; WorkshopParent [QUST:0002058E] in Fallout4.esm

; Must match sCustomVendorID set in each custom station's WorkshopObjectScript VMAD.
String[] Function GetVendorIDs()
	String[] ids = new String[4]
	ids[0] = "SHJP_Butcher"
	ids[1] = "SHJP_Fishmonger"
	ids[2] = "SHJP_Grocer"
	ids[3] = "SHJP_Baker"
	Return ids
EndFunction

; events
Event OnQuestInit()
	RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
	Refresh()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
	Refresh()
EndEvent

; Vendor manager

Function Refresh()
	Bool bWSFW = Game.IsPluginInstalled(sWSFWPlugin)
	If bWSFW
		SHJP_WSFWInstalled.SetValue(1.0)
		RegisterVendors()
		WorkshopParentScript kParent = GetWorkshopParentTyped()
		If kParent
			RegisterForCustomEvent(kParent, "WorkshopActorAssignedToWork")
		EndIf
	Else
		SHJP_WSFWInstalled.SetValue(0.0)
	EndIf
	Debug.Trace(Self + " SHJP vendors: WSFW installed = " + bWSFW)
EndFunction

Function RegisterVendors()
	Quest kParentQuest = Game.GetFormFromFile(iWorkshopParentID, "Fallout4.esm") as Quest
	ScriptObject kWSFWParent = None
	If kParentQuest
		kWSFWParent = kParentQuest.CastAs("WorkshopParentScript")
	EndIf
	If !kWSFWParent
		Debug.Trace(Self + " SHJP vendors: WorkshopParentScript not found, skipping registration", 1)
		Return
	EndIf
	Debug.Trace(Self + " SHJP vendors: WorkshopParentScript resolved = " + kWSFWParent)

	String[] ids = GetVendorIDs()
	Debug.Trace(Self + " SHJP vendors: IDs=" + ids.Length + ", chest lists=" + VendorChestLists.Length + ", factions=" + VendorFactions.Length)
	If VendorChestLists.Length != ids.Length || VendorFactions.Length != ids.Length
		Debug.Trace(Self + " SHJP vendors: property arrays do not match vendor ID count, skipping", 2)
		Return
	EndIf

	Int i = 0
	While i < ids.Length
		; WSFW: RegisterCustomVendor(String aCustomVendorID, FormList aVendorContainerList,
		;                            Keyword aVendorKeyword, Faction aCustomVendorFaction)
		Var[] kArgs = new Var[4]
		kArgs[0] = ids[i]
		kArgs[1] = VendorChestLists[i]
		kArgs[2] = VendorFoodKeyword
		kArgs[3] = VendorFactions[i]
		Debug.Trace(Self + " SHJP vendors: registering index=" + i + " id=" + ids[i] + " chestList=" + VendorChestLists[i] + " keyword=" + VendorFoodKeyword + " faction=" + VendorFactions[i])
		kWSFWParent.CallFunction("RegisterCustomVendor", kArgs)
		Debug.Trace(Self + " SHJP vendors: registration call returned for id=" + ids[i])
		i += 1
	EndWhile
EndFunction

; The WSFW custom-vendor branch only ever links VendorContainerKeywords[0..2].
; Vanilla-branch assignments (e.g. Z auto-assign to a Horizon mat) can leave
; special containers linked at [3..4] (VendorContainerKeyword04/05), which then
; show up as generic stock in the trade menu. Clear them for actors on SHJP mats.
WorkshopParentScript Function GetWorkshopParentTyped()
	Quest kParentQuest = Game.GetFormFromFile(iWorkshopParentID, "Fallout4.esm") as Quest
	If kParentQuest
		Return (kParentQuest as WorkshopParentScript)
	EndIf
	Return None
EndFunction

Event WorkshopParentScript.WorkshopActorAssignedToWork(WorkshopParentScript akSender, Var[] akArgs)
	If akArgs && akArgs.Length > 2
		WorkshopObjectScript kObject = akArgs[0] as WorkshopObjectScript
		Actor kActor = akArgs[2] as Actor
		If kObject && kActor
			Int iJob = VendorJobIndex(kObject)
			If iJob >= 0
				ClearSpecialVendorLinks(kActor)
				Faction kWorkshopDialogueFaction = Game.GetFormFromFile(0x0C8608, "Fallout4.esm") as Faction
				If kWorkshopDialogueFaction && !kActor.IsInFaction(kWorkshopDialogueFaction)
					kActor.AddToFaction(kWorkshopDialogueFaction)
					Debug.Trace(Self + " SHJP vendors: added WorkshopDialogueFaction to " + kActor)
				EndIf
			EndIf
		EndIf
	EndIf
EndEvent

Function ClearSpecialVendorLinks(Actor kActor)
	Keyword kKw04 = Game.GetFormFromFile(0x001102FD, "Fallout4.esm") as Keyword
	Keyword kKw05 = Game.GetFormFromFile(0x001BBC94, "Fallout4.esm") as Keyword
	If kKw04
		kActor.SetLinkedRef(None, kKw04)
	EndIf
	If kKw05
		kActor.SetLinkedRef(None, kKw05)
	EndIf
	Debug.Trace(Self + " SHJP vendors: cleared stale special vendor links for " + kActor)
EndFunction

Int Function VendorJobIndex(ObjectReference kObj)
	ScriptObject kObjScript = kObj.CastAs("WorkshopObjectScript")
	If !kObjScript
		Return -1
	EndIf
	String sVendorID = kObjScript.CallFunction("GetVendorID", new Var[0]) as String
	String[] ids = GetVendorIDs()
	Int v = 0
	While v < ids.Length
		If sVendorID == ids[v]
			Return v
		EndIf
		v += 1
	EndWhile
	Return -1
EndFunction

ObjectReference Function FindSHJPVendorMat(WorkshopScript kWorkshop, Actor kActor)
	ObjectReference[] kOwned = kWorkshop.GetWorkshopOwnedObjects(kActor)
	If !kOwned
		Return None
	EndIf
	Int o = 0
	While o < kOwned.Length
		If kOwned[o] && VendorJobIndex(kOwned[o]) >= 0
			Return kOwned[o]
		EndIf
		o += 1
	EndWhile
	Return None
EndFunction