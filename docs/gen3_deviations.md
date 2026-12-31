# Where CSE differs from Generation III

If you're building a game on `gen3`, use these rules when balancing battles, setting encounter rates and importing game data. CSE keeps some of Crystal's systems and borrows a few mechanics from later games.

The comparisons describe intended behavior. Check the [regression report](https://github.com/vulcandth/cse-test-suite/blob/main/docs/regressions.md) for known implementation issues. When changing a rule, update its comparison and source here.

## Battle rules

### Teleport

In [Generation III](https://wiki.pokemonwiki.com/wiki/テレポート), a lower level alone cannot make Teleport fail. The [Ruby](https://github.com/pret/pokeruby/blob/5784633ce4ef7ade1a7f2d2d0c288e3d5e6cdd7f/data/battle_scripts_1.s#L2016-L2029), [FireRed](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/battle_scripts_1.s#L1921-L1934) and [Emerald](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/data/battle_scripts_1.s#L1925-L1938) scripts check whether escape is allowed.

[CSE's Teleport routine](../engine/battle/move_effects/teleport.asm) applies that rule to the player. Wild Pokémon keep the [level check from core](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/ed3707e1d656c672b3df6bdcb29e43f73bb21252). Trainer battles, trapping and scripted encounters can still prevent escape.

| User in an otherwise escapable battle | Result |
| --- | --- |
| Player, any level | Escapes without a level roll. |
| Wild Pokémon at least as high in level as the player's active Pokémon | Escapes without a level roll. |
| Lower-level wild Pokémon | Draw an integer from 0 through the sum of the two levels, inclusive. Escape if the draw is at least one quarter of the player's level, rounded down. |

A wild level 59 Abra facing a level 60 lead draws from 0 through 119. A 14 fails and a 15 succeeds, giving Abra a 105/120 chance to flee. A player's level 59 Abra facing a level 60 wild Pokémon skips that draw.

### Blizzard in hail

CSE [introduced hail with a Blizzard accuracy override](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/35ba925520912dbca0e1a4bf15381b9f35b9d501). In hail, Blizzard skips the ordinary accuracy check. [Generation III](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/battle_script_commands.c#L1080-L1107) still checks accuracy. [The hail bonus](https://wiki.pokemonwiki.com/wiki/ふぶき) arrived in Generation IV. This does not bypass Protect.

## Catching Pokémon

The [CSE capture routines](../engine/items/poke_balls.asm) use the following bonuses. These multipliers modify the catch calculation. A 4× bonus does not guarantee a catch. The comparison column follows [Emerald's capture code](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/battle_script_commands.c#L9939-L9995).

| Condition | CSE `gen3` | Generation III |
| --- | --- | --- |
| Sleep or freeze | [2.5×](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/1b6c691030cabe58b239a2cc96655a0be978ebef) | 2× |
| Net Ball against a Water or Bug type | [3.5×](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/b4aac1a19690d922ef08df28d35058161d984694) once, even if both types match | 3× |
| Repeat Ball against a species already caught | [3.5×](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/ea92d0c5bde2f0850064789523aec04f4ad9cd22) | 3× |
| Dive Ball | [3.5× while surfing or fishing](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/8397a9d65d884115b71b53406d4d341bac597593) | 3.5× underwater |
| Nest Ball against a level L Pokémon | [Gen VI/VII](https://wiki.pokemonwiki.com/wiki/ネストボール) bonus through level 29, then 1× | `max(1, (40 − L) / 10)` |
| Timer Ball after T completed turns | [`min(4, 1 + 3T / 10)`](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/9713e579a97622686a0144f4092236121162f132) | `min(4, 1 + T / 10)` |

**Nest Ball.** Like the Net Ball and Repeat Ball bonuses, this follows the Generation VII rule. Through level 29, use `floor((41 − L) × 4096 / 10) / 4096`. At level 30 and above, use 1×. The cutoff matters because Generation V still gives a small bonus at level 30. At level 29 the multiplier is 4915/4096, so a healthy Eevee at full HP has an adjusted rate of 17. Treating the multiplier as exactly 1.2 would give 18. At level 30 the same Eevee has a rate of 15.

**Timer Ball example.** The opening throw has zero completed turns and a 1× bonus. After ten completed turns CSE reaches 4×, while Generation III reaches 2× and needs thirty turns to reach 4×. CSE's faster increase resembles [Generation V onward](https://wiki.pokemonwiki.com/wiki/タイマーボール). CSE adds exactly 3/10 per turn. The later games use 1229/4096, which can round differently.

**Johto balls.** CSE keeps Kurt's seven Apricorn Balls and the Bug-Catching Contest's Park Ball. They are absent from the [Generation III ball list](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/constants/items.h#L8-L21). In particular, the [Fast Ball](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/65385375fadd4ac1d1382cca616e22557ddccc91) uses the [HeartGold and SoulSilver rule](https://wiki.pokemonwiki.com/wiki/スピードボール). A base Speed of 100 or more gives 4×. Speed stages have no effect.

## Encounter tables and lead abilities

[Emerald](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L268-L303) can choose a level within a range. [CSE's encounter tables and ability handlers](../engine/overworld/wildmons.asm) adapt those effects to Crystal's weighted slots and fixed base levels.

| Lead ability | CSE design | Emerald |
| --- | --- | --- |
| Flash Fire | A 50% chance to prefer Fire types if any qualify. | [Only Magnet Pull and Static](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L422-L448) select by type. |
| Magnet Pull, Static and Flash Fire | Keep the encounter weights when picking a matching slot. Two matching slots weighted 30 and 10 give a 3 to 1 split when the effect activates. | [Matching slots have equal weight](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L915-L933). |
| Hustle, Pressure and Vital Spirit | On a successful 50% roll, raise the selected level by one eighth, rounded down, with a minimum increase of one and a cap of level 100. | A successful roll chooses the maximum of the slot's level range. |
| Intimidate and Keen Eye | Halve the encounter rate for a wild Pokémon at least five levels below the first conscious party member. | [Use the first party slot's level and a separate rejection roll](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L897-L912). |

**Wild level example.** If the selected slot always gives a level 16 Rattata, [Emerald](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L268-L303) cannot raise it above 16. [Platinum on grass](https://github.com/pret/pokeplatinum/blob/main/src/overlay006/wild_encounters.c#L1511-L1529) looks for a higher slot for the same species. CSE can produce a level 18 Rattata even if the table has no such entry. Repel checks the raised level, so a level 18 lead lets that encounter through. [Ruby and Sapphire](https://github.com/pret/pokeruby/blob/5784633ce4ef7ade1a7f2d2d0c288e3d5e6cdd7f/src/wild_encounter.c#L235-L256) and [FireRed and LeafGreen](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/src/wild_encounter.c#L155-L172) give these abilities no level bonus.

CSE [added these field effects](https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/d81909595524ede4c762f8b22c0dfea752c0fa2f). An [ability ID](../constants/ability_constants.asm) alone does not imply that its battle effect is implemented.

## When the Generation III games differ

- **Baton Pass.** CSE follows FireRed and Emerald. After a successful pass, Sketch can copy the announced Baton Pass. Mimic checks the new battler's move history, which the switch cleared. Ruby treats the successful pass differently for Sketch. See the [move history comparison](https://github.com/vulcandth/cse-test-suite/blob/3dc1939b55da7b032b1c86a05d6c492ac4cde254/docs/sources.md#baton-pass-history-in-gen-iii).
- **Mail.** CSE protects held Mail from [theft](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/battle_script_commands.c#L2770-L2784) and [Trick](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/battle_script_commands.c#L9216-L9229), as in Emerald. Some [Ruby and Sapphire versions](https://bulbapedia.bulbagarden.net/wiki/Mail#In_the_core_series_games) allowed exceptions.

## Crystal systems that affect a port

### Eevee's friendship evolutions

Level up Eevee with [at least 220 friendship](https://wiki.pokemonwiki.com/wiki/進化) and no Everstone. The result depends on the clock.

| Game | Espeon | Umbreon |
| --- | --- | --- |
| [CSE](../data/pokemon/evos_attacks_kanto.asm) | 04:00–16:59 | 17:00–03:59 |
| [Ruby, Sapphire and Emerald](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/pokemon.c#L5534-L5548) | 12:00–23:59 | 00:00–11:59 |
| [FireRed and LeafGreen](https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/src/pokemon.c#L5057-L5075) | Unavailable | Unavailable |

CSE groups [morning and day, then evening and night](../engine/rtc/rtc.asm). [Evening starts at 17:00](../constants/misc_constants.asm), so an Eevee that levels up at 17:30 evolves into Umbreon in CSE and Espeon in Emerald. For evolutions that follow CSE's clock, use `TR_MORNDAY` and `TR_EVENITE` in the evolution table.

### Other Crystal systems

- **Whirlpool.** Keep Whirlpool protected alongside the [eight Gen III HMs](../constants/item_constants.asm). Johto still [checks for Whirlpool](../engine/events/overworld.asm) to cross whirlpools. Losing the move there can strand the player. The [protected move list](../home/hm_moves.asm) prevents ordinary move replacement and release through Bill's PC. HM06 still teaches Rock Smash, as in [Emerald](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/constants/tms_hms.h#L56-L64).
- **Move IDs.** CSE omits Follow Me and Helping Hand from its [singles move list](../constants/move_constants.asm). Use the named constants when importing movesets. For example, Trick is 269 in CSE and [271 in Emerald](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/constants/moves.h#L270-L275).
- **Berries.** CSE keeps the Johto items. [MysteryBerry restores 5 PP](../engine/items/item_effects.asm). A [Leppa Berry restores 10 PP in Emerald](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/data/items.h#L1689-L1696). After reaching Goldenrod, the [post-battle Shuckle check](../engine/events/pokerus/pokerus.asm) has a 1 in 16 chance to turn a held Berry into Berry Juice. It checks the first eligible Shuckle in the party.
- **PC capacity.** [Newbox](../constants/pokemon_data_constants.asm) gives players 15 boxes of 20 Pokémon, or 300 usable slots. [Emerald](https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/pokemon_storage_system.h#L4-L7) has 14 boxes of 30, or 420 slots.
- **Battle Tower.** CSE keeps [Crystal's ten groups of opponents](../data/battle_tower/parties.asm) for levels 10 through 100 in steps of ten. The [Generation III Tower](https://wiki.pokemonwiki.com/wiki/バトルタワー_(第三世代)) offers level 50 and level 100 in Ruby and Sapphire, or level 50 and Open Level in Emerald.
