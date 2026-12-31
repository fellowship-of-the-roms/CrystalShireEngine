BattleCommand_Mimic:
	call ClearLastMove
	call BattleCommand_MoveDelay
	call CheckSubstituteOpp
	jr nz, .fail
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVar
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .fail
	ld hl, wBattleMonMoves
	ldh a, [hBattleTurn]
	and a
	jr z, .player_turn
	ld hl, wEnemyMonMoves
.player_turn
	call CheckHiddenOpponent
	jr nz, .fail
	call CheckProtectedOpponent
	jr nz, .fail
	ld a, BATTLE_VARS_LAST_COUNTER_MOVE_OPP
	call GetBattleVar
	and a
	jr z, .fail
	ld b, a
	push bc
	ld bc, STRUGGLE
	call CompareMove
	pop bc
	jr z, .fail
	ld c, NUM_MOVES
.check_already_knows_move
	ld a, [hli]
	cp b
	jr z, .fail
	dec c
	jr nz, .check_already_knows_move
	push hl
	ld hl, MIMIC
	call GetMoveIDFromIndex
	pop hl
.find_mimic
	dec hl
	cp [hl]
	jr nz, .find_mimic
	ld a, BATTLE_VARS_LAST_COUNTER_MOVE_OPP
	call GetBattleVar
	ld [hl], a
	ld [wNamedObjectIndex], a
	ld bc, wBattleMonPP - wBattleMonMoves
	add hl, bc
	ld a, [hl]
	and PP_UP_MASK
	or 5
	ld [hl], a
	call GetMoveName
	ld hl, MimicLearnedMoveText
	jmp AnimateCurrentMoveText

.fail
	jmp FailMimic
