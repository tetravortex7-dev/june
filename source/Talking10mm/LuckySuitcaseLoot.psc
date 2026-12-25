Scriptname Talking10mm:LuckySuitcaseLoot extends ObjectReference

ObjectReference Property TargetSuitcaseRef Auto Const
Container Property SuitcaseBase Auto Const
Weapon Property JuneWeapon Auto Const
Book Property ConcordNote Auto Const
Ammo Property Ammo10mm Auto Const
MiscObject Property MiniatureCore Auto Const
MiscObject Property CapsItem Auto Const
ActorValue Property LuckAV Auto Const
Quest Property StoryQuest Auto Const
Quest Property DiscoveryQuest Auto Const

Bool LootHandled = False
Bool PendingBonusCore = False

Event OnLoad()
    TryInjectBonusLoot()
EndEvent

Event OnActivate(ObjectReference akActionRef)
    If akActionRef == Game.GetPlayer()
        TryInjectBonusLoot()
    EndIf
EndEvent

Function TryInjectBonusLoot()
    If LootHandled
        Return
    EndIf
    If !TargetSuitcaseRef || Self != TargetSuitcaseRef
        Return
    EndIf
    If SuitcaseBase && GetBaseObject() != SuitcaseBase
        Return
    EndIf
    Actor player = Game.GetPlayer()
    If !player
        Return
    EndIf
    LootHandled = True
    If !JuneWeapon || !ConcordNote || !Ammo10mm || !LuckAV
        Return
    EndIf
    If IsStoryProgressed()
        Return
    EndIf
    If GetItemCount(JuneWeapon) < 1 || GetItemCount(ConcordNote) < 1
        Return
    EndIf
    Int luck = GetEffectiveLuck(player)
    Int ammoCount = RollBonusAmount(luck)
    If ammoCount > 0
        AddItem(Ammo10mm, ammoCount, True)
    EndIf
    If luck > 7 && CapsItem
        Int capsCount = RollBonusAmount(luck)
        If capsCount > 0
            AddItem(CapsItem, capsCount, True)
        EndIf
    EndIf
    If MiniatureCore && RollCoreBonus(player)
        Talking10mm:AwakeningQuest route = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
        If route
            AddInventoryEventFilter(MiniatureCore)
            PendingBonusCore = route.IssueUniqueCore(Self)
            If !PendingBonusCore
                RemoveInventoryEventFilter(MiniatureCore)
            EndIf
        EndIf
    EndIf
EndFunction

Bool Function RollCoreBonus(Actor player)
    Int baseLuck = Math.Floor(player.GetBaseValue(LuckAV))
    If baseLuck >= 10
        Return True
    ElseIf baseLuck < 1
        Return False
    EndIf
    Return Utility.RandomInt(1, 200) <= 15 * baseLuck
EndFunction

Bool Function IsStoryProgressed()
    If StoryQuest && (StoryQuest.IsCompleted() || StoryQuest.IsStageDone(20) || StoryQuest.IsStageDone(30) || StoryQuest.GetStage() >= 20)
        Return True
    EndIf
    If DiscoveryQuest && (DiscoveryQuest.IsCompleted() || DiscoveryQuest.IsStageDone(20) || DiscoveryQuest.IsStageDone(30) || DiscoveryQuest.IsStageDone(100) || DiscoveryQuest.GetStage() >= 20)
        Return True
    EndIf
    Return False
EndFunction

Int Function GetEffectiveLuck(Actor player)
    Int luck = Math.Floor(player.GetValue(LuckAV))
    If luck < 1
        Return 1
    ElseIf luck > 10
        Return 10
    EndIf
    Return luck
EndFunction

Int Function RollBonusAmount(Int luck)
    If luck <= 1
        Return Utility.RandomInt(5, 7)
    ElseIf luck == 2
        Return Utility.RandomInt(7, 15)
    ElseIf luck == 3
        Return Utility.RandomInt(15, 20)
    ElseIf luck == 4
        Return Utility.RandomInt(21, 27)
    ElseIf luck == 5
        Return Utility.RandomInt(27, 33)
    EndIf
    If luck > 10
        luck = 10
    EndIf
    Int baseAmount = 30 + 33 * (luck - 5)
    Return Utility.RandomInt(baseAmount - 6, baseAmount + 4)
EndFunction

Event OnItemRemoved(Form akBaseItem, Int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
    If !PendingBonusCore || Self != TargetSuitcaseRef || akBaseItem != MiniatureCore || aiItemCount < 1
        Return
    EndIf
    PendingBonusCore = False
    RemoveInventoryEventFilter(MiniatureCore)
    If akDestContainer == Game.GetPlayer()
        Quest route = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Quest
        If route
            If !route.IsRunning()
                route.Start()
            EndIf
            route.SetStage(10)
        EndIf
    EndIf
EndEvent
