Scriptname Talking10mm:AwakeningQuest extends Quest

Quest Property Story Auto Const
Weapon Property June Auto Const
MiscObject Property Core Auto Const
Scene Property Prelude Auto Const
Scene Property Trio Auto Const
Scene Property AfterName Auto Const
Scene Property GiftReady Auto Const
Scene Property SoloFirst Auto Const
Scene Property SoloLast Auto Const
Scene Property Reunion Auto Const
Scene Property FadeScene Auto Const
Message Property InstallPrompt Auto Const
Form Property SpeakerBase Auto Const
ActorValue Property Intelligence Auto Const
Bool Offering = False
Bool EquipOpportunityUsed = False
Bool StartingSolo = False
Bool Issuing = False
Bool CoreConsumed = False
Bool Installing = False
Bool Finishing = False

Function RefreshName()
    If !June
        Return
    EndIf
    String label = "Неизвестный 10-мм пистолет"
    If IsStageDone(30) || IsStageDone(40) || (Story && (Story.IsCompleted() || Story.IsStageDone(151)))
        label = "June"
    EndIf
    June.SetName(label)
    If SpeakerBase
        SpeakerBase.SetName(label)
    EndIf
EndFunction

Bool Function HasIssuedCore()
    ReferenceAlias itemAlias = GetAlias(3) as ReferenceAlias
    Return IsStageDone(5) || (itemAlias && itemAlias.GetReference())
EndFunction

Bool Function IssueUniqueCore(ObjectReference target)
    Actor p = Game.GetPlayer()
    If Issuing || !target || !Core || !Story || !p || Story.IsStageDone(130) || Story.IsCompleted() || CoreConsumed || HasIssuedCore() || p.GetItemCount(Core) > 0
        Return False
    EndIf
    Issuing = True
    If !IsRunning() && !Start()
        Issuing = False
        Return False
    EndIf
    ReferenceAlias itemAlias = GetAlias(3) as ReferenceAlias
    If !itemAlias
        Issuing = False
        Return False
    EndIf
    ObjectReference item = target.PlaceAtMe(Core, 1, True, False, False)
    If !item
        Issuing = False
        Return False
    EndIf
    itemAlias.ForceRefTo(item)
    If itemAlias.GetReference() != item
        item.Disable()
        item.Delete()
        Issuing = False
        Return False
    EndIf
    target.AddItem(item, 1, True)
    If target.GetItemCount(Core) < 1
        If !item.GetContainer()
            itemAlias.Clear()
            item.Disable()
            item.Delete()
        EndIf
        Issuing = False
        Return False
    EndIf
    SetStage(5)
    Issuing = False
    Return True
EndFunction

Bool Function ConsumeUniqueCore()
    Actor p = Game.GetPlayer()
    If CoreConsumed
        Return True
    EndIf
    If !p || !Core || !Story || Story.IsStageDone(130) || Story.IsCompleted() || p.GetItemCount(Core) < 1
        Return False
    EndIf
    ReferenceAlias itemAlias = GetAlias(3) as ReferenceAlias
    ObjectReference item
    If itemAlias
        item = itemAlias.GetReference()
    EndIf
    If !item
        Return False
    EndIf
    Int before = p.GetItemCount(Core)
    p.RemoveItem(item, 1, True)
    If p.GetItemCount(Core) != before - 1
        Return False
    EndIf
    CoreConsumed = True
    itemAlias.Clear()
    Return True
EndFunction

Bool Function HasRecentDialogue()
    Return (Prelude && Prelude.IsPlaying()) || (GiftReady && GiftReady.IsPlaying()) || (Trio && Trio.IsPlaying()) || (AfterName && AfterName.IsPlaying()) || (SoloFirst && SoloFirst.IsPlaying()) || (SoloLast && SoloLast.IsPlaying()) || (Reunion && Reunion.IsPlaying())
EndFunction

Bool Function EnsureLocalSpeaker()
    Actor p = Game.GetPlayer()
    ReferenceAlias a = GetAlias(4) as ReferenceAlias
    If !p || !a || !SpeakerBase
        Return False
    EndIf
    ObjectReference speaker = a.GetReference()
    If speaker && !speaker.IsDisabled() && !speaker.IsDeleted()
        speaker.MoveTo(p, 0.0, 0.0, 50.0)
        Return True
    EndIf
    If speaker
        a.Clear()
    EndIf
    speaker = p.PlaceAtMe(SpeakerBase, 1, True, False, False)
    If !speaker
        Return False
    EndIf
    a.ForceRefTo(speaker)
    If a.GetReference() != speaker
        speaker.Disable()
        speaker.Delete()
        Return False
    EndIf
    Return True
EndFunction

Function ClearLocalSpeaker()
    ReferenceAlias a = GetAlias(4) as ReferenceAlias
    If a
        ObjectReference speaker = a.GetReference()
        a.Clear()
        If speaker && !speaker.IsDeleted()
            speaker.Disable()
            speaker.Delete()
        EndIf
    EndIf
EndFunction

Bool Function PlayerHasJune()
    Actor p = Game.GetPlayer()
    Return p && June && p.GetItemCount(June) > 0
EndFunction

Bool Function CanSoloInstall()
    Actor p = Game.GetPlayer()
    Return IsStageDone(3) && p && June && Core && Story && Story.IsStageDone(30) && Intelligence && SoloFirst && SoloLast && Reunion && FadeScene && SpeakerBase && InstallPrompt && !CoreConsumed && !IsStageDone(20) && !IsStageDone(22) && !Story.IsStageDone(130) && !Story.IsCompleted() && p.GetItemCount(June) > 0 && p.GetItemCount(Core) > 0 && p.GetValue(Intelligence) >= 7.0
EndFunction

Bool Function IsPlayerAvailable()
    Actor p = Game.GetPlayer()
    Return p && !p.IsDead() && !p.IsInCombat() && !p.IsInScene() && !p.IsTalking() && !p.GetDialogueTarget() && !Utility.IsInMenuMode()
EndFunction

Bool Function HasFirstDrawn()
    Return IsStageDone(3)
EndFunction

Function NotifyDiscoveryOfDraw()
    Talking10mm:WeakSignalQuest helper = Game.GetFormFromFile(0x995, "Talking10mm.esp") as Talking10mm:WeakSignalQuest
    If helper
        helper.NotifyJuneDrawn()
    EndIf
EndFunction

Function ObserveActualDraw()
    Actor p = Game.GetPlayer()
    If !p || !June || p.GetEquippedWeapon() != June || !p.IsWeaponDrawn() || Utility.IsInMenuMode()
        Return
    EndIf
    If !IsStageDone(3)
        If SetStage(3)
            PlayFirstDraw()
        EndIf
    ElseIf IsStageDone(2)
        MaybeOfferSolo()
    EndIf
EndFunction

Function PlayFirstDraw()
    If !IsStageDone(3) || IsStageDone(1) || CoreConsumed || !Story || Story.IsStageDone(130) || Story.IsCompleted() || !FadeScene || !PlayerHasJune()
        Return
    EndIf
    If !SetStage(1)
        Return
    EndIf
    Utility.Wait(0.25)
    If !CoreConsumed && !IsStageDone(22) && !Story.IsStageDone(130) && PlayerHasJune() && IsPlayerAvailable() && EnsureLocalSpeaker()
        If StartChecked(FadeScene)
            Return
        EndIf
    EndIf
    SetStage(2)
EndFunction

Function OnJuneEquipped()
    EquipOpportunityUsed = False
    Utility.Wait(0.25)
    Actor p = Game.GetPlayer()
    If !p || !June || p.GetEquippedWeapon() != June
        Return
    EndIf
    If IsStageDone(22) && !IsStageDone(35)
        ResumeSolo()
        Return
    EndIf
    ObserveActualDraw()
EndFunction

Function OnJuneUnequipped()
    EquipOpportunityUsed = False
EndFunction

Function MaybeOfferSolo()
    Actor p = Game.GetPlayer()
    If !p || !June || Offering || EquipOpportunityUsed || !CanSoloInstall() || !IsStageDone(2)
        Return
    EndIf
    Offering = True
    Utility.Wait(0.25)
    If CanSoloInstall() && IsStageDone(2) && !EquipOpportunityUsed && p.GetEquippedWeapon() == June && p.IsWeaponDrawn() && IsPlayerAvailable() && !HasRecentDialogue()
        EquipOpportunityUsed = True
        If InstallPrompt.Show() == 0
            Utility.Wait(0.25)
            If p.GetEquippedWeapon() == June && p.IsWeaponDrawn()
                StartSoloActivation()
            EndIf
        EndIf
    EndIf
    Offering = False
EndFunction

Bool Function StartSoloActivation()
    If StartingSolo || !CanSoloInstall() || HasRecentDialogue() || (IsStageDone(1) && !IsStageDone(2)) || (FadeScene && FadeScene.IsPlaying()) || !IsPlayerAvailable()
        Return False
    EndIf
    StartingSolo = True
    If !EnsureLocalSpeaker()
        StartingSolo = False
        Return False
    EndIf
    If !ConsumeUniqueCore()
        ClearLocalSpeaker()
        StartingSolo = False
        Return False
    EndIf
    SetStage(22)
    Bool started = ResumeSolo()
    StartingSolo = False
    Return started
EndFunction

Bool Function ResumeSolo()
    If !IsStageDone(22) || IsStageDone(35) || !PlayerHasJune() || !SoloFirst || !SoloLast
        Return False
    EndIf
    If SoloFirst.IsPlaying() || SoloLast.IsPlaying()
        Return True
    EndIf
    If !IsPlayerAvailable() || !EnsureLocalSpeaker()
        Return False
    EndIf
    If IsStageDone(30)
        Return StartChecked(SoloLast)
    EndIf
    Return StartChecked(SoloFirst)
EndFunction

Function EnsureMasonGoal()
    If !Story || !IsStageDone(35) || IsStageDone(40) || Story.IsCompleted() || Story.IsStageDone(130)
        Return
    EndIf
    If !Story.IsRunning()
        Story.Start()
    EndIf
    If !Story.IsStageDone(35)
        Story.SetStage(35)
    EndIf
    If !Story.IsStageDone(40)
        Story.SetStage(40)
    EndIf
    If !Story.IsStageDone(70)
        Story.SetStage(70)
    EndIf
    Int[] obsolete = new Int[11]
    obsolete[0] = 10
    obsolete[1] = 20
    obsolete[2] = 30
    obsolete[3] = 50
    obsolete[4] = 60
    obsolete[5] = 65
    obsolete[6] = 80
    obsolete[7] = 100
    obsolete[8] = 102
    obsolete[9] = 110
    obsolete[10] = 120
    Int i = 0
    While i < obsolete.Length
        If Story.IsObjectiveDisplayed(obsolete[i]) && !Story.IsObjectiveCompleted(obsolete[i])
            Story.SetObjectiveCompleted(obsolete[i])
        EndIf
        i += 1
    EndWhile
    If Story.IsObjectiveCompleted(70)
        Story.SetObjectiveCompleted(70, False)
    EndIf
    If !Story.IsObjectiveDisplayed(70)
        Story.SetObjectiveDisplayed(70, True, True)
    EndIf
EndFunction

Function RestoreSoloFlow()
    Offering = False
    StartingSolo = False
    If IsStageDone(1) && !IsStageDone(2) && (!FadeScene || !FadeScene.IsPlaying())
        SetStage(2)
    EndIf
    Utility.Wait(0.25)
    If IsStageDone(22) && !IsStageDone(35)
        ResumeSolo()
    ElseIf IsStageDone(35) && !IsStageDone(40)
        EnsureMasonGoal()
    EndIf
EndFunction

Bool Function TryMeeting(Bool giftFromMason = False)
    Actor p = Game.GetPlayer()
    If !p || !June || !Core || !Story || !Prelude || !Trio || !AfterName || !GiftReady || !Story.IsStageDone(30) || p.GetItemCount(June) < 1 || Story.IsCompleted() || Story.IsStageDone(150) || IsStageDone(40)
        Return False
    EndIf
    If HasRecentDialogue()
        Return True
    EndIf
    If IsStageDone(22)
        If !IsStageDone(35)
            Return ResumeSolo()
        EndIf
        If Reunion && StartChecked(Reunion)
            SetStage(36)
            Return True
        EndIf
        Return False
    EndIf
    If IsStageDone(20) && Story.IsStageDone(130)
        If IsStageDone(30)
            Return StartChecked(AfterName)
        EndIf
        Return StartChecked(Trio)
    EndIf
    If IsStageDone(20) && !Story.IsStageDone(130)
        If CoreConsumed || p.GetItemCount(Core) >= 1
            InstallAtMason()
            Return Story.IsStageDone(130)
        EndIf
        Return False
    EndIf
    If Story.IsStageDone(130) || p.GetItemCount(Core) < 1
        Return False
    EndIf
    If (IsStageDone(10) && Story.GetStage() >= 70) || Story.IsStageDone(90) || Story.IsStageDone(120)
        If !IsRunning() && !Start()
            Return False
        EndIf
        If giftFromMason || (IsStageDone(5) && !IsStageDone(10))
            Return StartChecked(GiftReady)
        EndIf
        Return StartChecked(Prelude)
    EndIf
    Return False
EndFunction

Bool Function StartChecked(Scene target)
    If !target
        Return False
    EndIf
    If !target.IsPlaying()
        target.ForceStart()
        Utility.Wait(0.25)
    EndIf
    Return target.IsPlaying()
EndFunction

Event OnQuestInit()
    RefreshName()
EndEvent

Event OnStageSet(Int stageID, Int itemID)
    If stageID == 2
        ClearLocalSpeaker()
        If IsStageDone(3)
            NotifyDiscoveryOfDraw()
            MaybeOfferSolo()
        EndIf
    ElseIf stageID == 20
        InstallAtMason()
    ElseIf stageID == 30
        RefreshName()
        If IsStageDone(22) && !IsStageDone(35)
            SoloLast.ForceStart()
        ElseIf Story.IsStageDone(130) && !IsStageDone(40)
            AfterName.ForceStart()
        EndIf
    ElseIf stageID == 35
        ClearLocalSpeaker()
        EnsureMasonGoal()
    EndIf
EndEvent

Function InstallAtMason()
    Actor p = Game.GetPlayer()
    If Installing || IsStageDone(22) || !Story || !Core || !June || !p || p.GetItemCount(June) < 1 || Story.IsCompleted() || IsStageDone(40)
        Return
    EndIf
    Installing = True
    If !Story.IsStageDone(130) && ConsumeUniqueCore()
        If Story.IsObjectiveDisplayed(70) && !Story.IsObjectiveCompleted(70)
            Story.SetObjectiveCompleted(70)
        EndIf
        Story.SetStage(130)
    EndIf
    If Story.IsStageDone(130) && !Trio.IsPlaying() && !AfterName.IsPlaying()
        If IsStageDone(30)
            AfterName.ForceStart()
        Else
            Trio.ForceStart()
        EndIf
    EndIf
    Installing = False
EndFunction

Function FinishAtMason(Bool fromSceneEnd = False)
    If !fromSceneEnd && ((AfterName && AfterName.IsPlaying()) || (Reunion && Reunion.IsPlaying()))
        Return
    EndIf
    If Finishing || !Story || !IsStageDone(30) || !IsStageDone(40) || Story.IsStageDone(150) || Story.IsCompleted()
        Return
    EndIf
    If IsStageDone(22)
        If !IsStageDone(35) || !IsStageDone(36)
            Return
        EndIf
    ElseIf !Story.IsStageDone(130)
        Return
    EndIf
    Finishing = True
    If IsStageDone(22) && !Story.IsStageDone(130)
        If Story.IsObjectiveDisplayed(70) && !Story.IsObjectiveCompleted(70)
            Story.SetObjectiveCompleted(70)
        EndIf
        Story.SetStage(130)
        If !Story.IsStageDone(130)
            Finishing = False
            Return
        EndIf
    EndIf
    Story.SetStage(140)
    Story.SetStage(150)
    Finishing = False
EndFunction