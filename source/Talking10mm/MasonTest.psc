Scriptname Talking10mm:MasonTest extends Actor
Bool Busy = False
Bool HelmetGiven = False
Bool CoreGiven = False
Bool AutoGreeted = False
Bool SoloHelloCalled = False

Bool Function HasJune()
    Weapon june = Game.GetFormFromFile(0x803, "Talking10mm.esp") as Weapon
    Return june && Game.GetPlayer().GetItemCount(june) > 0
EndFunction

Bool Function CanMeetMason()
    Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
    If HasJune() && story && story.IsStageDone(30)
        Return True
    EndIf
    Return story && (story.IsCompleted() || story.GetStage() >= 150)
EndFunction

Event OnActivate(ObjectReference akActionRef)
    If akActionRef != Game.GetPlayer() || !CanMeetMason()
        Return
    EndIf
    BeginMasonDialogue(False)
EndEvent

Bool Function BeginMasonDialogue(Bool recognize)
    Quest q = Game.GetFormFromFile(0x85C, "Talking10mm.esp") as Quest
    Scene s = Game.GetFormFromFile(0x85D, "Talking10mm.esp") as Scene
    Scene h = Game.GetFormFromFile(0x85E, "Talking10mm.esp") as Scene
    Scene c = Game.GetFormFromFile(0x85F, "Talking10mm.esp") as Scene
    Scene d = Game.GetFormFromFile(0x900, "Talking10mm.esp") as Scene
    Scene t = Game.GetFormFromFile(0x901, "Talking10mm.esp") as Scene
    Scene e = Game.GetFormFromFile(0x902, "Talking10mm.esp") as Scene
    Scene a = Game.GetFormFromFile(0x990, "Talking10mm.esp") as Scene
    If !q || !s || !h || !c || !a || s.IsPlaying() || h.IsPlaying() || c.IsPlaying() || (d && d.IsPlaying()) || (t && t.IsPlaying()) || (e && e.IsPlaying()) || a.IsPlaying() || Busy
        Return False
    EndIf
    If !CanMeetMason()
        Return False
    EndIf
    Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    If awaken && awaken.TryMeeting()
        Return True
    EndIf
    If awaken && awaken.IsStageDone(22)
        Return False
    EndIf
    If awaken && TryAcceptErrands(awaken)
        Return True
    EndIf
    Busy = True
    If !q.IsRunning() && !q.Start()
        Busy = False
        Return False
    EndIf
    ReferenceAlias mason = q.GetAlias(0) as ReferenceAlias
    If !mason
        Busy = False
        Return False
    EndIf
    mason.ForceRefTo(Self)
    Scene chosen = s
    If recognize
        chosen = a
    EndIf
    chosen.Start()
    Utility.Wait(0.25)
    Bool started = chosen.IsPlaying()
    Busy = False
    Return started
EndFunction

Function CheckJuneGreeting()
    If IsSoloActivationStarted()
        Return
    EndIf
    If AutoGreeted || Busy || Utility.IsInMenuMode() || IsDead() || IsInCombat() || IsInScene() || IsInDialogueWithPlayer()
        Return
    EndIf
    Actor player = Game.GetPlayer()
    Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
    Weapon june = Game.GetFormFromFile(0x803, "Talking10mm.esp") as Weapon
    If !story || story.GetStage() >= 80 || !june || player.GetParentCell() != GetParentCell() || player.IsInCombat() || player.IsInScene() || player.IsTalking() || GetDistance(player) > 300.0
        Return
    EndIf
    If player.GetItemCount(june) > 0 && player.GetEquippedWeapon() == june && player.IsWeaponDrawn()
        If BeginMasonDialogue(True)
            AutoGreeted = True
        EndIf
    EndIf
EndFunction
Function GiveHelmetNative()
    Actor player = Game.GetPlayer()
    ActorValue charisma = Game.GetFormFromFile(0x2C5, "Fallout4.esm") as ActorValue
    Armor helmet = Game.GetFormFromFile(0x855, "Talking10mm.esp") as Armor
    Outfit regular = Game.GetFormFromFile(0x85B, "Talking10mm.esp") as Outfit
    If !HelmetGiven && charisma && player.GetValue(charisma) >= 9.0 && helmet && regular && GetItemCount(helmet) > 0
        HelmetGiven = True
        UnequipItem(helmet, True, True)
        SetOutfit(regular)
        If GetItemCount(helmet) > 0
            RemoveItem(helmet, 1, False, player)
        Else
            player.AddItem(helmet, 1)
        EndIf
    EndIf
EndFunction

Function CoreQuestNative()
    Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
    Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    MiscObject core = Game.GetFormFromFile(0xA78, "Talking10mm.esp") as MiscObject
    If !story || story.IsStageDone(130) || story.IsCompleted() || !core || (awaken && awaken.IsStageDone(22))
        Return
    EndIf
    If !story.IsRunning()
        story.Start()
    EndIf
    If Game.GetPlayer().GetItemCount(core) > 0 || (awaken && awaken.HasIssuedCore())
        If !story.IsStageDone(120)
            story.SetStage(120)
        EndIf
    ElseIf !story.IsStageDone(100)
        story.SetStage(100)
    EndIf
EndFunction

Bool Function ReceiveCore(Talking10mm:AwakeningQuest awaken)
    Actor player = Game.GetPlayer()
    MiscObject core = Game.GetFormFromFile(0xA78, "Talking10mm.esp") as MiscObject
    If !player || !awaken || !core
        Return False
    EndIf
    If player.GetItemCount(core) > 0
        Return True
    EndIf
    If awaken.IssueUniqueCore(player)
        CoreGiven = True
        Return True
    EndIf
    If awaken.HasIssuedCore()
        Debug.Notification("Миниатюрный блок уже в чемодане в Конкорде.")
    EndIf
    Return False
EndFunction

Function GiveCoreNative()
    Actor player = Game.GetPlayer()
    ActorValue luck = Game.GetFormFromFile(0x2C8, "Fallout4.esm") as ActorValue
    Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    If luck && player.GetValue(luck) >= 8.0 && awaken
        ReceiveCore(awaken)
        CoreQuestNative()
        awaken.TryMeeting()
    EndIf
EndFunction

Bool Function TryAcceptErrands(Talking10mm:AwakeningQuest awaken)
    Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
    Actor player = Game.GetPlayer()
    MiscObject lighter = Game.GetFormFromFile(0x894, "Talking10mm.esp") as MiscObject
    Potion bourbon = Game.GetFormFromFile(0x366C4, "Fallout4.esm") as Potion
    Potion vodka = Game.GetFormFromFile(0x366C3, "Fallout4.esm") as Potion
    If Busy || !awaken || awaken.IsStageDone(22) || !story || !player || !lighter || !bourbon || !vodka || !HasJune() || !story.IsStageDone(100) || story.IsStageDone(110) || story.IsStageDone(120) || story.IsStageDone(130) || story.IsCompleted() || player.GetItemCount(lighter) < 1
        Return False
    EndIf
    Potion drink = bourbon
    If player.GetItemCount(drink) < 1
        drink = vodka
    EndIf
    If player.GetItemCount(drink) < 1
        Return False
    EndIf
    Busy = True
    If !ReceiveCore(awaken)
        Busy = False
        Return False
    EndIf
    player.RemoveItem(lighter, 1, True, Self)
    player.RemoveItem(drink, 1, True, Self)
    story.SetStage(101)
    story.SetStage(103)
    story.SetStage(110)
    story.SetStage(120)
    Busy = False
    awaken.TryMeeting()
    Return True
EndFunction

Function StartConversation()
    Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    If awaken
        awaken.TryMeeting()
    EndIf
EndFunction

Bool Function PowerJune()
    Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    If !awaken || !HasJune()
        Return False
    EndIf
    Utility.Wait(0.25)
    Return awaken.StartSoloActivation()
EndFunction
Function StoryMenuAction(Int code)
    If !HasJune()
        Return
    EndIf
    Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
    Actor player = Game.GetPlayer()
    If !story || !story.IsStageDone(30)
        Return
    EndIf
    Talking10mm:AwakeningQuest active = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    If active && active.IsStageDone(22)
        active.TryMeeting()
        Return
    EndIf
    If !story.IsRunning()
        story.Start()
    EndIf
    If code == 50
        story.SetStage(80)
    ElseIf code == 51
        story.SetStage(90)
        Talking10mm:AwakeningQuest route = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
        If route
            route.TryMeeting()
        EndIf
    ElseIf code == 52
        story.SetStage(100)
    ElseIf code == 53
        Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
        If awaken
            ReceiveCore(awaken)
            CoreQuestNative()
            awaken.TryMeeting()
        EndIf
    ElseIf code == 54
        ActorValue intelligence = Game.GetFormFromFile(0x2C6, "Fallout4.esm") as ActorValue
        If intelligence && player.GetValue(intelligence) >= 7.0
            PowerJune()
        EndIf
    EndIf
EndFunction

Function SyncQuestMortality()
    Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
    If !story || IsDead()
        Return
    EndIf
    If story.IsStageDone(151) || story.IsCompleted()
        SetEssential(False)
        SetProtected(False)
    Else
        SetEssential(True)
    EndIf
EndFunction

Bool Function IsSoloActivationStarted()
    Quest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Quest
    Return awaken && awaken.IsStageDone(22)
EndFunction

Bool Function CanCallSoloGreeting()
    If SoloHelloCalled || !HasJune()
        Return False
    EndIf
    Quest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Quest
    Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
    Return awaken && story && awaken.IsStageDone(35) && !awaken.IsStageDone(36) && !awaken.IsStageDone(40) && !story.IsStageDone(150) && !story.IsCompleted()
EndFunction

Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, Float afDistance)
    Actor player = Game.GetPlayer()
    If !player || !((akObj1 == Self && akObj2 == player) || (akObj2 == Self && akObj1 == player))
        Return
    EndIf
    If !CanCallSoloGreeting() || !Is3DLoaded() || Busy || IsDead() || IsInCombat() || IsInScene() || IsInDialogueWithPlayer() || player.IsInCombat() || player.GetParentCell() != GetParentCell() || GetDistance(player) > 700.0
        Return
    EndIf
    Topic greeting = Game.GetFormFromFile(0xAA0 + Utility.RandomInt(0, 2), "Talking10mm.esp") as Topic
    If greeting
        SoloHelloCalled = True
        UnregisterForDistanceEvents(Self, player)
        Say(greeting, Self, False, player)
    EndIf
EndEvent

Event OnLoad()
    SyncQuestMortality()
    StartTimer(5.0, 896)
    If IsSoloActivationStarted()
        If CanCallSoloGreeting()
            RegisterForDistanceLessThanEvent(Self, Game.GetPlayer(), 700.0)
        EndIf
    Else
        StartTimer(2.0, 897)
    EndIf
EndEvent

Event OnUnload()
    UnregisterForDistanceEvents(Self, Game.GetPlayer())
    CancelTimer(896)
    CancelTimer(897)
EndEvent

Event OnTimer(Int aiTimerID)
    If aiTimerID == 897
        If Is3DLoaded()
            CheckJuneGreeting()
            Quest story = Game.GetFormFromFile(0x83B, "Talking10mm.esp") as Quest
            If !AutoGreeted && !IsSoloActivationStarted() && story && story.GetStage() < 80
                StartTimer(2.0, 897)
            EndIf
        EndIf
        Return
    EndIf
    If aiTimerID != 896 || !Is3DLoaded()
        Return
    EndIf
    Cell bar = Game.GetFormFromFile(0x1E51, "Fallout4.esm") as Cell
    If bar && GetParentCell() == bar && !IsInCombat() && !IsInScene() && !IsInDialogueWithPlayer() && !Busy && GetSitState() == 0
        ObjectReference couch = Game.GetFormFromFile(0x139533, "Fallout4.esm") as ObjectReference
        If couch && couch.Is3DLoaded() && !couch.IsFurnitureInUse(False)
            couch.Activate(Self, True)
        EndIf
    EndIf
    StartTimer(15.0, 896)
EndEvent
