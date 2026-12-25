Scriptname Talking10mm:StoryClue extends ObjectReference

Quest Property StoryQuest Auto Const
Int Property ClueStage Auto Const
Quest Property DiscoveryQuest Auto Const
Weapon Property RequiredWeapon Auto Const

Talking10mm:WeakSignalQuest Function ResolveDiscoveryQuest()
    If DiscoveryQuest
        Return DiscoveryQuest as Talking10mm:WeakSignalQuest
    EndIf
    Return Game.GetFormFromFile(0x995, "Talking10mm.esp") as Talking10mm:WeakSignalQuest
EndFunction

Bool Function PlayerHasRequiredWeapon()
    Weapon req = RequiredWeapon
    If !req && ClueStage == 30
        req = Game.GetFormFromFile(0x803, "Talking10mm.esp") as Weapon
    EndIf
    If !req
        Return ClueStage != 30
    EndIf
    Actor player = Game.GetPlayer()
    Return player && player.GetItemCount(req) > 0
EndFunction

Event OnRead()
    If !StoryQuest || StoryQuest.IsCompleted() || StoryQuest.IsStageDone(ClueStage)
        Return
    EndIf
    If StoryQuest.GetStage() >= ClueStage
        Return
    EndIf

    If ClueStage == 30
        Talking10mm:WeakSignalQuest helper = ResolveDiscoveryQuest()
        If helper
            If helper.NotifyConcordNoteRead()
                Return
            EndIf
        EndIf
        Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
        If !PlayerHasRequiredWeapon() || !awaken || !awaken.HasFirstDrawn()
            Return
        EndIf
    EndIf

    If !StoryQuest.IsRunning()
        If !StoryQuest.Start()
            Return
        EndIf
    EndIf
    If StoryQuest.SetStage(ClueStage)
        If ClueStage == 30
            Talking10mm:AwakeningQuest ready = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
            If ready
                ready.MaybeOfferSolo()
            EndIf
        EndIf
        If ClueStage >= 20 && StoryQuest.IsObjectiveDisplayed(10) && !StoryQuest.IsObjectiveCompleted(10)
            StoryQuest.SetObjectiveCompleted(10, True)
        EndIf
    EndIf
EndEvent
