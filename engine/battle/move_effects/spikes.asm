BattleCommand_Spikes:
	ld hl, wEnemyScreens
	ldh a, [hBattleTurn]
	and a
	jr z, .got_screens
	ld hl, wPlayerScreens
.got_screens

	ld a, [hl]
	and SCREENS_SPIKES_MASK
	cp 3
	jr z, .failed
	inc [hl]

	ld hl, SpikesText
	farjp AnimateCurrentMoveText

.failed
	farjp FailMove
