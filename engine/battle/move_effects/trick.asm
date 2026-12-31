BattleCommand_Trick:
	ld a, [wAttackMissed]
	and a
	jr nz, .failed
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .failed

; Only link and Battle Tower opponents can initiate a swap.
	ldh a, [hBattleTurn]
	and a
	jr z, .check_items
	ld a, [wLinkMode]
	and a
	jr nz, .check_items
	ld a, [wInBattleTowerBattle]
	bit IN_BATTLE_TOWER_BATTLE_F, a
	jr z, .failed

.check_items
	ld a, [wBattleMonItem]
	ld b, a
	ld a, [wEnemyMonItem]
	ld c, a
	or b
	jr z, .failed
	ld d, b
	farcall ItemIsMail
	jr c, .failed
	ld d, c
	farcall ItemIsMail
	jr c, .failed

; Swap even if both items are identical. A wild foe has no party slot.
	ld a, MON_ITEM
	call BattlePartyAttr
	ld a, c
	ld [wBattleMonItem], a
	ld [hl], a
	ld a, b
	ld [wEnemyMonItem], a
	ld a, [wBattleMode]
	dec a
	jr z, .swapped
	ld a, MON_ITEM
	call OTPartyAttr
	ld [hl], b

.swapped
	ld hl, SwappedItemsText
	farcall AnimateCurrentMoveText
; Status cures apply immediately. HP recovery waits for the normal item check.
	call .check_cure
	farcall BattleCommand_SwitchTurn
	call .check_cure
	farjp BattleCommand_SwitchTurn

.check_cure
	farcall UseHeldStatusHealingItem
	farjp UseConfusionHealingItem

.failed
	farjp BattleEffect_ButItFailed
