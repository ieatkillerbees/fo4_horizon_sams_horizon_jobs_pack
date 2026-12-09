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
Int Property iZWorkshopManagerID = 0x0000268C AutoReadOnly ; Z_WorkshopManager [QUST] in Z_Architect.esm

; Workshop trade level (Z_WorkshopManager.GetWorkshopLevelTrade) needed to unlock the L1 / L2 stock
; on a vendor whose mat is below that level.
Int Property iTradeLevelForL1 = 3 Auto Const
Int Property iTradeLevelForL2 = 6 Auto Const

Struct GateVendor
	Actor VendorActor
	WorkshopScript Workshop
	Int VendorIndex
	Int MatLevel ; the mat's own VendorLevel; chests at or below it are linked by WSFW
EndStruct

Struct GateChests
	WorkshopScript Workshop
	Int VendorIndex
	ObjectReference ChestL1
	ObjectReference ChestL2
EndStruct

GateVendor[] kGateVendors
GateChests[] kGateChests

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
			RegisterForCustomEvent(kParent, "WorkshopDailyUpdate")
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
		; Leave the faction blank so WSFW supplies WorkshopVendorFactionMisc. Tested in game:
		; per-vendor SHJP factions remove vendor dialogue.
		Faction kVendorFaction = None
		kArgs[3] = kVendorFaction
		Debug.Trace(Self + " SHJP vendors: registering index=" + i + " id=" + ids[i] + " chestList=" + VendorChestLists[i] + " keyword=" + VendorFoodKeyword + " faction=WSFW default")
		kWSFWParent.CallFunction("RegisterCustomVendor", kArgs)
		Debug.Trace(Self + " SHJP vendors: registration call returned for id=" + ids[i])
		i += 1
	EndWhile
EndFunction

WorkshopParentScript Function GetWorkshopParentTyped()
	Quest kParentQuest = Game.GetFormFromFile(iWorkshopParentID, "Fallout4.esm") as Quest
	If kParentQuest
		Return (kParentQuest as WorkshopParentScript)
	EndIf
	Return None
EndFunction

Event WorkshopParentScript.WorkshopActorAssignedToWork(WorkshopParentScript akSender, Var[] akArgs)
	Debug.Trace(Self + " SHJP gate: assigned event args=" + akArgs)
	If !akArgs || akArgs.Length < 3
		Return
	EndIf
	WorkshopObjectScript kObj = akArgs[0] as WorkshopObjectScript
	WorkshopScript kWS = akArgs[1] as WorkshopScript
	Actor kActor = akArgs[2] as Actor
	If !kObj || !kWS || !kActor
		Return
	EndIf
	If kGateVendors == None
		kGateVendors = new GateVendor[0]
	EndIf
	Int iVendor = GetMatVendorIndex(kObj)
	Int iTracked = kGateVendors.FindStruct("VendorActor", kActor)
	If iVendor < 0
		; settler moved to a non-SHJP job: drop our extra chests
		If iTracked >= 0
			Untrack(akSender, iTracked)
		EndIf
		Return
	EndIf
	ClearSpecialVendorLinks(akSender, kActor)
	GateVendor kG
	If iTracked >= 0
		kG = kGateVendors[iTracked]
	Else
		kG = new GateVendor
		kGateVendors.Add(kG)
		iTracked = kGateVendors.Length - 1
	EndIf
	kG.VendorActor = kActor
	kG.Workshop = kWS
	kG.VendorIndex = iVendor
	kG.MatLevel = kObj.VendorLevel
	kGateVendors[iTracked] = kG
	ApplyGate(akSender, kG)
EndEvent

Event WorkshopParentScript.WorkshopDailyUpdate(WorkshopParentScript akSender, Var[] akArgs)
	If !kGateVendors
		Return
	EndIf
	Keyword kKw0 = akSender.VendorContainerKeywords.GetAt(0) as Keyword
	Int i = kGateVendors.Length - 1
	While i >= 0
		Actor kA = kGateVendors[i].VendorActor
		If !kA || kA.GetLinkedRef(kKw0) == None
			; WSFW cleared chest 0 on unassign
			Untrack(akSender, i)
		Else
			ApplyGate(akSender, kGateVendors[i])
		EndIf
		i -= 1
	EndWhile
EndEvent

; Level 0 is always linked by WSFW. Levels 1 and 2 are linked here only above the mat's own
; VendorLevel, and only once the workshop trade level allows it.
Function ApplyGate(WorkshopParentScript kParent, GateVendor kG)
	GateChests kC = GetChests(kParent, kG.Workshop, kG.VendorIndex)
	Int iTrade = GetTradeLevel()
	If kG.MatLevel < 1
		SetExtraChest(kParent, kG.VendorActor, 1, kC.ChestL1, iTrade >= iTradeLevelForL1)
	EndIf
	If kG.MatLevel < 2
		SetExtraChest(kParent, kG.VendorActor, 2, kC.ChestL2, iTrade >= iTradeLevelForL2)
	EndIf
EndFunction

Function SetExtraChest(WorkshopParentScript kParent, Actor kActor, Int aiLevel, ObjectReference kChest, Bool abLink)
	Keyword kKw = kParent.VendorContainerKeywords.GetAt(aiLevel) as Keyword
	If abLink
		kActor.SetLinkedRef(kChest, kKw)
	Else
		kActor.SetLinkedRef(None, kKw)
	EndIf
EndFunction

GateChests Function GetChests(WorkshopParentScript kParent, WorkshopScript kWS, Int aiVendor)
	If kGateChests == None
		kGateChests = new GateChests[0]
	EndIf
	Int i = 0
	While i < kGateChests.Length
		If kGateChests[i].Workshop == kWS && kGateChests[i].VendorIndex == aiVendor
			Return kGateChests[i]
		EndIf
		i += 1
	EndWhile
	GateChests kNew = new GateChests
	kNew.Workshop = kWS
	kNew.VendorIndex = aiVendor
	kNew.ChestL1 = kParent.WorkshopHoldingCellMarker.PlaceAtMe(VendorChestLists[aiVendor].GetAt(1), 1, false, false, true)
	kNew.ChestL2 = kParent.WorkshopHoldingCellMarker.PlaceAtMe(VendorChestLists[aiVendor].GetAt(2), 1, false, false, true)
	kGateChests.Add(kNew)
	Return kNew
EndFunction

Function Untrack(WorkshopParentScript kParent, Int aiIndex)
	Actor kA = kGateVendors[aiIndex].VendorActor
	If kA
		SetExtraChest(kParent, kA, 1, None, false)
		SetExtraChest(kParent, kA, 2, None, false)
	EndIf
	kGateVendors.Remove(aiIndex)
EndFunction

; The WSFW custom-vendor branch only ever links VendorContainerKeywords[0..VendorLevel].
; Vanilla-branch assignments (e.g. Z auto-assign to a Horizon mat) can leave special
; containers linked at VendorTopLevel+1 / +2, which show up as generic stock in the trade menu.
Function ClearSpecialVendorLinks(WorkshopParentScript kParent, Actor kActor)
	kActor.SetLinkedRef(None, kParent.VendorContainerKeywords.GetAt(kParent.VendorTopLevel + 1) as Keyword)
	kActor.SetLinkedRef(None, kParent.VendorContainerKeywords.GetAt(kParent.VendorTopLevel + 2) as Keyword)
	Debug.Trace(Self + " SHJP vendors: cleared stale special vendor links for " + kActor)
EndFunction

; Index into GetVendorIDs() for an SHJP WSFW vendor mat, or -1 for any other object.
Int Function GetMatVendorIndex(ObjectReference kObj)
	ScriptObject kScr = kObj.CastAs("WorkshopObjectScript")
	If !kScr
		Return -1
	EndIf
	String sID = kScr.GetPropertyValue("sCustomVendorID") as String
	String[] ids = GetVendorIDs()
	Return ids.Find(sID)
EndFunction

; Z_WorkshopManager.GetWorkshopLevelTrade: global counter raised by the Horizon trade upgrades.
Int Function GetTradeLevel()
	Quest kZ = Game.GetFormFromFile(iZWorkshopManagerID, "Z_Architect.esm") as Quest
	If !kZ
		Return 0
	EndIf
	Return kZ.CallFunction("GetWorkshopLevelTrade", new Var[0]) as Int
EndFunction