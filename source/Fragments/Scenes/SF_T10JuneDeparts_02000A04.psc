Scriptname Fragments:Scenes:SF_T10JuneDeparts_02000A04 extends Scene Hidden Const

Function Fragment_End()
    Talking10mm:AwakeningQuest q = GetOwningQuest() as Talking10mm:AwakeningQuest
    If q && q.IsStageDone(40)
        q.FinishAtMason(True)
    EndIf
EndFunction
