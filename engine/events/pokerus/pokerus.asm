GivePokerusAndConvertBerries:
	call ConvertBerriesToBerryJuice
	ld hl, wPartyMon1PokerusStatus
	ld a, [wPartyCount]
	ld b, a
	ld de, PARTYMON_STRUCT_LENGTH
; Check to see if any of your Pokemon already has Pokerus.
; If so, sample its spread through your party.
; This means that you cannot get Pokerus de novo while
; a party member has an active infection.
.loopMons
	ld a, [hl]
	and $f
	jr nz, .TrySpreadPokerus
	add hl, de
	dec b
	jr nz, .loopMons

; If we haven't been to Goldenrod City at least once,
; prevent the contraction of Pokerus.
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_REACHED_GOLDENROD_F, [hl]
	ret z
	call Random
	ldh a, [hRandomAdd]
	and a
	ret nz
	ldh a, [hRandomSub]
	cp 3
	ret nc ; 3/65536 chance (00 00, 00 01 or 00 02)
	ld a, [wPartyCount]
	ld b, a
.randomMonSelectLoop
	call Random
	and $7
	cp b
	jr nc, .randomMonSelectLoop
	ld hl, wPartyMon1PokerusStatus
	call GetPartyLocation ; get pokerus byte of random mon
	ld a, [hl]
	and $f0
	ret nz ; if it already has pokerus, do nothing
.randomPokerusLoop ; Simultaneously sample the strain and duration
	call Random
	and a
	jr z, .randomPokerusLoop
	ld b, a
	and $f0
	jr z, .load_pkrs
	ld a, b
	and $7
	inc a
.load_pkrs
	ld b, a ; this should come before the label
	swap b
	and $3
	inc a
	add b
	ld [hl], a
	ret

.TrySpreadPokerus:
	call Random
	cp 33 percent + 1
	ret nc ; 1/3 chance

; b counts the remaining slots, including the current one.
; Copy the full status byte without refreshing its remaining days.
.scan
	ld a, [hl]
	and $f
	jr z, .advance
	ld c, [hl]
	ld a, [wPartyCount]
	cp b
	jr z, .right
	ld de, -PARTYMON_STRUCT_LENGTH
	add hl, de
	ld a, [hl]
	and a
	jr nz, .back
	ld [hl], c
.back
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de

.right
	dec b
	ret z
	add hl, de
	ld a, [hl]
	and a
	jr nz, .scan
	ld [hl], c
; Skip the slot we just updated.
.advance
	dec b
	ret z
	add hl, de
	jr .scan

ConvertBerriesToBerryJuice:
; If we haven't been to Goldenrod City at least once,
; prevent Shuckle from turning held Berry into Berry Juice.
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_REACHED_GOLDENROD_F, [hl]
	ret z
	call Random
	cp 1 out_of 16 ; 6.25% chance
	ret nc
	ld hl, SHUCKLE
	call GetPokemonIDFromIndex
	ld [wTempSpecies], a
	ld hl, wPartyMons
	ld a, [wPartyCount]
.partyMonLoop
	push af
	push hl
	ld a, [wTempSpecies]
	cp [hl]
	jr nz, .loopMon
	ld bc, MON_ITEM
	add hl, bc
	ld a, [hl]
	push hl
	call GetItemIndexFromID
	ld a, h
	cp HIGH(BERRY)
	jr nz, .checked_berry
	ld a, l
	cp LOW(BERRY)
.checked_berry
	pop hl
	jr z, .convertToJuice

.loopMon
	pop hl
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop af
	dec a
	jr nz, .partyMonLoop
.done
	xor a
	ld [wTempSpecies], a
	ret

.convertToJuice
	push hl
	ld hl, BERRY_JUICE
	call GetItemIDFromIndex
	pop hl
	ld [hl], a
	pop hl
	pop af
	jr .done
