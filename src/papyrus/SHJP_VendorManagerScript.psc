ScriptName SHJP_VendorManagerScript extends Quest
{ Sam's Horizon Jobs Pack Vendor Management
  QUST SHJP_VendorManager

  Introduces a soft dependency on Workshop Framework via CallFunction. If WSFW is available, register
  the vendors via RegisterCustomVendor. Without WSFW, they're regular degular.

  SPDX-FileCopyrightText: 2026 Samantha Quinones <ieatkillerbees@gmail.com>
  SPDX-License-Identifier: MIT
}

; props
GlobalVariable Property SHJP_WSFWInstalled Auto Const Mandatory
FormList[] Property VendorChestLists Auto Const Mandatory
Faction[] Property VendorFactions Auto Const Mandatory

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

	String[] ids = GetVendorIDs()
	If VendorChestLists.Length != ids.Length || VendorFactions.Length != ids.Length
		Debug.Trace(Self + " SHJP vendors: property arrays do not match vendor ID count, skipping", 2)
		Return
	EndIf

	Int i = 0
	While i < ids.Length
		; WSFW: RegisterCustomVendor(String aCustomVendorID, FormList aVendorContainerList,
		;                            Keyword aVendorKeyword, Faction aCustomVendorFaction)
		; Keyword is only added to the assigned actor (not a buy filter), so None.
		Var[] kArgs = new Var[4]
		kArgs[0] = ids[i]
		kArgs[1] = VendorChestLists[i]
		kArgs[2] = None
		kArgs[3] = VendorFactions[i]
		kWSFWParent.CallFunction("RegisterCustomVendor", kArgs)
		i += 1
	EndWhile
EndFunction
