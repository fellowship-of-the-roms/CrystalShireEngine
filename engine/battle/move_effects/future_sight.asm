BattleCommand_CheckFutureSight:
	ld hl, wPlayerFutureSightCount
	ld de, wPlayerFutureSightDamage
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wEnemyFutureSightCount
	ld de, wEnemyFutureSightDamage
.ok

	ld a, [hl]
	dec a
	ret nz

	ld [hl], a
	ld a, [de]
	inc de
	ld [wCurDamage], a
	ld a, [de]
	ld [wCurDamage + 1], a
	ld b, futuresight_command
	jmp SkipToBattleCommand

BattleCommand_FutureSight:
	call CheckUserIsCharging
	jr nz, .AlreadyChargingFutureSight
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld b, a
	ld a, BATTLE_VARS_LAST_COUNTER_MOVE
	call GetBattleVarAddr
	ld [hl], b
	ld a, BATTLE_VARS_LAST_MOVE
	call GetBattleVarAddr
	ld [hl], b
.AlreadyChargingFutureSight:
	ld hl, wPlayerFutureSightCount
	ld de, wPlayerFutureSightMove
	ldh a, [hBattleTurn]
	and a
	jr z, .GotFutureSightCount
	ld hl, wEnemyFutureSightCount
	ld de, wEnemyFutureSightMove
.GotFutureSightCount:
	ld a, [hl]
	and a
	jr nz, .failed
	ld [hl], 4
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld [de], a
	push af
	call BattleCommand_LowerSub
	pop af
	ld bc, DOOM_DESIRE
	call CompareMove
	ld hl, ForesawAttackText
	jr nz, .announce
	ld hl, ChoseDoomDesireText
.announce
	call DelayedMoveText
	call BattleCommand_RaiseSub
	ld de, wPlayerFutureSightDamage
	ldh a, [hBattleTurn]
	and a
	jr z, .StoreDamage
	ld de, wEnemyFutureSightDamage
.StoreDamage:
	ld hl, wCurDamage
	ld a, [hl]
	ld [de], a
	xor a
	ld [hli], a
	inc de
	ld a, [hl]
	ld [de], a
	ld [hl], 0
	jmp EndMoveEffect

.failed
	call ResetDamage
	call BattleEffect_ButItFailed
	jmp EndMoveEffect
