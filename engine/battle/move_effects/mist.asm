BattleCommand_Mist:
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	bit SUBSTATUS_MIST, [hl]
	jmp nz, BattleEffect_ButItFailed ; already mist
	set SUBSTATUS_MIST, [hl]
	ld hl, wPlayerMistCount
	ldh a, [hBattleTurn]
	and a
	jr z, .start
	ld hl, wEnemyMistCount
.start
	ld [hl], 5
	ld hl, MistText
	jmp AnimateCurrentMoveText
