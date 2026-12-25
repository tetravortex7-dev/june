Scriptname Talking10mm:MasonNativeQuest extends Quest

Event OnStageSet(int auiStageID, int auiItemID)
    ReferenceAlias a = GetAlias(0) as ReferenceAlias
    If !a
        Return
    EndIf
    Talking10mm:MasonTest m = a.GetReference() as Talking10mm:MasonTest
    If !m
        Return
    EndIf
    If auiStageID == 10
        m.StartConversation()
    ElseIf auiStageID == 20
        m.GiveHelmetNative()
    ElseIf auiStageID == 30
        m.GiveCoreNative()
    ElseIf auiStageID == 40
        m.CoreQuestNative()
    ElseIf auiStageID >= 50 && auiStageID <= 54
        m.StoryMenuAction(auiStageID)
    EndIf
EndEvent

