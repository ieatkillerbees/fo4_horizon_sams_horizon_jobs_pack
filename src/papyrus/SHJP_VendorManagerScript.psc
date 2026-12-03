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
		; Leave the faction blank so WSFW supplies WorkshopVendorFactionMisc, which has
		; the framework's workshop-vendor dialogue handling.
		Var[] kArgs = new Var[4]
		kArgs[0] = ids[i]
		kArgs[1] = VendorChestLists[i]
		kArgs[2] = VendorFoodKeyword
		Faction kVendorFaction = None
		kArgs[3] = kVendorFaction
		Debug.Trace(Self + " SHJP vendors: registering index=" + i + " id=" + ids[i] + " chestList=" + VendorChestLists[i] + " keyword=" + VendorFoodKeyword + " faction=WSFW default")
		kWSFWParent.CallFunction("RegisterCustomVendor", kArgs)
		Debug.Trace(Self + " SHJP vendors: registration call returned for id=" + ids[i])
		i += 1
	EndWhile
EndFunction
