DEF MAX_ROLLOUT_COUNT EQU 5

BattleCommand_CheckRollout:
	ld de, wPlayerRolloutCount
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld de, wEnemyRolloutCount
.ok
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVar
	bit SUBSTATUS_ROLLOUT, a
	jr z, .reset

	ld b, doturn_command
	jmp SkipToBattleCommand

.reset
	xor a
	ld [de], a
	ret

BattleCommand_RolloutPower:
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and SLP_MASK
	ret nz

	ld hl, wPlayerRolloutCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_rollout_count
	ld hl, wEnemyRolloutCount

.got_rollout_count
	ld a, [hl]
	and a
	jr nz, .skip_set_rampage
	ld a, 1
	ld [wSomeoneIsRampaging], a

.skip_set_rampage
	ld a, [wAttackMissed]
	and a
	jr z, .hit

	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_ROLLOUT, [hl]
	ret

.hit
	inc [hl]
	ld a, [hl]
	cp MAX_ROLLOUT_COUNT
	jr c, .not_done_with_rollout

	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_ROLLOUT, [hl]
	ret

.not_done_with_rollout
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	set SUBSTATUS_ROLLOUT, [hl]
	ret

; Apply the power bonus to the running product before either division.
; A fifth Rollout after Defense Curl reaches 960, too much for d.
; Keep bc (Attack and Defense) and hl (hMultiplier) intact.
ApplyConsecutivePower:
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_ROLLOUT
	jr z, .rollout
	cp EFFECT_FURY_CUTTER
	ret nz

	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerFuryCutterCount]
	jr z, .scale
	ld a, [wEnemyFuryCutterCount]
	jr .scale

.rollout
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerRolloutCount]
	jr z, .curl
	ld a, [wEnemyRolloutCount]
.curl
	ld d, a
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVar
	bit SUBSTATUS_CURLED, a
	ld a, d
	jr z, .scale
	inc a

.scale
	and a
	ret z
	ld d, a
	ld a, 1
.double
	add a
	dec d
	jr nz, .double
	ld [hl], a
	jmp Multiply
