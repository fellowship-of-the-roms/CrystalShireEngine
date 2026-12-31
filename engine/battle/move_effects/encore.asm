BattleCommand_Encore:
	ld a, [wAttackMissed]
	and a
	jr nz, .failed
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVar
	bit SUBSTATUS_ENCORED, a
	jr nz, .failed
	ld a, BATTLE_VARS_LAST_MOVE_OPP
	call GetBattleVar
	ld b, a
	ld hl, .invalid_moves
	call CheckMoveInList
	jr c, .failed

; Remember the original slot. Struggle changes the last move during Disable.
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonMoves
	jr z, .find_move
	ld hl, wBattleMonMoves
.find_move
	ld c, 0
.loop
	ld a, [hli]
	cp b
	jr z, .got_slot
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
.failed
	jmp BattleEffect_DidntAffectProtect

.got_slot
	ld de, wBattleMonPP - wBattleMonMoves - 1
	add hl, de
	ld a, [hl]
	and PP_MASK
	jr z, .failed
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	set SUBSTATUS_ENCORED, [hl]
	ldh a, [hBattleTurn]
	and a
	ld de, wEnemyEncoreCount
	jr z, .got_move
	ld de, wPlayerEncoreCount
.got_move
	call BattleRandom
	and %11
	add 3
	ld [de], a
	ldh a, [hBattleTurn]
	and a
	ld a, c
	jr z, .enemy
	ld [wPlayerEncoreMoveNum], a
	call CheckOpponentWentFirst
	jr nz, .finish_move
	ld a, c
	ld [wCurMoveNum], a
	ld a, b
	ld [wCurPlayerMove], a
	ld de, wPlayerMoveStruct
	call GetMoveData
	jr .finish_move

.enemy
	ld [wEnemyEncoreMoveNum], a
	call CheckOpponentWentFirst
	jr nz, .finish_move
	ld a, c
	ld [wCurEnemyMoveNum], a
	ld a, b
	ld [wCurEnemyMove], a
	ld de, wEnemyMoveStruct
	call GetMoveData

.finish_move
	ld hl, GotAnEncoreText
	jmp AnimateCurrentMoveText

.invalid_moves
	dw NO_MOVE
	dw STRUGGLE
	dw ENCORE
	dw MIRROR_MOVE
	dw -1
