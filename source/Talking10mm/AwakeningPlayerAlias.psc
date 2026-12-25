Scriptname Talking10mm:AwakeningPlayerAlias extends ReferenceAlias

Bool DrawRegistered = False
Bool EquipHandled = False

Function EnsureDrawRegistration(Bool equippedEvent = False)
    Talking10mm:AwakeningQuest q = GetOwningQuest() as Talking10mm:AwakeningQuest
    Actor p = GetReference() as Actor
    If q && p && q.June && !DrawRegistered && (equippedEvent || p.GetEquippedWeapon() == q.June) && !q.IsStageDone(20) && !q.IsStageDone(22)
        DrawRegistered = RegisterForAnimationEvent(p, "weaponDraw")
    EndIf
EndFunction

Function ClearDrawRegistration()
    Actor p = GetReference() as Actor
    If p && DrawRegistered
        UnregisterForAnimationEvent(p, "weaponDraw")
    EndIf
    DrawRegistered = False
EndFunction

Event OnInit()
    EnsureDrawRegistration()
EndEvent

Event OnAliasInit()
    EnsureDrawRegistration()
EndEvent

Event OnAliasReset()
    ClearDrawRegistration()
    EquipHandled = False
    EnsureDrawRegistration()
EndEvent

Event OnAliasShutdown()
    ClearDrawRegistration()
    EquipHandled = False
EndEvent

Event OnPlayerLoadGame()
    ClearDrawRegistration()
    EnsureDrawRegistration()
    Talking10mm:AwakeningQuest q = GetOwningQuest() as Talking10mm:AwakeningQuest
    If q
        q.RefreshName()
        If q.IsStageDone(40)
            q.FinishAtMason()
        Else
            q.RestoreSoloFlow()
        EndIf
    EndIf
EndEvent

Event OnLocationChange(Location akOldLoc, Location akNewLoc)
    EnsureDrawRegistration()
EndEvent

Event OnAnimationEventUnregistered(ObjectReference akSource, string asEventName)
    If akSource == GetReference() && asEventName == "weaponDraw"
        DrawRegistered = False
    EndIf
EndEvent

Event OnAnimationEvent(ObjectReference akSource, string asEventName)
    If akSource != GetReference() || asEventName != "weaponDraw"
        Return
    EndIf
    Utility.Wait(0.25)
    Talking10mm:AwakeningQuest q = GetOwningQuest() as Talking10mm:AwakeningQuest
    If q
        q.ObserveActualDraw()
    EndIf
EndEvent

Event OnItemEquipped(Form akBaseObject, ObjectReference akReference)
    Talking10mm:AwakeningQuest q = GetOwningQuest() as Talking10mm:AwakeningQuest
    If q && akBaseObject == q.June && !EquipHandled
        EquipHandled = True
        EnsureDrawRegistration(True)
        q.OnJuneEquipped()
    EndIf
EndEvent

Event OnItemUnequipped(Form akBaseObject, ObjectReference akReference)
    Talking10mm:AwakeningQuest q = GetOwningQuest() as Talking10mm:AwakeningQuest
    If q && akBaseObject == q.June
        EquipHandled = False
        ClearDrawRegistration()
        q.OnJuneUnequipped()
    EndIf
EndEvent
