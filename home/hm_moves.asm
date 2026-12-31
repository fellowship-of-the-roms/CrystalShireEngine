; HM moves can't be forgotten

IsHM::
; Return carry for HM items.
	call GetItemIndexFromID
	ld a, l
	sub LOW(HM01)
	ld a, h
	sbc HIGH(HM01)
	ccf
	ret

IsHMMove::
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	ld hl, .HMMoves
	ld de, 2
	jmp IsInWordArray

.HMMoves:
	dw CUT
	dw FLY
	dw SURF
	dw STRENGTH
	dw FLASH
	dw ROCK_SMASH
	dw WATERFALL
	dw DIVE
	dw WHIRLPOOL ; still required on Johto maps
	dw -1 ; end
