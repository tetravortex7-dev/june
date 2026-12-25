Scriptname Talking10mm:Voice extends ObjectReference

Topic[] Property EquipTopics Auto Const
Quest Property DialogueQuest Auto Const
Form Property JuneVoiceActor Auto Const
Float Property CooldownSeconds = 30.0 Auto Const
Float LastSpokenTime = -1.0
Int NextLine = 0
Bool Busy = False
Actor TrackedPlayer
Bool WasDrawn = False
Bool Introduced = False
Int PendingKind = 0
Float PendingAge = 0.0
Float QuietTime = 0.0
Float Clock = 0.0
Float LastCommentClock = -1000.0
Float LastLocationClock = -1000.0
Float LastDrawClock = -1000.0
Float LastAmbientClock = -1000.0
Location LastLocation
Location[] Visited
Int[] VisitCounts
Int VisitSize = 0

Bool LegacySpeechEnabled = False

Bool Function IsVoicePowered()
    If !LegacySpeechEnabled
        Return False
    EndIf
    Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
    If !story || !story.IsStageDone(130)
        Return False
    EndIf
    Quest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Quest
    If awaken && awaken.IsStageDone(20)
        Return awaken.IsStageDone(40) && story.IsStageDone(151)
    EndIf
    Return True
EndFunction
Event OnEquipped(Actor akActor)
    If !LegacySpeechEnabled || akActor != Game.GetPlayer()
        Return
    EndIf
    TrackedPlayer = akActor
    WasDrawn = False
    ResetPending()
    CancelTimer(1)
    StartTimer(0.25, 1)
EndEvent

Event OnUnequipped(Actor akActor)
    If akActor == TrackedPlayer
        TrackedPlayer = None
        WasDrawn = False
        ResetPending()
        CancelTimer(1)
    EndIf
EndEvent

Function ResetPending()
    PendingKind = 0
    PendingAge = 0.0
    QuietTime = 0.0
EndFunction

Event OnTimer(Int aiTimerID)
    If !LegacySpeechEnabled || aiTimerID != 1 || !TrackedPlayer
        Return
    EndIf
    If !IsVoicePowered()
        WasDrawn = False
        Introduced = False
        ResetPending()
        StartTimer(1.0, 1)
        Return
    EndIf
    Actor player = TrackedPlayer
    Bool drawn = player.IsWeaponDrawn()
    If !drawn
        If !Utility.IsInMenuMode()
            Clock += 0.25
        EndIf
        If WasDrawn
            ResetPending()
        EndIf
        WasDrawn = False
        StartTimer(0.25, 1)
        Return
    EndIf
    Bool justDrawn = !WasDrawn
    WasDrawn = True
    StartTimer(1.0, 1)
    If Utility.IsInMenuMode() || player.IsDead()
        ResetPending()
        Return
    EndIf
    Clock += 1.0
    Location current = player.GetCurrentLocation()
    If justDrawn
        ResetPending()
        LastLocation = current
        If current
            RememberVisit(current, False)
        EndIf
        If !Introduced
            PendingKind = 1
        ElseIf Clock - LastDrawClock >= 90.0
            PendingKind = 2
        EndIf
    ElseIf current && IsDistinctLocation(current)
        LastLocation = current
        Int visits = RememberVisit(current, True)
        QuietTime = 0.0
        If PendingKind != 1
            PendingAge = 0.0
            If visits >= 3
                PendingKind = 5
            Else
                PendingKind = 3
            EndIf
        EndIf
    EndIf
    If !Introduced
        PendingKind = 1
    EndIf
    If Busy || player.IsInScene() || player.IsTalking() || player.GetDialogueTarget() || player.IsInCombat() || player.IsSneaking() || player.IsSprinting()
        QuietTime = 0.0
        If PendingKind != 1
            AgePending()
        EndIf
        Return
    EndIf
    QuietTime += 1.0
    If PendingKind != 0
        PendingAge += 1.0
        If CanSpeak(PendingKind)
            Int kind = PendingKind
            PendingKind = 0
            PendingAge = 0.0
            Speak(player, kind)
            Return
        EndIf
        If PendingAge > 15.0 && PendingKind != 1
            PendingKind = 0
            PendingAge = 0.0
        EndIf
    ElseIf Introduced && QuietTime >= 180.0 && CanSpeak(4)
        Speak(player, 4)
    EndIf
EndEvent

Function AgePending()
    If PendingKind != 0
        PendingAge += 1.0
        If PendingAge > 15.0
            PendingKind = 0
            PendingAge = 0.0
        EndIf
    EndIf
EndFunction

Bool Function IsDistinctLocation(Location current)
    If !LastLocation
        Return True
    EndIf
    Return current != LastLocation && !current.IsChild(LastLocation) && !LastLocation.IsChild(current)
EndFunction

Int Function RememberVisit(Location current, Bool countReturn)
    If Visited == None
        Visited = new Location[64]
        VisitCounts = new Int[64]
    EndIf
    Int i = 0
    While i < VisitSize
        If Visited[i] == current
            If countReturn
                VisitCounts[i] += 1
            EndIf
            Return VisitCounts[i]
        EndIf
        i += 1
    EndWhile
    If VisitSize < 64
        Visited[VisitSize] = current
        VisitCounts[VisitSize] = 1
        VisitSize += 1
    EndIf
    Return 1
EndFunction

Bool Function CanSpeak(Int kind)
    If kind == 1
        Return !Introduced
    EndIf
    If Clock - LastCommentClock < 45.0
        Return False
    EndIf
    If kind == 2
        Return Clock - LastDrawClock >= 90.0
    ElseIf kind == 3 || kind == 5
        Return QuietTime >= 3.0 && Clock - LastLocationClock >= 120.0
    ElseIf kind == 4
        Return Clock - LastAmbientClock >= 180.0
    EndIf
    Return False
EndFunction

Function Speak(Actor player, Int kind)
    If !IsVoicePowered() || Busy || player != TrackedPlayer || !player.IsWeaponDrawn() || !DialogueQuest || !JuneVoiceActor
        Return
    EndIf
    Int keyId = 0x0000080B
    If kind == 1
        keyId = 0x00000810
    ElseIf kind == 3
        keyId = 0x00000814
    ElseIf kind == 4
        keyId = 0x00000818
    ElseIf kind == 5
        keyId = 0x0000081C
    EndIf
    Keyword dialogueKey = Game.GetFormFromFile(keyId, "Talking10mm.esp") as Keyword
    If !dialogueKey
        Return
    EndIf
    Busy = True
    If !DialogueQuest.IsRunning() && !DialogueQuest.Start()
        Busy = False
        Return
    EndIf
    ObjectReference speaker = player.PlaceAtMe(JuneVoiceActor, 1, False, False, True)
    If speaker
        Utility.Wait(0.25)
        If IsVoicePowered() && player == TrackedPlayer && player.IsWeaponDrawn() && !Utility.IsInMenuMode() && !player.IsInScene() && !player.GetDialogueTarget()
            speaker.SayCustom(dialogueKey, None, True, player)
            LastCommentClock = Clock
            QuietTime = 0.0
            If kind == 1
                Introduced = True
                LastDrawClock = Clock
            ElseIf kind == 2
                LastDrawClock = Clock
            ElseIf kind == 3 || kind == 5
                LastLocationClock = Clock
            ElseIf kind == 4
                LastAmbientClock = Clock
            EndIf
            Utility.Wait(12.0)
        EndIf
        speaker.Disable()
        speaker.Delete()
    EndIf
    Busy = False
EndFunction

