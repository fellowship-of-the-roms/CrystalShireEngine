_GetVarAction::
	ld a, c
	cp NUM_VARS
	jr c, .valid
	xor a
.valid
	ld c, a
	ld b, 0
	ld hl, .VarActionTable
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld b, [hl]
	ld a, b
	and RETVAR_EXECUTE
	jr nz, .call
	ld a, b
	and RETVAR_ADDR_DE
	ret nz
	ld a, [de]
	jr .loadstringbuffer2

.call
	jmp _de_

.loadstringbuffer2
	ld de, wStringBuffer2
	ld [de], a
	ret

.VarActionTable:
; entries correspond to VAR_* constants
	; RETVAR_STRBUF2: copy [de] to wStringBuffer2
	; RETVAR_ADDR_DE: return address in de
	; RETVAR_EXECUTE: call function
	dwb wStringBuffer2,                 RETVAR_STRBUF2
	dwb wPartyCount,                    RETVAR_STRBUF2
	dwb .BattleResult,                  RETVAR_EXECUTE
	dwb wBattleType,                    RETVAR_ADDR_DE
	dwb wTimeOfDay,                     RETVAR_STRBUF2
	dwb .CountCaughtMons,               RETVAR_EXECUTE
	dwb .CountSeenMons,                 RETVAR_EXECUTE
	dwb .CountBadges,                   RETVAR_EXECUTE
	dwb wPlayerState,                   RETVAR_ADDR_DE
	dwb .PlayerFacing,                  RETVAR_EXECUTE
	dwb hHours,                         RETVAR_STRBUF2
	dwb .DayOfWeek,                     RETVAR_EXECUTE
	dwb wMapGroup,                      RETVAR_STRBUF2
	dwb wMapNumber,                     RETVAR_STRBUF2
	dwb .UnownCaught,                   RETVAR_EXECUTE
	dwb wEnvironment,                   RETVAR_STRBUF2
	dwb .BoxFreeSpace,                  RETVAR_EXECUTE
	dwb wBugContestMinsRemaining,       RETVAR_STRBUF2
	dwb wXCoord,                        RETVAR_STRBUF2
	dwb wYCoord,                        RETVAR_STRBUF2
	dwb wSpecialPhoneCallID,            RETVAR_STRBUF2
	dwb wNrOfBeatenBattleTowerTrainers, RETVAR_STRBUF2
	dwb wKurtApricornQuantity,          RETVAR_STRBUF2
	dwb wCurCaller,                     RETVAR_ADDR_DE
	dwb wBlueCardBalance,               RETVAR_ADDR_DE
	dwb wBuenasPassword,                RETVAR_ADDR_DE
	dwb wKenjiBreakTimer,               RETVAR_STRBUF2
	dwb .CountUncaughtMons,             RETVAR_EXECUTE

.CountCaughtMons:
; Caught mons. Saturate at 255.
	ld hl, wPokedexCaught
.count_caught_or_seen_mons
	ld bc, wEndPokedexCaught - wPokedexCaught
	call CountSetBits16
	ld a, b
.load_or_saturate
	add -1
	sbc a
	or c
	jr .loadstringbuffer2

.CountSeenMons:
; Seen mons. Saturate at 255.
	ld hl, wPokedexSeen
	jr .count_caught_or_seen_mons

.CountUncaughtMons:
; Mons left to catch. Saturate at 255.
	ld hl, wPokedexCaught
	ld bc, wEndPokedexCaught - wPokedexCaught
	call CountSetBits16
	ld a, LOW(NUM_POKEMON)
	sub c
	ld c, a
	ld a, HIGH(NUM_POKEMON)
	sbc b
	jr .load_or_saturate

.CountBadges:
; Number of owned badges.
	ld hl, wBadges
	ld b, 2
	call CountSetBits
	ld a, [wNumSetBits]
	jmp .loadstringbuffer2

.PlayerFacing:
; The direction the player is facing.
	ld a, [wPlayerDirection]
	and $c
	rrca
	rrca
	jmp .loadstringbuffer2

.DayOfWeek:
; The day of the week.
	call GetWeekday
	jmp .loadstringbuffer2

.UnownCaught:
; Number of unique Unown caught.
	call .count_unown
	ld a, b
	jmp .loadstringbuffer2

.count_unown
	ld hl, wUnownDex
	ld b, 0
.loop
	ld a, [hli]
	and a
	ret z
	inc b
	ld a, b
	cp NUM_UNOWN
	jr c, .loop
	ret

.BoxFreeSpace:
; Count empty box slots, capped by the number of free database entries.
	farcall CheckFreeDatabaseEntries
	and a
	jmp z, .loadstringbuffer2
	ld d, a
	ld e, 0
	ld a, BANK(sNewBox1)
	call OpenSRAM
	ld hl, sNewBox1Entries
	ld b, NUM_BOXES
.next_box
	ld c, MONS_PER_BOX
.next_slot
	ld a, [hli]
	and a
	jr nz, .occupied
	inc e
	ld a, e
	cp d
	jr z, .done_boxes
.occupied
	dec c
	jr nz, .next_slot
	push de
	ld de, sNewBox2 - sNewBox1 - MONS_PER_BOX
	add hl, de
	pop de
	dec b
	jr nz, .next_box
.done_boxes
	call CloseSRAM
	ld a, e
	jmp .loadstringbuffer2

.BattleResult:
	ld a, [wBattleResult]
	and ~BATTLERESULT_BITMASK
	jmp .loadstringbuffer2
