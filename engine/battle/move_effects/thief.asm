KnockOff:
; The shared script checks Substitute before damage, even if the doll breaks.
	ld a, [wEffectFailed]
	and a
	ret nz
	farcall GetOpponentItem
	ld a, [hl]
	and a
	ret z
	ld [hl], NO_ITEM
	ld [wNamedObjectIndex], a

	ldh a, [hBattleTurn]
	and a
	ld hl, wPlayerKnockedOff
	ld a, [wCurBattleMon]
	jr nz, .mark
	ld hl, wEnemyKnockedOff
	ld a, [wBattleMode]
	dec a
	ld a, [wCurOTMon]
	jr nz, .mark
	ld a, [wNamedObjectIndex]
	ld [wWildKnockedOffItem], a
	xor a
.mark
	ld e, a
	ld d, 0
	ld b, SET_FLAG
	call FlagAction
	call GetItemName
	ld hl, KnockedOffText
	jmp StdBattleTextbox

BattleCommand_Thief:
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_KNOCK_OFF
	jr z, KnockOff
	farcall CheckKnockedOffItems
	ret nz
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy

; The player needs to be able to steal an item.

	call .playeritem
	ld a, [hl]
	and a
	ret nz

; The enemy needs to have an item to steal.

	call .enemyitem
	ld a, [hl]
	and a
	ret z

; Can't steal mail.

	ld [wNamedObjectIndex], a
	ld d, a
	farcall ItemIsMail
	ret c

	ld a, [wEffectFailed]
	and a
	ret nz

	ld a, [wLinkMode]
	and a
	jr z, .stealenemyitem

	ld a, [wBattleMode]
	dec a
	ret z

.stealenemyitem
	call .enemyitem
	xor a
	ld [hl], a
	ld [de], a

	call .playeritem
	ld a, [wNamedObjectIndex]
	ld [hl], a
	ld [de], a
	jr .stole

.enemy
; Wild Pokémon and ordinary trainers can deal damage but can't take the item.
	ld a, [wLinkMode]
	and a
	jr nz, .can_steal
	ld a, [wInBattleTowerBattle]
	and a
	ret z

.can_steal
; The enemy can't already have an item.

	call .enemyitem
	ld a, [hl]
	and a
	ret nz

; The player must have an item to steal.

	call .playeritem
	ld a, [hl]
	and a
	ret z

; Can't steal mail!

	ld [wNamedObjectIndex], a
	ld d, a
	farcall ItemIsMail
	ret c

	ld a, [wEffectFailed]
	and a
	ret nz

	call .playeritem
	xor a
	ld [hl], a
	ld [de], a

	call .enemyitem
	ld a, [wNamedObjectIndex]
	ld [hl], a
	ld [de], a

.stole
	call GetItemName
	ld hl, StoleText
	jmp StdBattleTextbox

.playeritem
	ld a, MON_ITEM
	call BattlePartyAttr
	ld d, h
	ld e, l
	ld hl, wBattleMonItem
	ret

.enemyitem
	ld a, MON_ITEM
	call OTPartyAttr
	ld d, h
	ld e, l
	ld hl, wEnemyMonItem
	ret
