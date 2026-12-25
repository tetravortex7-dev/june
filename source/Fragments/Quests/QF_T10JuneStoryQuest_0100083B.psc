Scriptname Fragments:Quests:QF_T10JuneStoryQuest_0100083B Extends Quest Hidden Const

Function Fragment_Stage_0010_Item_00()
    If !IsObjectiveCompleted(10)
        SetObjectiveDisplayed(10)
    EndIf
EndFunction

Function Fragment_Stage_0020_Item_00()
    If IsObjectiveDisplayed(10)
        SetObjectiveCompleted(10)
    EndIf
    If !IsObjectiveCompleted(20)
        SetObjectiveDisplayed(20)
    EndIf
EndFunction

Function Fragment_Stage_0030_Item_00()
    If IsObjectiveDisplayed(10)
        SetObjectiveCompleted(10)
    EndIf
    If IsObjectiveDisplayed(20)
        SetObjectiveCompleted(20)
    EndIf
    If !IsObjectiveCompleted(30)
        SetObjectiveDisplayed(30)
    EndIf
    Weapon june = Game.GetFormFromFile(0x803, "Talking10mm.esp") as Weapon
    Actor player = Game.GetPlayer()
    Talking10mm:AwakeningQuest awaken = Game.GetFormFromFile(0xA00, "Talking10mm.esp") as Talking10mm:AwakeningQuest
    If june && player && player.GetItemCount(june) > 0 && awaken && awaken.HasFirstDrawn()
        Game.RewardPlayerXP(77, True)
        SetActive(True)
    EndIf
EndFunction

Function Fragment_Stage_0035_Item_00()
    If IsObjectiveDisplayed(20)
        SetObjectiveCompleted(20)
    EndIf
EndFunction

Function Fragment_Stage_0040_Item_00()
    If IsObjectiveDisplayed(10)
        SetObjectiveCompleted(10)
    EndIf
    If IsObjectiveDisplayed(20)
        SetObjectiveCompleted(20)
    EndIf
    If !IsObjectiveCompleted(30)
        SetObjectiveDisplayed(30)
    EndIf
EndFunction

Function Fragment_Stage_0050_Item_00()
    If IsObjectiveDisplayed(30)
        SetObjectiveCompleted(30)
    EndIf
    If !IsObjectiveCompleted(50)
        SetObjectiveDisplayed(50)
    EndIf
EndFunction

Function Fragment_Stage_0060_Item_00()
    If IsObjectiveDisplayed(30)
        SetObjectiveCompleted(30)
    EndIf
    If IsObjectiveDisplayed(50)
        SetObjectiveCompleted(50)
    EndIf
    If !IsObjectiveCompleted(60)
        SetObjectiveDisplayed(60)
    EndIf
EndFunction

Function Fragment_Stage_0065_Item_00()
    If IsObjectiveDisplayed(30)
        SetObjectiveCompleted(30)
    EndIf
    If IsObjectiveDisplayed(50)
        SetObjectiveCompleted(50)
    EndIf
    If IsObjectiveDisplayed(60)
        SetObjectiveCompleted(60)
    EndIf
    If !IsObjectiveCompleted(65)
        SetObjectiveDisplayed(65)
    EndIf
EndFunction

Function Fragment_Stage_0070_Item_00()
    If IsObjectiveDisplayed(30)
        SetObjectiveCompleted(30)
    EndIf
    If IsObjectiveDisplayed(50)
        SetObjectiveCompleted(50)
    EndIf
    If IsObjectiveDisplayed(60)
        SetObjectiveCompleted(60)
    EndIf
    If IsObjectiveDisplayed(65)
        SetObjectiveCompleted(65)
    EndIf
    If !IsObjectiveCompleted(70)
        SetObjectiveDisplayed(70)
    EndIf
EndFunction

Function Fragment_Stage_0080_Item_00()
    If IsObjectiveDisplayed(70)
        SetObjectiveCompleted(70)
    EndIf
    If !IsObjectiveCompleted(80)
        SetObjectiveDisplayed(80)
    EndIf
EndFunction

Function Fragment_Stage_0090_Item_00()
    If IsObjectiveDisplayed(80)
        SetObjectiveCompleted(80)
    EndIf
EndFunction

Function Fragment_Stage_0100_Item_00()
    If IsObjectiveDisplayed(80)
        SetObjectiveCompleted(80)
    EndIf
    If !IsObjectiveCompleted(100)
        SetObjectiveDisplayed(100)
    EndIf
    Quest q = Self
    Talking10mm:LighterSearch search = q as Talking10mm:LighterSearch
    If search
        search.BeginSearch()
    EndIf
EndFunction

Function Fragment_Stage_0101_Item_00()
    If IsObjectiveDisplayed(100)
        SetObjectiveCompleted(100)
    EndIf
EndFunction

Function Fragment_Stage_0102_Item_00()
EndFunction

Function Fragment_Stage_0103_Item_00()
    If IsObjectiveDisplayed(102)
        SetObjectiveCompleted(102)
    EndIf
EndFunction

Function Fragment_Stage_0110_Item_00()
    If IsObjectiveDisplayed(100)
        SetObjectiveCompleted(100)
    EndIf
    If IsObjectiveDisplayed(102)
        SetObjectiveCompleted(102)
    EndIf
    If !IsObjectiveCompleted(110)
        SetObjectiveDisplayed(110)
    EndIf
EndFunction

Function Fragment_Stage_0120_Item_00()
    If IsObjectiveDisplayed(80)
        SetObjectiveCompleted(80)
    EndIf
    If IsObjectiveDisplayed(110)
        SetObjectiveCompleted(110)
    EndIf
    If IsStageDone(40)
        SetObjectiveDisplayed(140)
    Else
        SetObjectiveDisplayed(120)
    EndIf
EndFunction

Function Fragment_Stage_0130_Item_00()
    If IsObjectiveDisplayed(120)
        SetObjectiveCompleted(120)
    EndIf
    If !IsObjectiveCompleted(140)
        SetObjectiveDisplayed(140)
    EndIf
EndFunction

Function Fragment_Stage_0140_Item_00()
    If IsObjectiveDisplayed(120)
        SetObjectiveCompleted(120)
    EndIf
    If IsObjectiveDisplayed(140)
        SetObjectiveCompleted(140)
    EndIf
EndFunction

Function Fragment_Stage_0150_Item_00()
    GlobalVariable xp = Game.GetFormFromFile(0x993, "Talking10mm.esp") as GlobalVariable
    ActorValue luck = Game.GetFormFromFile(0x2C8, "Fallout4.esm") as ActorValue
    If xp
        If luck && Game.GetPlayer().GetValue(luck) >= 7.0
            xp.SetValue(777.0)
        Else
            xp.SetValue(500.0)
        EndIf
    EndIf
    CompleteAllObjectives()
    SetStage(151)
    If IsStageDone(151)
        Talking10mm:MasonTest mason = Game.GetFormFromFile(0x895, "Talking10mm.esp") as Talking10mm:MasonTest
        If mason
            mason.SyncQuestMortality()
        EndIf
    EndIf
EndFunction
