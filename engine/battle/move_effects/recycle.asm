BattleCommand_Recycle:
; In Gen III the used item stays with the position when the user switches.
	ld hl, wPlayerUsedItem
	ld de, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .check
	ld hl, wEnemyUsedItem
	ld de, wEnemyMonItem
.check
	ld a, [de]
	and a
	jr nz, .failed
	ld a, [hl]
	and a
	jr z, .failed
	ld [hl], NO_ITEM
	ld [de], a
	ld [wNamedObjectIndex], a
	ld b, a
	ldh a, [hBattleTurn]
	and a
	jr z, .party
	ld a, [wBattleMode]
	dec a
	jr z, .found
.party
	ld a, MON_ITEM
	call UserPartyAttr
	ld [hl], b
.found
	call GetItemName
	ld hl, RecycledItemText
	jmp AnimateCurrentMoveText

.failed
	ld hl, ButItFailedText
	jmp AnimateFailedMoveText
