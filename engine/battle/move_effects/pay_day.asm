BattleCommand_PayDay:
; A surviving substitute keeps its flag. Breaking it clears the move effect.
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_PAY_DAY
	ret nz

; Both sides scatter coins, but only the player's attacks count toward payment.
	ldh a, [hBattleTurn]
	and a
	jr nz, .done
	ld a, [wBattleMonLevel]
	ld c, a
	ld b, 0
	ld h, b
	ld l, c
	add hl, hl
	add hl, hl
	add hl, bc ; five times the level at the time of the hit
	ld a, l
	ld b, h
	ld hl, wPayDayMoney + 2
	add [hl]
	ld [hld], a
	ld a, b
	adc [hl]
	ld [hld], a
	jr nc, .done
	inc [hl]
.done
	ld hl, CoinsScatteredText
	jmp StdBattleTextbox
