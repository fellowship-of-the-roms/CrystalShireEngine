BattleCommand_Teleport:
	ld a, [wBattleType]
	cp BATTLETYPE_FORCESHINY
	jr z, .failed
	cp BATTLETYPE_TRAP
	jr z, .failed
	cp BATTLETYPE_CELEBI
	jr z, .failed
	cp BATTLETYPE_SUICUNE
	jr z, .failed

	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVar
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .failed
	ld a, [wBattleMode]
	dec a ; wild battle
	jr nz, .failed

; A player's Teleport has no level check in Gen III.
	ldh a, [hBattleTurn]
	and a
	jr z, .run_away

; Keep the wild user's level check. b = player level.
	ld a, [wBattleMonLevel]
	ld b, a
	; If enemy level >= player level, Teleport will succeed
	ld a, [wCurPartyLevel]
	cp b
	jr nc, .run_away
	; c = enemy level + player level + 1
	add b
	ld c, a
	inc c
	; Generate a number less than c
.loop_enemy
; If a random number >= player level / 4, Teleport will succeed
	call BattleRandom
	cp c
	jr nc, .loop_enemy
	; b = player level / 4
	srl b
	srl b
	cp b
	jr nc, .run_away

.failed
	jmp BattleEffect_ButItFailed

.run_away
	call UpdateBattleMonInParty
	ld a, 1
	ld [wForcedSwitch], a
	ld [wBattleAnimParam], a
	call SetBattleDraw
	call BattleCommand_LowerSub
	call LoadMoveAnim
	call Wait20Frames
	call SetBattleDraw

	ld hl, FledFromBattleText
	jmp StdBattleTextbox
