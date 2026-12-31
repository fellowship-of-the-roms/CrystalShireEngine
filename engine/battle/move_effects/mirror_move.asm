BattleCommand_MirrorMove:
	call ClearLastCounterMove

	ld a, BATTLE_VARS_MOVE
	call GetBattleVarAddr

	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerLastTakenMove]
	jr z, .got_move
	ld a, [wEnemyLastTakenMove]
.got_move
	and a
	jr nz, .use

	ld hl, MirrorMoveFailedText
	call AnimateFailedMoveText
	jmp EndMoveEffect

.use
	ld [hl], a
	ld [wNamedObjectIndex], a

	push af
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVarAddr
	ld d, h
	ld e, l
	pop af

	call GetMoveData
	call GetMoveName
	call CopyName1
	call CheckUserIsCharging
	jr nz, .done

	ld a, [wBattleAnimParam]
	push af
	call BattleCommand_LowerSub
	pop af
	ld [wBattleAnimParam], a

.done
	call BattleCommand_MoveDelay
	jmp ResetTurn

; Keep the most recent eligible move even if its user subsequently switches.
RecordMirrorMove:
	ld a, [wAttackMissed]
	and a
	ret nz
	call CheckUserIsCharging
	ret nz
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	bit SUBSTATUS_CHARGED, a
	ret nz

	ld a, BATTLE_VARS_LAST_COUNTER_MOVE
	call GetBattleVar
	and a
	ret z
	ld b, a
	ld hl, UnmirrorableMoves
	call CheckMoveInList
	ret c

	ld hl, wEnemyLastTakenMove
	ldh a, [hBattleTurn]
	and a
	jr z, .save
	ld hl, wPlayerLastTakenMove
.save
	ld [hl], b
	ret

INCLUDE "data/moves/mirror_move.asm"
