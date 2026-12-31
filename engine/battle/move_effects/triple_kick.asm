BattleCommand_TripleKick:
; Successive kicks use 10, 20 and 30 power before the damage calculation.
	ld a, [wBattleAnimParam]
	and a
	ret z
	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVarAddr
	add 10
	ld [hl], a
	ret

BattleCommand_KickCounter:
	ld hl, wBattleAnimParam
	inc [hl]
	ret
