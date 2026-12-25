Scriptname Talking10mm:WeakSignalPlayerAlias extends ReferenceAlias

Talking10mm:WeakSignalQuest Property WeakSignalQuest Auto Const
Weapon Property JuneWeapon Auto Const
Armor Property PipboyArmor Auto Const
Armor Property PipboyDustyArmor Auto Const

Bool InventoryFilterRegistered = False

Talking10mm:WeakSignalQuest Function ResolveWeakSignalQuest()
    If WeakSignalQuest
        Return WeakSignalQuest
    EndIf
    Return GetOwningQuest() as Talking10mm:WeakSignalQuest
EndFunction

Function ClearInventoryFilter()
    If InventoryFilterRegistered
        InventoryFilterRegistered = False
        RemoveAllInventoryEventFilters()
    EndIf
EndFunction

Function EnsureInventoryFilter()
    Talking10mm:WeakSignalQuest ws = ResolveWeakSignalQuest()
    If !JuneWeapon || !ws || ws.IsFinished() || ws.IsStoryProgressedOrCompleted()
        ClearInventoryFilter()
        Return
    EndIf
    If !GetReference()
        Return
    EndIf
    If InventoryFilterRegistered
        Return
    EndIf
    InventoryFilterRegistered = True
    RemoveAllInventoryEventFilters()
    AddInventoryEventFilter(JuneWeapon)
EndFunction

Event OnInit()
    EnsureInventoryFilter()
EndEvent

Event OnAliasInit()
    EnsureInventoryFilter()
EndEvent

Event OnAliasReset()
    InventoryFilterRegistered = False
    EnsureInventoryFilter()
EndEvent

Event OnAliasShutdown()
    ClearInventoryFilter()
EndEvent

Event OnPlayerLoadGame()
    Talking10mm:WeakSignalQuest ws = ResolveWeakSignalQuest()
    If !ws || ws.IsStopped()
        ClearInventoryFilter()
        Return
    EndIf
    If ws.IsFinished() || ws.IsStoryProgressedOrCompleted()
        ClearInventoryFilter()
        ws.FinishSilentSkip()
        Return
    EndIf
    EnsureInventoryFilter()
    ws.HandlePlayerLoadGame()
EndEvent

Event OnItemAdded(Form akBaseItem, Int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
    If !akBaseItem || akBaseItem != JuneWeapon
        Return
    EndIf
    Talking10mm:WeakSignalQuest ws = ResolveWeakSignalQuest()
    If !ws || ws.IsFinished() || ws.IsStopped()
        Return
    EndIf
    ws.HandleJuneAcquired()
EndEvent

Event OnItemRemoved(Form akBaseItem, Int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
    If !akBaseItem || akBaseItem != JuneWeapon
        Return
    EndIf
    Talking10mm:WeakSignalQuest ws = ResolveWeakSignalQuest()
    If !ws || ws.IsFinished() || ws.IsStopped()
        Return
    EndIf
    ws.HandleJuneRemoved()
EndEvent

Event OnItemEquipped(Form akBaseObject, ObjectReference akReference)
    Talking10mm:WeakSignalQuest ws = ResolveWeakSignalQuest()
    If !ws || ws.IsFinished() || ws.IsStopped() || ws.HasPresentedSignal()
        Return
    EndIf
    If akBaseObject && (akBaseObject == PipboyArmor || akBaseObject == PipboyDustyArmor)
        ws.HandlePipboyEquipped(akBaseObject == PipboyArmor)
    EndIf
EndEvent

Event OnLocationChange(Location akOldLoc, Location akNewLoc)
    Talking10mm:WeakSignalQuest ws = ResolveWeakSignalQuest()
    If !ws || ws.IsFinished() || ws.IsStopped()
        Return
    EndIf
    If !ws.HasPresentedSignal() || ws.HasPendingStoryTransfer()
        ws.HandleBootstrapWakeup()
    EndIf
EndEvent
