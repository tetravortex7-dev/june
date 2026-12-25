Scriptname Talking10mm:LighterSearch extends Quest

Bool Placed = False
Bool Placing = False
Int ChosenBin = -1
Int RetryCount = 0
ObjectReference LighterRef
Bool CanOwnershipAdjusted = False

Function BeginSearch()
    If Placed || Placing || IsStageDone(103)
        Return
    EndIf
    Placing = True
    Form lighter = Game.GetFormFromFile(0x894, "Talking10mm.esp")
    If !lighter
        Placing = False
        Return
    EndIf
    Int[] ids = new Int[8]
    ids[0] = 0xB15CD
    ids[1] = 0xB141C
    ids[2] = 0xB141D
    ids[3] = 0xB1419
    ids[4] = 0xB141B
    ids[5] = 0xB141E
    ids[6] = 0xB141A
    ids[7] = 0xB1418
    ObjectReference[] cans = new ObjectReference[8]
    Int i = 0
    Bool ready = True
    While i < 8
        ReferenceAlias a = GetAlias(i) as ReferenceAlias
        If a
            cans[i] = a.GetReference()
            If !cans[i]
                cans[i] = Game.GetFormFromFile(ids[i], "Fallout4.esm") as ObjectReference
                If cans[i]
                    a.ForceRefTo(cans[i])
                EndIf
            EndIf
        EndIf
        If !cans[i]
            ready = False
        EndIf
        i += 1
    EndWhile
    If !ready
        Placing = False
        RetryCount += 1
        If RetryCount < 20
            StartTimer(3.0, 894)
        Else
            RegisterForRemoteEvent(Game.GetPlayer(), "OnLocationChange")
        EndIf
        Return
    EndIf
    If ChosenBin < 0
        ChosenBin = Utility.RandomInt(0, 7)
    EndIf
    ObjectReference target = cans[ChosenBin]
    If target.GetItemCount(lighter) == 0
        LighterRef = target.PlaceAtMe(lighter, 1, True, False, False)
        If !LighterRef
            Placing = False
            StartTimer(3.0, 894)
            Return
        EndIf
        LighterRef.SetActorOwner(Game.GetPlayer().GetActorBase(), True)
        ReferenceAlias itemAlias = GetAlias(8) as ReferenceAlias
        If itemAlias
            itemAlias.ForceRefTo(LighterRef)
        EndIf
        target.AddItem(LighterRef, 1, True)
        If target.GetItemCount(lighter) != 1
            If itemAlias
                itemAlias.Clear()
            EndIf
            If LighterRef.GetContainer() == None
                LighterRef.Disable()
                LighterRef.Delete()
            EndIf
            LighterRef = None
            Placing = False
            Return
        EndIf
    EndIf
    AdjustCanOwnership(cans)
    Placed = True
    Placing = False
    AddInventoryEventFilter(lighter)
    RegisterForRemoteEvent(Game.GetPlayer(), "OnItemAdded")
    StartTimer(1.0, 895)
    SetObjectiveDisplayed(102, True, True)
EndFunction

Event OnTimer(Int aiTimerID)
    If aiTimerID == 894
        BeginSearch()
    ElseIf aiTimerID == 895
        CheckCollected()
    EndIf
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    If !Placed && !IsStageDone(103)
        RetryCount = 0
        BeginSearch()
    EndIf
EndEvent

Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, Int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
    If akBaseItem == Game.GetFormFromFile(0x894, "Talking10mm.esp")
        CheckCollected()
    EndIf
EndEvent

Function CheckCollected()
    If !Placed
        Return
    EndIf
    Form item = Game.GetFormFromFile(0x894, "Talking10mm.esp")
    If IsStageDone(103)
        RestoreCanOwnership()
        Return
    EndIf
    If item && Game.GetPlayer().GetItemCount(item) > 0
        SetStage(103)
        RestoreCanOwnership()
        UnregisterForRemoteEvent(Game.GetPlayer(), "OnItemAdded")
        UnregisterForRemoteEvent(Game.GetPlayer(), "OnLocationChange")
        CancelTimer(895)
    Else
        StartTimer(1.0, 895)
    EndIf
EndFunction

Function AdjustCanOwnership(ObjectReference[] cans)
    If CanOwnershipAdjusted
        Return
    EndIf
    Faction security = Game.GetFormFromFile(0x2F65, "Fallout4.esm") as Faction
    If !security
        Return
    EndIf
    Int i = 0
    While i < 8
        If cans[i] && cans[i].GetFactionOwner() == security
            cans[i].SetFactionOwner(security, True)
        EndIf
        i += 1
    EndWhile
    CanOwnershipAdjusted = True
EndFunction

Function RestoreCanOwnership()
    If !CanOwnershipAdjusted
        Return
    EndIf
    Faction security = Game.GetFormFromFile(0x2F65, "Fallout4.esm") as Faction
    If security
        Int i = 0
        While i < 8
            ReferenceAlias a = GetAlias(i) as ReferenceAlias
            If a
                ObjectReference can = a.GetReference()
                If can && can.GetFactionOwner() == security
                    can.SetFactionOwner(security, False)
                EndIf
            EndIf
            i += 1
        EndWhile
    EndIf
    CanOwnershipAdjusted = False
EndFunction
