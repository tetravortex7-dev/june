Scriptname Talking10mm:DrumlinPlayerAlias extends ReferenceAlias

Talking10mm:DrumlinBridgeQuest Property BridgeQuest Auto Const

Talking10mm:DrumlinBridgeQuest Function ResolveBridge()
    If BridgeQuest
        Return BridgeQuest
    EndIf
    Return GetOwningQuest() as Talking10mm:DrumlinBridgeQuest
EndFunction

Event OnPlayerLoadGame()
    Talking10mm:DrumlinBridgeQuest b = ResolveBridge()
    If b
        b.HandlePlayerLoadGame()
    EndIf
EndEvent

Event OnLocationChange(Location akOldLoc, Location akNewLoc)
    Talking10mm:DrumlinBridgeQuest b = ResolveBridge()
    If b
        b.HandleLocationChange(akNewLoc)
    EndIf
EndEvent
