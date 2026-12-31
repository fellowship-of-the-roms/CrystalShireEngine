# Differences from Generation II

This guide compares the `core` branch of CrystalShireEngine (CSE) with Pokémon Crystal.
The reference game is the English version of Pokémon Crystal (1.0).

The [regression report][report] shows the test results for `core`.

- [Time of day and Eevee](#time-of-day-and-eevee)
- [Stats and experience](#stats-and-experience)
- [Poké Balls and status conditions](#poké-balls-and-status-conditions)
- [Battle rules](#battle-rules)
- [Pokérus](#pokérus)
- [Bill's PC](#bills-pc)
- [Controls and displays](#controls-and-displays)
- [Species, moves, and items](#species-moves-and-items)

## Time of day and Eevee

CSE has four time periods.
For grass encounters, CSE uses the night data in the evening.

| Time | CSE | Crystal |
| --- | --- | --- |
| Morning | 04:00–09:59 | 04:00–09:59 |
| Day | 10:00–16:59 | 10:00–17:59 |
| Evening | 17:00–19:59 | No evening period |
| Night | 20:00–03:59 | 18:00–03:59 |

For these evolutions, Eevee must have a friendship value of 220 or more and no Everstone.
The game uses the time when Eevee gets a new level.

| Evolution | CSE | Crystal |
| --- | --- | --- |
| Espeon | 04:00–16:59 | 04:00–17:59 |
| Umbreon | 17:00–03:59 | 18:00–03:59 |

**Example**

At 17:30, the result is Umbreon in CSE and Espeon in Crystal.

**Sources**

[CSE clock][clock] · [Grass encounters][grass] · [Eevee data][evolve] · [Evolution check][eve-time] · [Crystal clock][old-clock] · [Crystal evolution data][old-evolve]

## Stats and experience

CSE uses effort values (EVs) for the six stats of a Pokémon.
Crystal uses stat experience.

| Property | CSE | Crystal |
| --- | --- | --- |
| Values for each Pokémon | Six EV fields | Five fields for stat experience |
| Special Attack and Special Defense | One EV field for each stat | One Special value for the two stats |
| Maximum for each stat | 252 EVs | 65,535 points of stat experience |
| Maximum for all stats | 510 EVs | 327,675 points (5 × 65,535) |

**Example**

A Pokémon has 252 EVs for Attack and 252 EVs for Speed.
Only 6 more EVs are possible.

CSE keeps the determinant values (DVs) from Crystal.
Special Attack and Special Defense use the same DV.
Each of these stats has its own EV field.

### Exp. Share

A Pokémon in battle with Exp. Share can get two parts of the experience.
It gets one part as a participant and one part for Exp. Share.
CSE gives this Pokémon only one set of EVs.

For example, a battle against [Eevee][eevee-data] gives 1 EV for Special Defense.
If the participant has Pokérus, it gets 2 EVs.
The same EV limits apply.

**Sources**

[CSE stat data][stats] · [EVs in battle][ev] · [Stat formulas][stats-formula] · [Exp. Share tests][share] · [Crystal stat data][old-stats] · [Crystal stat experience][orig-exp]

## Poké Balls and status conditions

A Poké Ball can change the catch rate.
With a 4× multiplier, the player does not always get the Pokémon.

| Poké Ball | CSE | Crystal |
| --- | --- | --- |
| Moon Ball | 4× if a Moon Stone can cause the evolution of the wild Pokémon | 1× for all species |
| Love Ball | 8× for the same species and opposite genders | 8× for the same species and the same gender |
| Fast Ball | 4× for each species in the three [flee lists][flee] | 4× only for Magnemite, Grimer, and Tangela |
| Heavy Ball | CSE uses the Pokédex weight for each species. | Crystal reads the incorrect data bank for Kadabra, Tauros, and Sunflora. |

The Love Ball compares the active Pokémon of the player with the wild Pokémon.
If one of them has no gender, the multiplier is 1×.

**Example**

The first flee list includes Eevee.
The Fast Ball multiplier for Eevee is 4× in CSE and 1× in Crystal.

### Status bonus

The game uses the hit points (HP) of the wild Pokémon to calculate the catch rate.
Then the game adds the status bonus.
The Level Ball does not use HP or the status bonus.

| Status of the wild Pokémon | CSE | Crystal |
| --- | ---: | ---: |
| Poison, burn, or paralysis | +5 | 0 |
| Sleep or freeze | +10 | +10 |
| No status condition | 0 | 0 |

**Sources**

[CSE catch rate][catch] · [Crystal catch rate][old-catch] · [Crystal Poké Balls][old-balls] · [Heavy Ball data banks][old-heavy]

## Battle rules

### Teleport

The table gives the result for wild battles if no trap or battle script prevents escape.
Teleport cannot end a Trainer battle.

| Pokémon that uses Teleport | CSE | Crystal |
| --- | --- | --- |
| Pokémon at the same level as the opponent or higher | Escape | Escape |
| Player's Pokémon at a lower level | Level check | Level check |
| Wild Pokémon at a lower level | Level check | Escape |

For the level check, the game selects a random integer from 0 to the sum of the two levels.
The range includes the two limits.
The minimum value for escape is `floor(opponent level / 4)`.
For these values, `floor` removes the part after the decimal point.

**Example**

A wild Abra at level 59 uses Teleport.
The active Pokémon of the player is at level 60.
CSE selects a number from 0 to 119.
The values 0 to 14 prevent escape.
Abra can escape with 105 of the 120 values (15 to 119).

**Sources**

[CSE Teleport][teleport] · [Crystal Teleport][old-teleport]

### Moves and held items

| Condition | CSE | Crystal |
| --- | --- | --- |
| The user of [Belly Drum][drum] does not have sufficient HP. | No change in Attack | [Attack can increase by two stages.][old-drums] |
| Item that increases the damage of Dragon-type moves by 10% | [Dragon Fang][fang] | [Dragon Scale][scale] |
| A wild Pokémon uses Transform before capture. | The Pokémon keeps its initial species. | The game gives the player [a Ditto][old-transform]. |

### Results of the comparison tests

The [emulator tests][controls] compare CSE and Crystal in the same conditions.
The results show four differences in battle and one difference in [Pokérus](#pokérus).

| Condition | CSE | Crystal |
| --- | --- | --- |
| The opposing Trainer selects a switch. [Spikes][spikes] are on the Trainer's side. | Spikes cause damage if the new Pokémon does not have the Flying type. | No damage from Spikes |
| The opposing Trainer uses Baton Pass before the player uses [Pursuit][pursuit]. | Pursuit hits the new Pokémon at its usual power. | Pursuit hits the new Pokémon at 2× the usual power. |
| [Lock-On or Mind Reader][aim] is active. The target uses Fly or Dig. | Foresight and moves that decrease stats can hit the target. | A second check prevents these effects. |
| The last move has 0 power points (PP) and one or more PP Ups. | [Disable][disable] has no effect. | Disable can start with 0 PP. |

**Example**

In the Pursuit test, Raichu hits the new Eevee after Baton Pass.
The damage is 24 HP in CSE and 48 HP in Crystal.

In a second test, the Trainer selects a switch without Baton Pass.
Pursuit hits Eevee before the switch.
The damage is 48 HP in each game.

## Pokérus

The first two Pokémon in a party have Pokérus.
The second Pokémon has four days of infection remaining.
The third Pokémon has no infection.

When CSE does the transmission check from the first slot to the third, it reads four days.
The third Pokémon can get Pokérus.
Crystal reads zero days for the second Pokémon and stops the check.

**Sources**

[CSE Pokérus][pokerus] · [Four-day infection test][four-days]

## Bill's PC

| Capacity | CSE | Crystal |
| --- | ---: | ---: |
| Boxes | 15 | 14 |
| Slots in each box | 20 | 20 |
| Total slots | 300 | 280 |

### Box slots and database records

Newbox is the storage system in CSE.
A box slot gives the position of a Pokémon in a box.
A database record contains the data for that Pokémon.

Newbox has 320 database records for 300 slots.
Before the next save, the game can use two records for the same Pokémon.
One record contains the saved data.
The other record contains the new data.
The limit for the boxes stays at 300 Pokémon.

**Example**

The party and all 300 box slots are full.
There is one free record.
The player cannot start the [Bug-Catching Contest][trainer] because there is no free box slot.

If no database record is free, `VAR_BOXSPACE` is zero.
If records are free, CSE counts empty slots up to the number of free records.
The maximum value of `VAR_BOXSPACE` is 255.

**Sources**

[CSE capacity][stats] · [Crystal capacity][old-box] · [Database records][newbox] · [Box data][sram] · [Free space][free] · [Contest test][contest]

## Controls and displays

| Function | CSE | Crystal |
| --- | --- | --- |
| Movement on foot | The Running Shoes increase the speed while the player holds the B Button. | Walking speed only |
| Trainer Card | The first Kanto Badge gives access to a third page for Kanto Badges. | The card shows only the Johto Badges. |
| Low HP alarm | Short signal | Continuous signal |
| Weather in battle | A weather icon shows the active weather. | No weather icon |

**Sources**

[Player movement][walk] · [Trainer Card][card] · [Low HP alarm][alarm] · [Weather icon][weather] · [CSE features][features]

## Species, moves, and items

Crystal uses 8-bit identifiers (IDs) for species, moves, and items.
CSE uses 16-bit indexes for the same data.
The game can give an index a temporary 8-bit ID.

| Data | From ID to index | From index to ID |
| --- | --- | --- |
| Species | `GetPokemonIndexFromID` | `GetPokemonIDFromIndex` |
| Move | `GetMoveIndexFromID` | `GetMoveIDFromIndex` |
| Item | `GetItemIndexFromID` | `GetItemIDFromIndex` |

**Example**

`MOON_STONE` is an item index.
The [Moon Ball routine][catch] uses `GetItemIDFromIndex` to get the ID for the evolution check.

**Sources**

[Conversion routines][convert] · [Item indexes][item-index] · [Crystal item IDs][old-items]

[report]: https://github.com/vulcandth/cse-test-suite/blob/main/docs/regressions.md
[clock]: ../engine/rtc/rtc.asm
[grass]: ../engine/overworld/wildmons.asm
[evolve]: ../data/pokemon/evos_attacks_kanto.asm
[eve-time]: ../engine/pokemon/evolve.asm
[old-clock]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/constants/misc_constants.asm#L35-L40
[old-evolve]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/data/pokemon/evos_attacks.asm#L1797-L1800
[eevee-data]: ../data/pokemon/base_stats/eevee.asm
[stats]: ../constants/pokemon_data_constants.asm
[ev]: ../engine/battle/core.asm
[stats-formula]: ../engine/pokemon/move_mon.asm
[share]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/74
[old-stats]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/constants/pokemon_data_constants.asm#L81-L89
[orig-exp]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/engine/battle/core.asm#L7018-L7077
[flee]: ../data/wild/flee_mons.asm
[catch]: ../engine/items/item_effects.asm
[old-catch]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/engine/items/item_effects.asm#L285-L372
[old-balls]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/engine/items/item_effects.asm#L756-L1040
[old-heavy]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/docs/bugs_and_glitches.md#heavy-ball-uses-wrong-weight-value-for-three-pokémon
[teleport]: ../engine/battle/move_effects/teleport.asm
[old-teleport]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/engine/battle/move_effects/teleport.asm
[drum]: ../engine/battle/move_effects/belly_drum.asm
[old-drums]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/engine/battle/move_effects/belly_drum.asm#L1-L13
[fang]: ../data/items/attributes.asm
[scale]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/data/items/attributes.asm#L298-L313
[old-transform]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/engine/items/item_effects.asm#L433-L461
[controls]: https://github.com/vulcandth/cse-test-suite/blob/a2d0414aa3e38148e2ad4092f6d2c88e7918c3d4/docs/sources.md#original-crystal-comparison
[spikes]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/72
[pursuit]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/73
[aim]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/57
[disable]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/64
[pokerus]: ../engine/events/pokerus/pokerus.asm
[four-days]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/71
[trainer]: ../maps/Route35NationalParkGate.asm
[old-box]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/constants/pokemon_data_constants.asm#L137-L142
[newbox]: ../engine/pc/bills_pc.asm
[sram]: ../ram/sram.asm
[free]: ../engine/overworld/variables.asm
[contest]: https://github.com/fellowship-of-the-roms/CrystalShireEngine/pull/70
[walk]: ../engine/overworld/player_movement.asm
[card]: ../engine/menus/trainer_card.asm
[alarm]: ../audio/engine.asm
[weather]: ../engine/battle/core.asm
[features]: ../README.md#features
[convert]: ../home/16bit.asm
[item-index]: ../constants/item_constants.asm
[old-items]: https://github.com/pret/pokecrystal/blob/d3fbbe803e2f899c4edb16090cee2b746ccbf42c/constants/item_constants.asm
