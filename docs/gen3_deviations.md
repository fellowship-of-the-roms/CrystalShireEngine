<a name="where-cse-differs-from-generation-iii"></a>

# Differences from Generation III

This guide compares the `gen3` branch of CrystalShireEngine (CSE) with Pokémon Emerald.
Emerald is the reference game for Generation III.
The tables also show differences for Ruby, Sapphire, FireRed, and LeafGreen.

The [regression report][report] shows the test results for `gen3`.

- [Battle rules](#battle-rules)
- [Catching Pokémon](#catching-pokémon)
- [Encounter tables and lead abilities](#encounter-tables-and-lead-abilities)
- [Differences between the Generation III games](#differences-between-the-generation-iii-games)
- [Eevee's friendship evolutions](#eevees-friendship-evolutions)
- [Hidden Machines and Whirlpool](#hidden-machines-and-whirlpool)
- [Move numbers](#move-numbers), [Berries](#berries), and [effort values](#effort-values)
- [Bill's PC](#bills-pc) and [the Battle Tower](#battle-tower)

## Battle rules

### Teleport

The table gives the result for wild battles if no trap or battle script prevents escape.
Teleport cannot end a Trainer battle.

| Pokémon that uses Teleport | CSE | Generation III |
| --- | --- | --- |
| Player's Pokémon at all levels | Escape | Escape |
| Wild Pokémon at the same level as the opponent or higher | Escape | Escape |
| Wild Pokémon at a lower level | Level check | Escape |

CSE keeps the level check from the `core` branch for wild Pokémon.
CSE selects a random integer from 0 to the sum of the two levels.
The range includes the two limits.
The minimum value for escape is `floor(P / 4)`.
`P` is the level of the active Pokémon of the player.
For these values, `floor` removes the part after the decimal point.

**Example**

A wild Abra at level 59 uses Teleport.
The active Pokémon of the player is at level 60.
CSE selects a number from 0 to 119.
The values 0 to 14 prevent escape.
Abra can escape with 105 of the 120 values (15 to 119).

If the player uses Abra at level 59, CSE does not compare the two levels.

**Sources**

[CSE Teleport][teleport] · [Level check in core][core-teleport] · [Ruby][ruby-teleport] · [FireRed][red-teleport] · [Emerald][emerald-teleport] · [Japanese Pokémon Wiki][jp-teleport]

### Blizzard in hail

In hail, CSE ignores the usual accuracy check for Blizzard.
This effect started in Generation IV.
Emerald uses the usual accuracy check in hail.
Protect can stop Blizzard in each game.

**Sources**

[CSE accuracy check][hail] · [CSE change][cse-hail] · [Emerald accuracy check][emerald-hail] · [Japanese Pokémon Wiki][jp-hail]

## Catching Pokémon

The game uses these multipliers to calculate the catch rate.
With a 4× multiplier, the player does not always get the Pokémon.

| Condition | CSE | Emerald |
| --- | --- | --- |
| [Sleep or freeze][sleep] | 2.5× | 2× |
| [Net Ball][net] for a Water type or a Bug type | 3.5× | 3× |
| [Repeat Ball][repeat] for a species with the Caught flag in the Pokédex | 3.5× | 3× |
| [Dive Ball][dive] | 3.5× during Surf or fishing | 3.5× below the water surface |
| Nest Ball at level 29 | 4915/4096× | 1.1× |
| [Timer Ball][timer] after 10 turns | 4× | 2× |

If the Pokémon has the Water and Bug types, the Net Ball gives only one bonus.

**Sources**

[CSE catch rate][catch] · [Emerald catch rate][emerald-catch]

### Nest Ball

`L` is the level of the wild Pokémon.
CSE uses the multiplier from Generations VI and VII.
In [Generation V][jp-nest], the bonus also applies at level 30.

| Level | CSE | Emerald |
| --- | --- | --- |
| 1 to 29 | `floor((41 − L) × 4096 / 10) / 4096` | `(40 − L) / 10` |
| 30 to 100 | 1× | 1× |

**Example**

[Eevee][eevee-data] has a base catch rate of 45.
In this example, Eevee has full hit points (HP) and no status condition.

| Level | Multiplier | Catch rate in CSE |
| --- | --- | ---: |
| 29 | 4915/4096 | 17 |
| 30 | 1 | 15 |

At level 29, `floor(45 × 4915 / 4096 / 3)` gives 17.
The value 1.2 for the multiplier gives an incorrect result of 18.

### Timer Ball

`T` is the number of completed turns.
At the start of the first turn, `T = 0`.
The maximum multiplier is 4× in each game.

| Timer Ball | CSE | Emerald |
| --- | --- | --- |
| Multiplier | `min(4, 1 + 3T / 10)` | `min(4, 1 + T / 10)` |
| First turn | 1× | 1× |
| After 10 turns | 4× | 2× |
| After 30 turns | 4× | 4× |

CSE adds 3/10 for each turn up to the limit.
[Generation V and subsequent games][jp-timer] add 1229/4096.
The two fractions can give different results.

### Johto Poké Balls

CSE includes [Kurt's seven Apricorn Balls][catch-rule] and the Park Ball for the Bug-Catching Contest.
The [Generation III games][emerald-balls] do not have these Poké Balls.

| Poké Ball | Condition in CSE | Multiplier |
| --- | --- | ---: |
| [Fast Ball][fast] | Base Speed of 100 or more | 4× |
| Love Ball | Same species and opposite genders | 8× |
| Moon Ball | A Moon Stone can cause the evolution of the wild Pokémon. | 4× |

[HeartGold and SoulSilver][jp-fast] also use 100 as the minimum base Speed for this bonus.
Changes to the Speed stage have no effect on this bonus.

## Encounter tables and lead abilities

The lead Pokémon is the Pokémon in the first party slot.
The field ability of this Pokémon can be active with 0 HP.
An Egg in this slot has no field ability.

A slot in an encounter table gives a species, a level, and a weight.
A slot with more weight has a higher selection rate.
CSE uses a base level for each slot.
Emerald can use a range of levels.

### Type selection

| Ability | CSE | Emerald |
| --- | --- | --- |
| Flash Fire | Fire type | No type selection |
| Magnet Pull | Steel type | Steel type |
| Static | Electric type | Electric type |

This table applies to encounters on land.
If only some slots have the applicable type, the ability selects that type 50% of the time.
When the ability selects a type, CSE keeps the weights of those slots.
Emerald gives each of those slots the same weight.

If all slots or no slots have the applicable type, Emerald uses the usual slot weights.

**Example**

Only two slots have the Steel type.
Their weights are 30 and 10.
The table shows the selection rates when Magnet Pull selects the Steel type.

| Slot weight | CSE | Emerald |
| --- | ---: | ---: |
| 30 | 75% | 50% |
| 10 | 25% | 50% |

**Sources**

[CSE encounters][encounters] · [Lead ability][cse-lead] · [Emerald field abilities][emerald-lead] · [Emerald type selection][emerald-type] · [Emerald slot weights][emerald-slots] · [Emerald type check][emerald-type-check]

### Hustle, Pressure, and Vital Spirit

The level bonus applies 50% of the time in CSE and Emerald.
The table shows the effect of the bonus.

| Game | Level of the wild Pokémon |
| --- | --- |
| CSE | CSE adds `max(1, floor(L / 8))` to the selected level `L`. The maximum level is 100. |
| [Emerald][emerald-level] | Maximum level of the selected slot |
| [Ruby and Sapphire][ruby-level] | No bonus |
| [FireRed and LeafGreen][red-level] | No bonus |
| [Platinum][platinum-level] in grass | A higher level for the same species if the table has one |

**Example**

The only slot for Rattata gives level 16.
In CSE, the bonus increases the level to 18.
Repel uses the new level.
If the first Pokémon with more than 0 HP is at level 18, Repel does not prevent this encounter.
In Emerald, Rattata stays at level 16.

### Intimidate and Keen Eye

| Condition | CSE | Emerald |
| --- | --- | --- |
| Level for the comparison | First Pokémon with more than 0 HP | Pokémon in the first party slot |
| The wild Pokémon is 5 or more levels lower. | CSE divides the encounter rate by two. | A second check prevents 50% of these encounters. |

**Example**

The first Pokémon is at level 20 and has Intimidate and 0 HP.
The next Pokémon is at level 6 and has full HP.
For a wild Pokémon at level 2, CSE uses the difference of four levels.
The encounter rate does not change.
Emerald uses the difference of 18 levels.

The [ability list][ability] gives the identifiers for the abilities.
An ability in this list can have a field effect without a battle effect.

**Sources**

[CSE field effects][field] · [Level tests][level-test] · [Encounter rate tests][ability-test] · [Emerald level check][emerald-rate]

<a name="when-the-generation-iii-games-differ"></a>

## Differences between the Generation III games

### Baton Pass

Baton Pass changes the active Pokémon.
The new Pokémon has no last move for Mimic.
Sketch uses the last move in the battle text.

| Move after the switch | CSE | FireRed and Emerald | Ruby |
| --- | --- | --- | --- |
| Sketch | Copy of Baton Pass | Copy of Baton Pass | No copy of Baton Pass |
| Mimic | No copy | No copy | No copy |

The [move history comparison][history] gives the source code for each result.

### Mail

In CSE and Emerald, Thief, Covet, and Trick cannot remove held Mail.
The result in [Ruby and Sapphire][mail] can change with the language of the game.

| Game | Thief and Covet can remove Mail | Trick can move Mail |
| --- | --- | --- |
| CSE and Emerald | No | No |
| [Ruby and Sapphire in Japanese][jp-mail] | Yes | Yes |
| Ruby and Sapphire in other languages | [Yes][ruby-theft] | [No][ruby-trick] |

**Sources**

[CSE item theft][cse-theft] · [CSE Trick][cse-trick] · [Emerald item theft][theft] · [Emerald Trick][trick]

<a name="crystal-systems-that-affect-a-port"></a>

## Game data from Crystal

### Eevee's friendship evolutions

For these evolutions, Eevee must have a [friendship value of 220 or more][friendship] and no Everstone.
The game uses the time when Eevee gets a new level.

| Game | Espeon | Umbreon |
| --- | --- | --- |
| [CSE][eevee] | 04:00–16:59 | 17:00–03:59 |
| [Ruby and Sapphire][ruby-eevee], [Emerald][emerald-eevee] | 12:00–23:59 | 00:00–11:59 |
| [FireRed and LeafGreen][red-eevee] | No evolution | No evolution |

In the CSE evolution data, `TR_MORNDAY` includes morning and day.
`TR_EVENITE` includes evening and night.
The [evening period][clock] starts at [17:00][hours].
In Emerald, the [daytime period for evolution][emerald-evo-hours] starts at 12:00.

**Example**

At 17:30, the result is Umbreon in CSE and Espeon in Emerald.

### Other Crystal systems

#### Hidden Machines and Whirlpool

CSE has [eight Hidden Machines (HMs)][machines].
HM06 gives Rock Smash.
HM08 gives Dive.
[Emerald][emerald-hm] has the same eight HMs.

Johto has routes where [Whirlpool][whirlpool] is necessary.
CSE includes Whirlpool in the [protected moves][protected].
There are nine protected moves for eight HMs.

The usual [move selection][replace] does not let the player replace these moves.
The player cannot [release a Pokémon][release] with one of these moves from Bill's PC.

#### Move numbers

CSE has a [move list for single battles][moves].
This list does not include Follow Me or Helping Hand.
A move can have different numbers in the two games.

| Move | CSE | Emerald |
| --- | ---: | ---: |
| Trick | `TRICK` = 269 | [`MOVE_TRICK` = 271][emerald-moves] |

The move constants give the correct numbers for each game.

#### Berries

| Game | Item | Maximum change in power points (PP) |
| --- | --- | ---: |
| CSE | [MysteryBerry][berries] | 5 PP |
| Emerald | [Leppa Berry][leppa] | 10 PP |

The [Berry check][shuckle] starts after the first visit to Goldenrod City.
After battle, CSE changes a held Berry to Berry Juice in 1 of 16 possible results.
This change applies only to the first Shuckle in the party with a Berry.

### Effort values

| Limit | [CSE][stats] | [Emerald][emerald-stats] |
| --- | ---: | ---: |
| Effort values (EVs) for each stat | 252 | 255 |
| Total EVs for each Pokémon | 510 | 510 |

### Bill's PC

| Capacity | [CSE][stats] | [Emerald][emerald-pc] |
| --- | ---: | ---: |
| Boxes | 15 | 14 |
| Slots in each box | 20 | 30 |
| Total slots | 300 | 420 |

The [Newbox system][newbox] in CSE has 314 [database records][sram] for 300 slots.
Before the next save, the game can use two records for the same Pokémon.
One record contains the saved data.
The other record contains the new data.
The limit stays at 300 [box slots][space].

### Battle Tower

| Game | Levels |
| --- | --- |
| [CSE][tower] | 10, 20, 30, 40, 50, 60, 70, 80, 90, and 100 |
| [Ruby and Sapphire][jp-tower] | 50 and 100 |
| [Emerald][jp-tower] | 50 and Open Level |

[report]: https://github.com/vulcandth/cse-test-suite/blob/main/docs/regressions.md
[teleport]: ../engine/battle/move_effects/teleport.asm
[core-teleport]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/ed3707e1d656c672b3df6bdcb29e43f73bb21252
[ruby-teleport]: https://github.com/pret/pokeruby/blob/5784633ce4ef7ade1a7f2d2d0c288e3d5e6cdd7f/data/battle_scripts_1.s#L2016-L2029
[red-teleport]: https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/data/battle_scripts_1.s#L1921-L1934
[emerald-teleport]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/data/battle_scripts_1.s#L1925-L1938
[jp-teleport]: https://wiki.pokemonwiki.com/wiki/テレポート
[hail]: ../engine/battle/effect_commands_1.asm
[cse-hail]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/35ba925520912dbca0e1a4bf15381b9f35b9d501
[emerald-hail]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/battle_script_commands.c#L1080-L1107
[jp-hail]: https://wiki.pokemonwiki.com/wiki/ふぶき
[sleep]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/1b6c691030cabe58b239a2cc96655a0be978ebef
[net]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/b4aac1a19690d922ef08df28d35058161d984694
[repeat]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/ea92d0c5bde2f0850064789523aec04f4ad9cd22
[dive]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/8397a9d65d884115b71b53406d4d341bac597593
[timer]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/9713e579a97622686a0144f4092236121162f132
[catch]: ../engine/items/poke_balls.asm
[emerald-catch]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/battle_script_commands.c#L9939-L9995
[jp-nest]: https://wiki.pokemonwiki.com/wiki/ネストボール
[eevee-data]: ../data/pokemon/base_stats/kanto/eevee.asm
[jp-timer]: https://wiki.pokemonwiki.com/wiki/タイマーボール
[catch-rule]: ../maps/KurtsHouse.asm
[emerald-balls]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/constants/items.h#L8-L21
[fast]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/65385375fadd4ac1d1382cca616e22557ddccc91
[jp-fast]: https://wiki.pokemonwiki.com/wiki/スピードボール
[encounters]: ../engine/overworld/wildmons.asm
[cse-lead]: ../home/pokemon.asm
[emerald-lead]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L509-L524
[emerald-type]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L422-L448
[emerald-slots]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L915-L933
[emerald-type-check]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L935-L952
[emerald-level]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L268-L303
[ruby-level]: https://github.com/pret/pokeruby/blob/5784633ce4ef7ade1a7f2d2d0c288e3d5e6cdd7f/src/wild_encounter.c#L235-L256
[red-level]: https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/src/wild_encounter.c#L155-L172
[platinum-level]: https://github.com/pret/pokeplatinum/blob/main/src/overlay006/wild_encounters.c#L1511-L1529
[ability]: ../constants/ability_constants.asm
[field]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/commit/d81909595524ede4c762f8b22c0dfea752c0fa2f
[level-test]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/164
[ability-test]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/163
[emerald-rate]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/wild_encounter.c#L897-L912
[history]: https://github.com/vulcandth/cse-test-suite/blob/3dc1939b55da7b032b1c86a05d6c492ac4cde254/docs/sources.md#baton-pass-history-in-gen-iii
[mail]: https://bulbapedia.bulbagarden.net/wiki/Mail#In_the_core_series_games
[jp-mail]: https://wiki.pokemonwiki.com/wiki/メール
[ruby-theft]: https://github.com/pret/pokeruby/blob/5784633ce4ef7ade1a7f2d2d0c288e3d5e6cdd7f/src/battle_script_commands.c#L2846-L2852
[ruby-trick]: https://github.com/pret/pokeruby/blob/5784633ce4ef7ade1a7f2d2d0c288e3d5e6cdd7f/src/battle_script_commands.c#L8816-L8822
[cse-theft]: ../engine/battle/move_effects/thief.asm
[cse-trick]: ../engine/battle/move_effects/trick.asm
[theft]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/battle_script_commands.c#L2770-L2784
[trick]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/battle_script_commands.c#L9216-L9229
[friendship]: https://wiki.pokemonwiki.com/wiki/進化
[eevee]: ../data/pokemon/evos_attacks_kanto.asm
[ruby-eevee]: https://github.com/pret/pokeruby/blob/5784633ce4ef7ade1a7f2d2d0c288e3d5e6cdd7f/src/pokemon_3.c#L301-L310
[emerald-eevee]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/pokemon.c#L5534-L5548
[red-eevee]: https://github.com/pret/pokefirered/blob/ce6406d8c2eaf46d543c8a2606de0c3cb1951982/src/pokemon.c#L5057-L5075
[clock]: ../engine/rtc/rtc.asm
[hours]: ../constants/misc_constants.asm
[emerald-evo-hours]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/pokemon.c#L51-L57
[machines]: ../constants/item_constants.asm
[emerald-hm]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/constants/tms_hms.h#L56-L64
[whirlpool]: ../engine/events/overworld.asm
[protected]: ../home/hm_moves.asm
[replace]: ../engine/pokemon/learn.asm
[release]: ../engine/pc/bills_pc_ui.asm
[moves]: ../constants/move_constants.asm
[emerald-moves]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/constants/moves.h#L270-L275
[berries]: ../engine/items/item_effects.asm
[leppa]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/src/data/items.h#L1689-L1696
[shuckle]: ../engine/events/pokerus/pokerus.asm
[stats]: ../constants/pokemon_data_constants.asm
[emerald-stats]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/constants/pokemon.h#L206-L207
[emerald-pc]: https://github.com/pret/pokeemerald/blob/d2e25d26edb99e4341377c8c42af1c41e452a635/include/pokemon_storage_system.h#L4-L7
[newbox]: ../engine/pc/bills_pc.asm
[sram]: ../ram/sram.asm
[space]: ../engine/overworld/variables.asm
[tower]: ../data/battle_tower/parties.asm
[jp-tower]: https://wiki.pokemonwiki.com/wiki/バトルタワー_%28第三世代%29
