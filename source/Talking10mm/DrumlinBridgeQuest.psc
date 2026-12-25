Scriptname Talking10mm:DrumlinBridgeQuest extends Quest

Quest Property StoryQuest Auto Const
Quest Property DrumlinQuest Auto Const
Actor Property TrudyRef Auto Const
Actor Property WolfgangRef Auto Const
Actor Property MasonRef Auto Const
ObjectReference Property DrumlinMarkerRef Auto Const
Book Property FallbackNote Auto Const
ActorValue Property StrengthAV Auto Const
ActorValue Property CharismaAV Auto Const
ActorValue Property LuckAV Auto Const
Location Property DrumlinLocation Auto Const

Int Property STAGE_TRUDY_MAP_LEAD = 10 AutoReadOnly
Int Property STAGE_TRUDY_BARTER = 11 AutoReadOnly
Int Property STAGE_WOLFGANG_BARTER = 12 AutoReadOnly
Int Property STAGE_WOLFGANG_STR_NOTE = 20 AutoReadOnly
Int Property STAGE_WOLFGANG_CHA_NOTE = 21 AutoReadOnly
Int Property STAGE_WOLFGANG_LUCK_LEAD = 22 AutoReadOnly

Bool Busy = False
Bool PendingReeval = False
Bool FallbackNoteDeliveredToPlayer = False
Bool FallbackNotePlacedOnCorpse = False
Bool StoryRemoteRegistered = False
Bool DrumlinRemoteRegistered = False
Actor RegisteredTrudy = None
Actor RegisteredWolfgang = None

Actor Function ResolveTrudy()
    If DrumlinQuest
        ReferenceAlias a = DrumlinQuest.GetAlias(0) as ReferenceAlias
        If a
            Actor refActor = a.GetActorReference()
            If refActor
                Return refActor
            EndIf
        EndIf
    EndIf
    Return TrudyRef
EndFunction

Actor Function ResolveWolfgang()
    If DrumlinQuest
        ReferenceAlias a = DrumlinQuest.GetAlias(1) as ReferenceAlias
        If a
            Actor refActor = a.GetActorReference()
            If refActor
                Return refActor
            EndIf
        EndIf
    EndIf
    Return WolfgangRef
EndFunction

Bool Function IsStoryFinishedDrumlin()
    If !StoryQuest
        Return True
    EndIf
    Return StoryQuest.IsCompleted() || StoryQuest.IsStageDone(70) || StoryQuest.GetStage() >= 70
EndFunction

Bool Function IsStoryInDrumlinWindow()
    If !StoryQuest || IsStoryFinishedDrumlin()
        Return False
    EndIf
    Return StoryQuest.IsStageDone(30) || StoryQuest.GetStage() >= 30
EndFunction

Bool Function IsDrumlinSuccessResolved()
    If !DrumlinQuest
        Return False
    EndIf
    If DrumlinQuest.IsStageDone(4000) || DrumlinQuest.IsStageDone(5000) || DrumlinQuest.IsStageDone(7000)
        Return True
    EndIf
    If DrumlinQuest.IsStageDone(6000) || DrumlinQuest.IsStageDone(6100)
        Return False
    EndIf
    Return DrumlinQuest.IsCompleted()
EndFunction

Bool Function IsTrudyDead(Actor trudy)
    If DrumlinQuest && DrumlinQuest.IsStageDone(400)
        Return True
    EndIf
    Return trudy != None && trudy.IsDead()
EndFunction

Bool Function IsWolfgangDead(Actor wolfgang)
    If DrumlinQuest && DrumlinQuest.IsStageDone(300)
        Return True
    EndIf
    Return wolfgang != None && wolfgang.IsDead()
EndFunction

Bool Function IsBothDead(Actor trudy, Actor wolfgang)
    If DrumlinQuest && DrumlinQuest.IsStageDone(6000)
        Return True
    EndIf
    Return IsTrudyDead(trudy) && IsWolfgangDead(wolfgang)
EndFunction

Bool Function IsTrudyAliveAccessible(Actor trudy)
    If !trudy || trudy.IsDead() || trudy.IsDisabled() || trudy.IsDeleted()
        Return False
    EndIf
    If DrumlinQuest && (DrumlinQuest.IsStageDone(400) || DrumlinQuest.IsStageDone(200) || DrumlinQuest.IsStageDone(6000) || DrumlinQuest.IsStageDone(6100))
        Return False
    EndIf
    Actor player = Game.GetPlayer()
    If player && trudy.IsHostileToActor(player)
        Return False
    EndIf
    Return True
EndFunction

Bool Function IsWolfgangAliveAccessible(Actor wolfgang)
    If !wolfgang || wolfgang.IsDead() || wolfgang.IsDisabled() || wolfgang.IsDeleted()
        Return False
    EndIf
    If DrumlinQuest && (DrumlinQuest.IsStageDone(300) || DrumlinQuest.IsStageDone(100) || DrumlinQuest.IsStageDone(50) || DrumlinQuest.IsStageDone(2100) || DrumlinQuest.IsStageDone(6000) || DrumlinQuest.IsStageDone(6100))
        Return False
    EndIf
    Actor player = Game.GetPlayer()
    If player && wolfgang.IsHostileToActor(player)
        Return False
    EndIf
    Return True
EndFunction

Function EnsureStoryMarkerAliases()
    If !StoryQuest
        Return
    EndIf
    ReferenceAlias aMarker = StoryQuest.GetAlias(9) as ReferenceAlias
    If aMarker && !aMarker.GetReference() && DrumlinMarkerRef
        aMarker.ForceRefTo(DrumlinMarkerRef)
    EndIf
    ReferenceAlias aTrudy = StoryQuest.GetAlias(10) as ReferenceAlias
    Actor trudy = ResolveTrudy()
    If aTrudy && !aTrudy.GetReference() && trudy
        aTrudy.ForceRefTo(trudy)
    EndIf
    ReferenceAlias aWolf = StoryQuest.GetAlias(11) as ReferenceAlias
    Actor wolfgang = ResolveWolfgang()
    If aWolf && !aWolf.GetReference() && wolfgang
        aWolf.ForceRefTo(wolfgang)
    EndIf
    ReferenceAlias aMason = StoryQuest.GetAlias(12) as ReferenceAlias
    If aMason && !aMason.GetReference() && MasonRef
        aMason.ForceRefTo(MasonRef)
    EndIf
EndFunction

Function EnsureBridgeAliases(Actor trudy, Actor wolfgang)
    ReferenceAlias bTrudy = GetAlias(1) as ReferenceAlias
    If bTrudy && !bTrudy.GetReference() && trudy
        bTrudy.ForceRefTo(trudy)
    EndIf
    ReferenceAlias bWolf = GetAlias(2) as ReferenceAlias
    If bWolf && !bWolf.GetReference() && wolfgang
        bWolf.ForceRefTo(wolfgang)
    EndIf
EndFunction

Function EnsureRemoteEvents(Bool wantDrumlinAndDeaths)
    If IsStoryFinishedDrumlin()
        ClearRemoteEvents()
        Return
    EndIf
    If StoryQuest && !StoryRemoteRegistered
        RegisterForRemoteEvent(StoryQuest, "OnStageSet")
        StoryRemoteRegistered = True
    EndIf
    If wantDrumlinAndDeaths
        If DrumlinQuest && !DrumlinRemoteRegistered
            RegisterForRemoteEvent(DrumlinQuest, "OnStageSet")
            DrumlinRemoteRegistered = True
        EndIf
        Actor trudy = ResolveTrudy()
        If trudy && trudy != RegisteredTrudy
            If RegisteredTrudy
                UnregisterForRemoteEvent(RegisteredTrudy, "OnDeath")
            EndIf
            RegisterForRemoteEvent(trudy, "OnDeath")
            RegisteredTrudy = trudy
        EndIf
        Actor wolfgang = ResolveWolfgang()
        If wolfgang && wolfgang != RegisteredWolfgang
            If RegisteredWolfgang
                UnregisterForRemoteEvent(RegisteredWolfgang, "OnDeath")
            EndIf
            RegisterForRemoteEvent(wolfgang, "OnDeath")
            RegisteredWolfgang = wolfgang
        EndIf
    EndIf
EndFunction

Function ClearRemoteEvents()
    If StoryRemoteRegistered && StoryQuest
        UnregisterForRemoteEvent(StoryQuest, "OnStageSet")
    EndIf
    StoryRemoteRegistered = False
    If DrumlinRemoteRegistered && DrumlinQuest
        UnregisterForRemoteEvent(DrumlinQuest, "OnStageSet")
    EndIf
    DrumlinRemoteRegistered = False
    If RegisteredTrudy
        UnregisterForRemoteEvent(RegisteredTrudy, "OnDeath")
        RegisteredTrudy = None
    EndIf
    If RegisteredWolfgang
        UnregisterForRemoteEvent(RegisteredWolfgang, "OnDeath")
        RegisteredWolfgang = None
    EndIf
EndFunction

Function CompleteObjectiveIfDisplayed(Int objId)
    If StoryQuest && StoryQuest.IsObjectiveDisplayed(objId) && !StoryQuest.IsObjectiveCompleted(objId)
        StoryQuest.SetObjectiveCompleted(objId, True)
    EndIf
EndFunction

Function AdvanceStoryStageForward(Int targetStage)
    If !StoryQuest || IsStoryFinishedDrumlin()
        Return
    EndIf
    If StoryQuest.IsStageDone(targetStage) || StoryQuest.GetStage() >= targetStage
        Return
    EndIf
    If !StoryQuest.IsRunning()
        If !StoryQuest.Start()
            Return
        EndIf
    EndIf
    EnsureStoryMarkerAliases()
    If targetStage == 60
        CompleteObjectiveIfDisplayed(30)
        CompleteObjectiveIfDisplayed(50)
        StoryQuest.SetStage(60)
        CompleteObjectiveIfDisplayed(30)
        CompleteObjectiveIfDisplayed(50)
    ElseIf targetStage == 65
        CompleteObjectiveIfDisplayed(30)
        CompleteObjectiveIfDisplayed(50)
        CompleteObjectiveIfDisplayed(60)
        StoryQuest.SetStage(65)
        CompleteObjectiveIfDisplayed(30)
        CompleteObjectiveIfDisplayed(50)
        CompleteObjectiveIfDisplayed(60)
    ElseIf targetStage == 70
        CompleteObjectiveIfDisplayed(30)
        CompleteObjectiveIfDisplayed(50)
        CompleteObjectiveIfDisplayed(60)
        CompleteObjectiveIfDisplayed(65)
        StoryQuest.SetStage(70)
        CompleteObjectiveIfDisplayed(30)
        CompleteObjectiveIfDisplayed(50)
        CompleteObjectiveIfDisplayed(60)
        CompleteObjectiveIfDisplayed(65)
        ClearRemoteEvents()
    EndIf
EndFunction

Bool Function TryPlaceFallbackNoteOnWolfgangCorpse(Actor wolfgang)
    If !FallbackNote || FallbackNotePlacedOnCorpse || FallbackNoteDeliveredToPlayer
        Return False
    EndIf
    Actor player = Game.GetPlayer()
    If player && player.GetItemCount(FallbackNote) > 0
        FallbackNoteDeliveredToPlayer = True
        Return False
    EndIf
    If !wolfgang || !wolfgang.IsDead() || wolfgang.IsDisabled() || wolfgang.IsDeleted()
        Return False
    EndIf
    If wolfgang.GetItemCount(FallbackNote) > 0
        FallbackNotePlacedOnCorpse = True
        Return True
    EndIf
    wolfgang.AddItem(FallbackNote, 1, True)
    FallbackNotePlacedOnCorpse = True
    Return True
EndFunction

Bool Function DeliverFallbackNoteToPlayerOnce()
    If !FallbackNote || FallbackNoteDeliveredToPlayer || IsStoryFinishedDrumlin()
        Return False
    EndIf
    Actor player = Game.GetPlayer()
    If !player
        Return False
    EndIf
    If player.GetItemCount(FallbackNote) > 0
        FallbackNoteDeliveredToPlayer = True
        Return False
    EndIf
    FallbackNoteDeliveredToPlayer = True
    player.AddItem(FallbackNote, 1, False)
    Return True
EndFunction

Event OnQuestInit()
    EvaluateState()
EndEvent

Event OnQuestShutdown()
    ClearRemoteEvents()
EndEvent

Function HandlePlayerLoadGame()
    StoryRemoteRegistered = False
    DrumlinRemoteRegistered = False
    RegisteredTrudy = None
    RegisteredWolfgang = None
    EvaluateState()
EndFunction

Function HandleLocationChange(Location akNewLoc)
    If IsStoryFinishedDrumlin()
        ClearRemoteEvents()
        Return
    EndIf
    If IsStoryInDrumlinWindow() || (DrumlinLocation && akNewLoc == DrumlinLocation)
        EvaluateState()
    EndIf
EndFunction

Event Quest.OnStageSet(Quest akSender, Int auiStageID, Int auiItemID)
    If akSender == StoryQuest || akSender == DrumlinQuest
        EvaluateState()
    EndIf
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
    If akSender == RegisteredTrudy || akSender == RegisteredWolfgang
        EvaluateState()
    EndIf
EndEvent

Event OnStageSet(Int auiStageID, Int auiItemID)
    If auiStageID == STAGE_TRUDY_BARTER
        Actor trudy = ResolveTrudy()
        If trudy && IsTrudyAliveAccessible(trudy)
            trudy.ShowBarterMenu()
        EndIf
        Return
    EndIf

    If auiStageID == STAGE_WOLFGANG_BARTER
        Actor wolfgang = ResolveWolfgang()
        If wolfgang && IsWolfgangAliveAccessible(wolfgang)
            wolfgang.ShowBarterMenu()
        EndIf
        Return
    EndIf

    If !IsStoryInDrumlinWindow() || !IsDrumlinSuccessResolved()
        Return
    EndIf

    If auiStageID == STAGE_TRUDY_MAP_LEAD
        AdvanceStoryStageForward(70)
    ElseIf auiStageID == STAGE_WOLFGANG_STR_NOTE
        DeliverFallbackNoteToPlayerOnce()
    ElseIf auiStageID == STAGE_WOLFGANG_CHA_NOTE
        DeliverFallbackNoteToPlayerOnce()
    ElseIf auiStageID == STAGE_WOLFGANG_LUCK_LEAD
        AdvanceStoryStageForward(70)
    EndIf
EndEvent

Function EvaluateState()
    If IsStopped()
        Return
    EndIf
    If Busy
        PendingReeval = True
        Return
    EndIf
    Busy = True
    EvaluateStateInner()
    While PendingReeval && !IsStopped()
        PendingReeval = False
        EvaluateStateInner()
    EndWhile
    PendingReeval = False
    Busy = False
EndFunction

Function EvaluateStateInner()
    If !StoryQuest || !DrumlinQuest
        Return
    EndIf

    If IsStoryFinishedDrumlin()
        EnsureStoryMarkerAliases()
        ClearRemoteEvents()
        Return
    EndIf

    If !IsStoryInDrumlinWindow()
        EnsureRemoteEvents(False)
        Return
    EndIf

    EnsureRemoteEvents(True)

    Actor trudy = ResolveTrudy()
    Actor wolfgang = ResolveWolfgang()
    EnsureBridgeAliases(trudy, wolfgang)
    EnsureStoryMarkerAliases()

    Bool resolved = IsDrumlinSuccessResolved()
    Bool bothDead = IsBothDead(trudy, wolfgang)
    Bool wolfDead = IsWolfgangDead(wolfgang)
    Bool trudyAlive = IsTrudyAliveAccessible(trudy)
    Bool wolfAlive = IsWolfgangAliveAccessible(wolfgang)

    If wolfDead && (resolved || bothDead)
        TryPlaceFallbackNoteOnWolfgangCorpse(wolfgang)
    EndIf

    If bothDead
        AdvanceStoryStageForward(65)
        Return
    EndIf

    If resolved
        If trudyAlive || wolfAlive
            AdvanceStoryStageForward(60)
        ElseIf FallbackNotePlacedOnCorpse || FallbackNoteDeliveredToPlayer
            AdvanceStoryStageForward(65)
        EndIf
        Return
    EndIf
EndFunction
