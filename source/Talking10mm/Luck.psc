Scriptname Talking10mm:Luck extends ObjectReference

Spell Property LuckAbility Auto Const

Event OnEquipped(Actor akActor)
    If akActor == Game.GetPlayer() && LuckAbility != None
        If !akActor.HasSpell(LuckAbility)
            akActor.AddSpell(LuckAbility, False)
        EndIf
        Debug.Trace("[T10 QA] luck ability equipped: " + akActor.HasSpell(LuckAbility))
    EndIf
EndEvent

Event OnUnequipped(Actor akActor)
    If akActor == Game.GetPlayer() && LuckAbility != None
        akActor.RemoveSpell(LuckAbility)
        Debug.Trace("[T10 QA] luck ability removed")
    EndIf
EndEvent