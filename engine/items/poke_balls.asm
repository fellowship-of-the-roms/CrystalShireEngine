GetModifiedCaptureRate:
; Modified capture rate uses the following formula:
; (3M - 2H) * b * r * s / (3M)
; M: Max HP, H = Current HP, b = ball bonus
; r = base capture rate, s = status bonus
; Heavy Ball is special: it will interact directly with r, giving
; an additive bonus (or penalty), capped at min 1 and max $ff
	; Check if capture is guaranteed
	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	ld a, $ff
	ret z
	ld a, [wCurItem]
	call GetItemIndexFromID
	ld a, h
	cp HIGH(MASTER_BALL)
	jr nz, .calculate_rate
	ld a, l
	cp LOW(MASTER_BALL)
	ld a, $ff
	ret z

.calculate_rate
	; Start with 3M-2H
	ld hl, wEnemyMonHP
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld h, d
	ld l, e

	; Save M for later division
	push hl
	add hl, de
	add hl, de

	sla c
	rl b
	ld a, l
	sub c
	ldh [hMultiplicand + 2], a
	ld a, h
	sbc b
	ldh [hMultiplicand + 1], a
	xor a
	ldh [hMultiplicand], a

; Keep fractional bonuses in tenths. Nest Ball uses a separate
; fixed-point multiplier after the species and status bonuses.
	ld a, 10
	ldh [hMultiplier], a
	call Multiply

	; * ball bonus
	ld a, [wCurItem]
	call GetItemIndexFromID

; Heavy Ball changes the base rate. Nest Ball needs the exact
; numerator, so keep its level in c through the multiplications.
	assert HIGH(HEAVY_BALL) == HIGH(NEST_BALL)
	ld a, h
	cp HIGH(HEAVY_BALL)
	jr nz, .normal_ball
	ld a, l
	cp LOW(HEAVY_BALL)
	jr z, .heavy_ball
	cp LOW(NEST_BALL)
	jr nz, .normal_ball
	ld a, [wEnemyMonLevel]
	ld c, a
	ld a, [wEnemyMonCatchRate]
	jr .multiply_rate

.heavy_ball
	call HeavyBallCatchRate
	jr .apply_rate

.normal_ball
	ld de, BallMultiplierFunctionTable
.get_multiplier_loop
	ld a, [de]
	inc de
	cp $ff
	jr z, .next_num
	cp l
	jr nz, .skip_entry
.next_num
	ld a, [de]
	cp -1 ; no balls above $ff00
	inc de
	jr z, .skip_or_return_from_ball_fn
	cp h
.got_mult_index
	jr z, .call_ball_function
	inc de
	inc de
	jr .get_multiplier_loop

.skip_entry
	inc de
	inc de
	inc de
	jr .get_multiplier_loop

.call_ball_function
	ld a, [de]
	ld l, a
	inc de
	ld a, [de]
	ld h, a
	call _hl_
.skip_or_return_from_ball_fn

	ld a, [wEnemyMonCatchRate]
.apply_rate
	ld c, 0 ; no Nest Ball bonus
.multiply_rate
	ldh [hMultiplier], a
	call Multiply
	call CheckBallOverflow
	jr z, .pop_hl_and_guarantee

	; * status bonus
	ld a, [wEnemyMonStatus]
	bit FRZ, a
	jr nz, .frozen
	bit PAR, a
	jr nz, .psn_brn_par
	bit BRN, a
	jr nz, .psn_brn_par
	bit PSN, a
	jr nz, .psn_brn_par
	and SLP_MASK
	jr z, .status_done
.frozen
	ln a, 5, 2 ; x2.5
	jr .apply_status_mod
.psn_brn_par
	ln a, 3, 2 ; x1.5
.apply_status_mod
	call MultiplyAndDivide
	call CheckBallOverflow
	jr z, .pop_hl_and_guarantee

.status_done
	ld a, c
	and a
	call nz, NestBallMultiplier

; Divide by 3 and remove the factor of 10. Only divisions remain.
	ld a, 30
	ldh [hDivisor], a
	ld b, 4
	call Divide

; Divide the 24-bit numerator by the full maximum HP in hl.
; The quotient saturates at 255, so at most 256 subtractions are needed.
	pop hl
	ldh a, [hQuotient + 1]
	ld d, a
	ldh a, [hQuotient + 2]
	ld e, a
	ldh a, [hQuotient + 3]
	ld c, a
	ld b, 0
.divide
	ld a, c
	sub l
	ld c, a
	ld a, e
	sbc h
	ld e, a
	jr nc, .count
	ld a, d
	and a
	jr z, .done
	dec d
.count
	inc b
	jr nz, .divide
	dec b ; cap at 255
.done
	ld a, b
	and a
	ret nz
	inc a ; minimum rate is 1
	ret

.pop_hl_and_guarantee
	pop hl
	ld a, $ff
	ret

CheckBallOverflow:
; Returns z if capture rate math is currently more than 24bit, which means
; it has overflowed what we can calculate. This allows us to simply return
; early, because at that point, nothing can stop it from being >$ff.
	ldh a, [hProduct]
	and a
	jr nz, .overflow
	or 1
	ret

.overflow
	xor a
	ret

BallMultiplierFunctionTable:
; table of routines that increase or decrease the catch rate based on
; which ball is used in a certain situation.
	dw ULTRA_BALL,  UltraBallMultiplier
	dw GREAT_BALL,  GreatBallMultiplier
	dw SAFARI_BALL, SafariBallMultiplier
	dw NET_BALL,    NetBallMultiplier
	dw DIVE_BALL,   DiveBallMultiplier
	dw REPEAT_BALL, RepeatBallMultiplier
	dw TIMER_BALL,  TimerBallMultiplier
	dw FAST_BALL,   FastBallMultiplier
	dw LEVEL_BALL,  LevelBallMultiplier
	dw LURE_BALL,   LureBallMultiplier
	dw LOVE_BALL,   LoveBallMultiplier
	dw MOON_BALL,   MoonBallMultiplier
	dw PARK_BALL,   ParkBallMultiplier
	dw -1 ; end

UltraBallMultiplier:
; multiply catch rate by 2
	ln a, 2, 1 ; x2
	jmp MultiplyAndDivide

GreatBallMultiplier:
SafariBallMultiplier:
ParkBallMultiplier:
; multiply catch rate by 1.5
	ln a, 3, 2 ; x1.5
	jmp MultiplyAndDivide

NetBallMultiplier:
; multiply catch rate by 3.5 if mon is water or bug type
	ld a, [wEnemyMonType1]
	cp WATER
	jr z, .ok
	cp BUG
	jr z, .ok
	ld a, [wEnemyMonType2]
	cp WATER
	jr z, .ok
	cp BUG
	ret nz

.ok
	ln a, 7, 2 ; x3.5
	jmp MultiplyAndDivide

DiveBallMultiplier:
; multiply catch rate by 3.5 if surfing or fishing
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .water
	cp PLAYER_SURF_PIKA
	jr z, .water

	ld a, [wBattleType]
	cp BATTLETYPE_FISH
	ret nz

.water
	ln a, 7, 2 ; x3.5
	jmp MultiplyAndDivide

NestBallMultiplier:
; In Gen VI/VII the bonus ends at level 30.
	cp 30
	ret nc
	dec a
	add a
	ld e, a
	ld d, 0
	ld hl, .Bonuses
	add hl, de

; Multiply the 24-bit numerator by a bonus in units of 1/4096.
; Multiply accepts one byte at a time. Save the numerator in b, c and d.
	ldh a, [hMultiplicand]
	ld b, a
	ldh a, [hMultiplicand + 1]
	ld c, a
	ldh a, [hMultiplicand + 2]
	ld d, a

; First multiply by the low byte. Discard the bottom 8 bits
; of this product and save the remaining 24 bits in hl and e.
	ld a, [hli]
	ldh [hMultiplier], a
	call Multiply
	ld a, [hl]
	ldh [hMultiplier], a
	ldh a, [hProduct]
	ld h, a
	ldh a, [hProduct + 1]
	ld l, a
	ldh a, [hProduct + 2]
	ld e, a

; Add the high-byte product, then remove the last 4 fractional bits.
	ld a, b
	ldh [hMultiplicand], a
	ld a, c
	ldh [hMultiplicand + 1], a
	ld a, d
	ldh [hMultiplicand + 2], a
	call Multiply
	ldh a, [hProduct + 3]
	add e
	ldh [hProduct + 3], a
	ldh a, [hProduct + 2]
	adc l
	ldh [hProduct + 2], a
	ldh a, [hProduct + 1]
	adc h
	ldh [hProduct + 1], a
	ldh a, [hProduct]
	adc 0
	ldh [hProduct], a
	ld a, 16
	ldh [hDivisor], a
	ld b, 4
	jmp Divide

.Bonuses:
for level, 1, 30
	dw (41 - level) * 4096 / 10
endr

RepeatBallMultiplier:
; multiply catch rate by 3.5 if enemy mon is already in Pokédex
	ld a, [wTempEnemyMonSpecies]
	push bc
	call CheckCaughtMon
	pop bc
	ret z

	ln a, 7, 2 ; x3.5
	jmp MultiplyAndDivide

TimerBallMultiplier:
; BattleTurn already counted the current turn. Only completed turns add 0.3x.
	ld a, [wTotalBattleTurns]
	cp 2
	ret c
	dec a
	cp 10
	jr c, .scale
	ld a, 10 ; cap at 4x before multiplying
.scale
	ld b, a
	add a
	add b
	add 10
	ldh [hMultiplier], a
	call Multiply
	ln a, 1, 10
	jmp MultiplyAndDivide

FastBallMultiplier:
; multiply catch rate by 4 if the enemy mon's Base Speed is at least 100
	ld a, [wTempEnemyMonSpecies]
	call GetBaseData
	ld a, [wBaseSpeed]
	cp 100
	ret c

	ln a, 4, 1 ; x4
	jmp MultiplyAndDivide

LevelBallMultiplier:
; multiply catch rate by 8 if player mon level / 4 > enemy mon level
; multiply catch rate by 4 if player mon level / 2 > enemy mon level
; multiply catch rate by 2 if player mon level > enemy mon level
	ld a, [wBattleMonLevel]
	ld c, a
	ld a, [wEnemyMonLevel]
	call DoLevelBallMultiplier
	call DoLevelBallMultiplier
DoLevelBallMultiplier:
	cp c
	ret nc ; if player is lower level, we're done here

	push af
	ln a, 2, 1 ; x2
	call MultiplyAndDivide
	pop af
	srl c
	ret

LureBallMultiplier:
; multiply catch rate by 3 if this is a fishing rod battle
	ld a, [wBattleType]
	cp BATTLETYPE_FISH
	ret nz

	ln a, 3, 1 ; x3
	jmp MultiplyAndDivide

GetSpeciesWeight::
	; input: hl = species
	; output: hl = weight
	dec hl
	add hl, hl
	add hl, hl
	; skip height
	inc hl
	inc hl
	jr GetSpeciesAttribute

GetSpeciesHeight::
	; input: hl = species
	; output: hl = height
	dec hl
	add hl, hl
	add hl, hl
GetSpeciesAttribute:
	ld bc, PokemonBodyData
	add hl, bc
	ld a, BANK(PokemonBodyData)
	jmp GetFarWord ; get weight/height

HeavyBallCatchRate:
; subtract 20 from catch rate if weight < 102.4 kg
; else add 0 to catch rate if weight < 204.8 kg
; else add 20 to catch rate if weight < 307.2 kg
; else add 30 to catch rate if weight < 409.6 kg
; else add 40 to catch rate
	ld a, [wEnemyMonSpecies]
	call GetPokemonIndexFromID
	call GetSpeciesWeight

	srl h
	rr l
	ld b, h
	ld c, l

rept 4
	srl b
	rr c
endr
	call .subbc

	srl b
	rr c
	call .subbc

	ld a, [wEnemyMonCatchRate]
	ld b, a
	ld a, h
	jr .compare

.subbc
	; subtract bc from hl
	push bc
	ld a, b
	cpl
	ld b, a
	ld a, c
	cpl
	ld c, a
	inc bc
	add hl, bc
	pop bc
	ret

.compare
	ld c, a
	cp HIGH(1024) ; 102.4 kg
	jr c, .lightmon

	ld hl, .WeightsTable
.lookup
	ld a, c
	cp [hl]
	jr c, .heavymon
	inc hl
	inc hl
	jr .lookup

.heavymon
	inc hl
	ld a, b
	add [hl]
	ret nc
	ld a, $ff
	ret

.lightmon
	ld a, b
	cp 21
	jr c, .minimum
	sub 20
	ret
.minimum
	ld a, 1
	ret

.WeightsTable:
; weight factor, boost
	db HIGH(2048),   0
	db HIGH(3072),  20
	db HIGH(4096),  30
	db HIGH(65280), 40

LoveBallMultiplier:

	; does species match?
	ld a, [wTempEnemyMonSpecies]
	ld c, a
	ld a, [wTempBattleMonSpecies]
	cp c
	ret nz

	farcall CheckOppositeGender
	ret c ; genderless
	ret z ; same gender

	ln a, 8, 1 ; x8
	jmp MultiplyAndDivide

MoonBallMultiplier:
; Multiply catch rate by 4 if mon evolves with moon stone
	push de
	push bc
	ld a, [wTempEnemyMonSpecies]
	call GetPokemonIndexFromID
	ld b, h
	ld c, l
	ld hl, EvosAttacksPointers
	ld a, BANK(EvosAttacksPointers)
	call LoadDoubleIndirectPointer

	ld a, [wCurItem]
	ld c, a
	push hl
	ld hl, MOON_STONE
	call GetItemIDFromIndex
	pop hl
	ld [wCurItem], a
	ld d, h
	ld e, l
	farcall DetermineEvolutionItemResults
	ld a, c
	ld [wCurItem], a
	ld a, d
	or e
	pop bc
	pop de
	ret z

	ln a, 4, 1 ; x4
	jmp MultiplyAndDivide
