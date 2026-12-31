BattleCommand_SleepTalk:
	call ClearLastCounterMove
	ld a, [wAttackMissed]
	and a
	jr nz, .fail
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonMoves + 1
	ld a, [wDisabledMove]
	ld d, a
	jr z, .got_moves
	ld hl, wEnemyMonMoves + 1
	ld a, [wEnemyDisabledMove]
	ld d, a
.got_moves
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and SLP_MASK
	jr z, .fail
	ld a, [hl]
	and a
	jr z, .fail
	call .safely_check_has_usable_move
	jr c, .fail
	dec hl
.sample_move
	push hl
	call BattleRandom
	maskbits NUM_MOVES
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop hl
	and a
	jr z, .sample_move
	ld e, a
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cp e
	jr z, .sample_move
	ld a, e
	cp d
	jr z, .sample_move
	call .is_excluded
	jr c, .sample_move

; A depleted move can be selected, but the call then fails.
	add hl, bc
	assert wBattleMonPP - wBattleMonMoves == wEnemyMonPP - wEnemyMonMoves
	ld bc, wBattleMonPP - wBattleMonMoves
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .fail

	ld a, BATTLE_VARS_MOVE
	call GetBattleVarAddr
	ld a, e
	ld [hl], a
	call CheckUserIsCharging
	jr nz, .charging
	ld a, [wBattleAnimParam]
	push af
	call BattleCommand_LowerSub
	pop af
	ld [wBattleAnimParam], a
.charging
	call LoadMoveAnim
	call UpdateMoveData
	jmp ResetTurn

.fail
	call AnimateFailedMove
	jmp TryPrintButItFailed

.safely_check_has_usable_move
	push hl
	push de
	push bc
	call .check_has_usable_move
	jmp PopBCDEHL

.check_has_usable_move
	ldh a, [hBattleTurn]
	and a
	ld a, [wDisabledMove]
	jr z, .got_move_2

	ld a, [wEnemyDisabledMove]
.got_move_2
	ld b, a
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld c, a
	dec hl
	ld d, NUM_MOVES
.loop2
	ld a, [hl]
	and a
	jr z, .carry

	cp c
	jr z, .nope
	cp b
	jr z, .nope

	call .is_excluded
	ret nc

.nope
	inc hl
	dec d
	jr nz, .loop2

.carry
	scf
	ret

.is_excluded
	push hl
	ld hl, .excluded_moves
	call CheckMoveInList
	pop hl
	ret

.excluded_moves
	dw ASSIST
	dw METRONOME
	dw MIRROR_MOVE
	dw FOCUS_PUNCH
	dw UPROAR
	dw BIDE
	dw SKULL_BASH
	dw RAZOR_WIND
	dw SKY_ATTACK
	dw SOLARBEAM
	dw FLY
	dw DIG
	dw DIVE
	dw BOUNCE
	dw -1
