Scriptname Talking10mm:WeakSignalQuest extends Quest

Quest Property StoryQuest Auto Const
Weapon Property JuneWeapon Auto Const
Book Property ConcordNote Auto Const
Armor Property PipboyArmor Auto Const
Armor Property PipboyDustyArmor Auto Const
ReferenceAlias Property PlayerAlias Auto Const
ReferenceAlias Property SignalSourceAlias Auto Const

Int Property STAGE_WAITING = 0 AutoReadOnly
Int Property STAGE_SIGNAL = 10 AutoReadOnly
Int Property STAGE_PISTOL_FOUND = 20 AutoReadOnly
Int Property STAGE_DISCOVERY_DONE = 30 AutoReadOnly
Int Property STAGE_SKIPPED = 100 AutoReadOnly

Int Property OBJ_FIND_SIGNAL = 10 AutoReadOnly
Int Property TIMER_UI_RETRY = 1 AutoReadOnly
Int Property MAX_UI_RETRIES = 4 AutoReadOnly
Int Property TIMER_TRANSFER_RETRY = 2 AutoReadOnly
Int Property MAX_TRANSFER_RETRIES = 4 AutoReadOnly

Bool ConcordNoteRead = False
Bool SignalPresented = False
Bool DiscoveryFinished = False
Bool QuestHasStarted = False
Bool PendingStory20Transfer = False
Bool PendingStory30Transfer = False
Bool Busy = False
Bool PendingReeval = False
Bool PipboyMenuObserved = False
Bool BootstrapEventsRegistered = False
Bool TeleportRegistered = False
Bool UiTimerPending = False
Bool TransferTimerPending = False
Int UiRetryCount = 0
Int TransferRetryCount = 0

Bool Function IsFinished()
    Return DiscoveryFinished || IsStageDone(STAGE_DISCOVERY_DONE) || IsStageDone(STAGE_SKIPPED)
EndFunction

Bool Function HasPresentedSignal()
    Return SignalPresented
EndFunction

Bool Function IsConcordNoteRead()
    Return ConcordNoteRead
EndFunction

Bool Function HasPendingStoryTransfer()
    Return PendingStory20Transfer || PendingStory30Transfer
EndFunction

Bool Function IsStoryAtLeast(Int targetStage)
    If !StoryQuest
        Return False
    EndIf
    Return StoryQuest.IsCompleted() || StoryQuest.IsStageDone(targetStage) || StoryQuest.GetStage() >= targetStage
EndFunction

Bool Function IsStoryProgressedOrCompleted()
    Return IsStoryAtLeast(30)
EndFunction

Int Function GetStoryStage()
    If !StoryQuest
        Return 0
    EndIf
    Return StoryQuest.GetStage()
EndFunction

Bool Function PlayerHasJune()
    Actor player = Game.GetPlayer()
    If !player || !JuneWeapon
        Return False
    EndIf
    Return player.GetItemCount(JuneWeapon) > 0
EndFunction

Bool Function PlayerHasDrawnJune()
    Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    Return awaken && awaken.HasFirstDrawn()
EndFunction

Function NotifyJuneDrawn()
    If IsStoryProgressedOrCompleted()
        Return
    EndIf
    If IsFinished() || IsStopped()
        If PlayerHasJune() && PlayerHasDrawnJune() && ConcordNoteRead
            If AdvanceStoryToStage(30)
                Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
                If awaken
                    awaken.MaybeOfferSolo()
                EndIf
            EndIf
        EndIf
        Return
    EndIf
    EvaluateState()
EndFunction

Bool Function HasPipboy(Actor player)
    If !player
        Return False
    EndIf
    If PipboyArmor && (player.IsEquipped(PipboyArmor) || player.GetItemCount(PipboyArmor) > 0)
        Return True
    EndIf
    If PipboyDustyArmor && (player.IsEquipped(PipboyDustyArmor) || player.GetItemCount(PipboyDustyArmor) > 0)
        Return True
    EndIf
    Return False
EndFunction

Bool Function AreQuestControlsUsable()
    Actor player = Game.GetPlayer()
    If !player || player.IsDead()
        Return False
    EndIf
    If !Game.IsMenuControlsEnabled() || !Game.IsJournalControlsEnabled()
        Return False
    EndIf
    Return HasPipboy(player) || PipboyMenuObserved
EndFunction

Bool Function IsPlayerUIReady()
    If Utility.IsInMenuMode()
        Return False
    EndIf
    Return AreQuestControlsUsable()
EndFunction

Talking10mm:WeakSignalPlayerAlias Function ResolvePlayerAlias()
    If PlayerAlias
        Return PlayerAlias as Talking10mm:WeakSignalPlayerAlias
    EndIf
    Return GetAlias(0) as Talking10mm:WeakSignalPlayerAlias
EndFunction

Function EnsurePlayerAliasFilter()
    Talking10mm:WeakSignalPlayerAlias pa = ResolvePlayerAlias()
    If pa
        pa.EnsureInventoryFilter()
    EndIf
EndFunction

Function ClearPlayerAliasFilter()
    Talking10mm:WeakSignalPlayerAlias pa = ResolvePlayerAlias()
    If pa
        pa.ClearInventoryFilter()
    EndIf
EndFunction

Function RegisterTransferTeleport()
    If TeleportRegistered || IsFinished() || IsStopped()
        Return
    EndIf
    TeleportRegistered = True
    RegisterForPlayerTeleport()
EndFunction

Function UnregisterTransferTeleportIfIdle()
    If !TeleportRegistered
        Return
    EndIf
    If BootstrapEventsRegistered || HasPendingStoryTransfer()
        Return
    EndIf
    TeleportRegistered = False
    UnregisterForPlayerTeleport()
EndFunction

Function RegisterBootstrapEvents()
    If BootstrapEventsRegistered || IsFinished() || SignalPresented
        Return
    EndIf
    BootstrapEventsRegistered = True
    RegisterForMenuOpenCloseEvent("PipboyMenu")
    RegisterForMenuOpenCloseEvent("LooksMenu")
    RegisterForMenuOpenCloseEvent("SPECIALMenu")
    RegisterForMenuOpenCloseEvent("TerminalMenu")
    RegisterTransferTeleport()
EndFunction

Function UnregisterBootstrapEvents()
    CancelTimer(TIMER_UI_RETRY)
    UiTimerPending = False
    UiRetryCount = 0
    If BootstrapEventsRegistered
        BootstrapEventsRegistered = False
        UnregisterForAllMenuOpenCloseEvents()
    EndIf
    UnregisterTransferTeleportIfIdle()
EndFunction

Function ScheduleUiRetry()
    If IsFinished() || SignalPresented || IsStopped() || HasPendingStoryTransfer()
        Return
    EndIf
    If UiTimerPending || UiRetryCount >= MAX_UI_RETRIES
        Return
    EndIf
    UiRetryCount += 1
    UiTimerPending = True
    StartTimer(1.5, TIMER_UI_RETRY)
EndFunction

Function ScheduleTransferRetry()
    If IsFinished() || IsStopped()
        Return
    EndIf
    RegisterTransferTeleport()
    If TransferTimerPending || TransferRetryCount >= MAX_TRANSFER_RETRIES
        Return
    EndIf
    TransferRetryCount += 1
    TransferTimerPending = True
    StartTimer(2.0, TIMER_TRANSFER_RETRY)
EndFunction

Function CancelTransferRetry()
    CancelTimer(TIMER_TRANSFER_RETRY)
    TransferTimerPending = False
    TransferRetryCount = 0
    UnregisterTransferTeleportIfIdle()
EndFunction

Event OnQuestInit()
    QuestHasStarted = True
    If IsStopped()
        Return
    EndIf
    If IsFinished() || IsStoryProgressedOrCompleted()
        FinishSilentSkip()
        Return
    EndIf
    EnsurePlayerAliasFilter()
    RegisterBootstrapEvents()
    EvaluateState()
    If !IsFinished() && !SignalPresented && !IsStopped() && !HasPendingStoryTransfer() && AreQuestControlsUsable()
        ScheduleUiRetry()
    EndIf
EndEvent

Event OnQuestShutdown()
    PendingStory20Transfer = False
    PendingStory30Transfer = False
    UnregisterBootstrapEvents()
    CancelTransferRetry()
    ClearPlayerAliasFilter()
EndEvent

Event OnMenuOpenCloseEvent(String asMenuName, Bool abOpening)
    If IsFinished() || IsStopped()
        UnregisterBootstrapEvents()
        CancelTransferRetry()
        Return
    EndIf
    If asMenuName == "PipboyMenu"
        PipboyMenuObserved = True
    EndIf
    If !abOpening
        EvaluateState()
    EndIf
EndEvent

Event OnPlayerTeleport()
    If IsFinished() || IsStopped()
        UnregisterBootstrapEvents()
        CancelTransferRetry()
        Return
    EndIf
    If SignalPresented && !HasPendingStoryTransfer()
        UnregisterTransferTeleportIfIdle()
        Return
    EndIf
    EvaluateState()
EndEvent

Event OnTimer(Int aiTimerID)
    If aiTimerID == TIMER_UI_RETRY
        UiTimerPending = False
        If IsFinished() || SignalPresented || IsStopped() || HasPendingStoryTransfer()
            UiRetryCount = 0
            Return
        EndIf
        EvaluateState()
        If !IsFinished() && !SignalPresented && !IsStopped() && !HasPendingStoryTransfer() && AreQuestControlsUsable()
            ScheduleUiRetry()
        EndIf
        Return
    EndIf
    If aiTimerID == TIMER_TRANSFER_RETRY
        TransferTimerPending = False
        If IsFinished() || IsStopped() || !HasPendingStoryTransfer()
            CancelTransferRetry()
            Return
        EndIf
        EvaluateState()
        Return
    EndIf
EndEvent

Function HandlePlayerLoadGame()
    If IsStopped()
        ClearPlayerAliasFilter()
        Return
    EndIf
    If IsFinished() || IsStoryProgressedOrCompleted()
        FinishSilentSkip()
        Return
    EndIf
    EnsurePlayerAliasFilter()
    TransferRetryCount = 0
    If !SignalPresented
        RegisterBootstrapEvents()
    EndIf
    If HasPendingStoryTransfer()
        RegisterTransferTeleport()
    EndIf
    EvaluateState()
    If !IsFinished() && !SignalPresented && !IsStopped() && !HasPendingStoryTransfer() && AreQuestControlsUsable()
        ScheduleUiRetry()
    EndIf
EndFunction

Function HandleBootstrapWakeup()
    If IsFinished() || IsStopped()
        Return
    EndIf
    If SignalPresented && !HasPendingStoryTransfer()
        Return
    EndIf
    EvaluateState()
EndFunction

Function HandlePipboyEquipped(Bool isCleanPipboy)
    If IsFinished() || SignalPresented || IsStopped()
        Return
    EndIf
    EvaluateState()
    If !IsFinished() && !SignalPresented && !IsStopped() && !HasPendingStoryTransfer() && isCleanPipboy
        ScheduleUiRetry()
    EndIf
EndFunction

Function HandleJuneAcquired()
    If IsFinished() || IsStopped()
        Return
    EndIf
    EvaluateState()
EndFunction

Function HandleJuneRemoved()
    If IsFinished() || IsStopped()
        Return
    EndIf
    EvaluateState()
EndFunction

Bool Function NotifyConcordNoteRead()
    ConcordNoteRead = True
    If IsFinished()
        Return False
    EndIf
    If IsStoryProgressedOrCompleted()
        ConcordNoteRead = True
        If !IsStopped()
            FinishSilentSkip()
        Else
            DiscoveryFinished = True
        EndIf
        Return True
    EndIf
    ConcordNoteRead = True
    If IsRunning()
        EvaluateState()
        Return True
    EndIf
    If IsStarting()
        Return True
    EndIf
    If !QuestHasStarted && IsStopped()
        If Start()
            QuestHasStarted = True
            EnsurePlayerAliasFilter()
            RegisterBootstrapEvents()
            EvaluateState()
            Return True
        EndIf
        Return False
    EndIf
    Return False
EndFunction

Function EvaluateState()
    If IsFinished() || IsStopped()
        Return
    EndIf
    If Busy
        PendingReeval = True
        Return
    EndIf
    Busy = True
    EvaluateStateInner()
    While PendingReeval && !IsFinished() && !IsStopped()
        PendingReeval = False
        EvaluateStateInner()
    EndWhile
    PendingReeval = False
    Busy = False
EndFunction

Function EvaluateStateInner()
    If IsFinished() || IsStopped()
        Return
    EndIf

    If IsStoryProgressedOrCompleted()
        FinishSilentSkip()
        Return
    EndIf

    Bool hasJune = PlayerHasJune()
    Int storyStage = GetStoryStage()

    If !hasJune
        If PendingStory20Transfer || PendingStory30Transfer
            PendingStory20Transfer = False
            PendingStory30Transfer = False
            CancelTransferRetry()
        EndIf
    EndIf

    If hasJune && ConcordNoteRead && PlayerHasDrawnJune()
        If SignalPresented || AreQuestControlsUsable()
            PendingStory20Transfer = False
            CompleteDiscoveryToStory30()
        EndIf
        Return
    EndIf

    If !SignalPresented && !IsPlayerUIReady()
        Return
    EndIf

    UnregisterBootstrapEvents()

    If !SignalPresented
        If !SignalSourceAlias || !SignalSourceAlias.GetReference()
            Return
        EndIf
        SignalPresented = True
        If !IsStageDone(STAGE_SIGNAL)
            SetStage(STAGE_SIGNAL)
        EndIf
        If !IsObjectiveDisplayed(OBJ_FIND_SIGNAL) && !IsObjectiveCompleted(OBJ_FIND_SIGNAL)
            SetObjectiveDisplayed(OBJ_FIND_SIGNAL, True, False)
        EndIf
    EndIf
EndFunction

Bool Function AdvanceStoryToStage(Int targetStage)
    If !StoryQuest
        Return False
    EndIf
    If IsStoryAtLeast(targetStage)
        Return True
    EndIf
    If !StoryQuest.IsRunning()
        If !StoryQuest.Start()
            Return IsStoryAtLeast(targetStage)
        EndIf
    EndIf
    If IsStoryAtLeast(targetStage)
        Return True
    EndIf
    Bool setOk = StoryQuest.SetStage(targetStage)
    If !setOk && !IsStoryAtLeast(targetStage)
        Return False
    EndIf
    If targetStage >= 20 && StoryQuest.IsObjectiveDisplayed(10) && !StoryQuest.IsObjectiveCompleted(10)
        StoryQuest.SetObjectiveCompleted(10, True)
    EndIf
    Return IsStoryAtLeast(targetStage)
EndFunction

Function CompleteDiscoveryToStory30()
    If IsFinished() || !PlayerHasJune() || !PlayerHasDrawnJune() || !ConcordNoteRead
        Return
    EndIf
    PendingStory30Transfer = True
    If !AdvanceStoryToStage(30)
        ScheduleTransferRetry()
        Return
    EndIf
    PendingStory20Transfer = False
    PendingStory30Transfer = False
    DiscoveryFinished = True
    UnregisterBootstrapEvents()
    CancelTransferRetry()
    ClearPlayerAliasFilter()
    If SignalPresented
        If IsObjectiveDisplayed(OBJ_FIND_SIGNAL)
            SetObjectiveCompleted(OBJ_FIND_SIGNAL, True)
        EndIf
        If !IsStageDone(STAGE_DISCOVERY_DONE)
            SetStage(STAGE_DISCOVERY_DONE)
        EndIf
        If !IsCompleted()
            CompleteAllObjectives()
            CompleteQuest()
        EndIf
    Else
        If !IsStageDone(STAGE_SKIPPED)
            SetStage(STAGE_SKIPPED)
        EndIf
    EndIf
    Stop()
    Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    If awaken
        awaken.MaybeOfferSolo()
    EndIf
EndFunction

Function FinishSilentSkip()
    PendingStory20Transfer = False
    PendingStory30Transfer = False
    UnregisterBootstrapEvents()
    CancelTransferRetry()
    ClearPlayerAliasFilter()
    If !DiscoveryFinished
        DiscoveryFinished = True
        If SignalPresented
            If IsObjectiveDisplayed(OBJ_FIND_SIGNAL)
                SetObjectiveCompleted(OBJ_FIND_SIGNAL, True)
            EndIf
            If !IsStageDone(STAGE_DISCOVERY_DONE)
                SetStage(STAGE_DISCOVERY_DONE)
            EndIf
            If !IsCompleted()
                CompleteAllObjectives()
                CompleteQuest()
            EndIf
        Else
            If !IsStageDone(STAGE_SKIPPED)
                SetStage(STAGE_SKIPPED)
            EndIf
        EndIf
    ElseIf !SignalPresented && !IsStageDone(STAGE_SKIPPED) && !IsStageDone(STAGE_DISCOVERY_DONE)
        SetStage(STAGE_SKIPPED)
    EndIf
    If !IsStopped()
        Stop()
    EndIf
EndFunction
