# w_hunting

Open-source **Butcher & Hunting Economy** resource for **Wraith Framework RedM**, built 100% with **`w_lib`** interfaces and world helpers.

## Features

- **10 RDR2 Butcher Stalls** — Valentine, Strawberry, Blackwater, Saint Denis, Rhodes, Annesburg, Van Horn, Armadillo, Tumbleweed, and Riggs Station with distance-streamed butcher NPCs, map blips (`w.blip`), and unified walk-up prompts (`w.prompt.at` on key **`J`**).
- **Carcass Sales (Shoulder & Horse)** — Sell whole animal carcasses carried on your shoulder or strapped to your nearby horse with quality multipliers (`Poor`, `Good`, `Perfect`) across **68 RDR2 animal models** (including legendary animals).
- **Wild Skinning & Plucking Rewards** — Automatically awards matching meats, pelts, hides, horns, antlers, feathers, and claws into `w_inventory` when skinning animals in the wild (`EVENT_LOOT_COMPLETE`).
- **Hunting Goods Trading** — Clean `w_lib` context menu displaying all sellable hunting items in your bag, per-item quantity picker (`lib.inputDialog`), one-click **Sell All** with confirmation (`lib.alertDialog`), and a **Daily High Demand Bonus (+25%)** rotating every UTC day.
- **Hunting Supplies Shop** — Buy a hunting knife, lasso, bow, and arrows right at any butcher stall.
- **Server-Authoritative & Bilingual** — Proximity checks, entity anti-duplication, atomic inventory/money rollback, full English (`en`) and Arabic (`ar`) localization.

## Dependencies

- [`w_lib`](https://github.com/Wraith-Core/w_lib)
- [`w_core`](https://github.com/Wraith-Core/w_core)
- [`w_inventory`](https://github.com/Wraith-Core/w_inventory)

## Installation

1. Place `w_hunting` inside `resources/[wraith]/w_hunting`.
2. Add to `server.cfg` after `w_inventory`:
   ```cfg
   ensure w_hunting
   ```
3. Configure butcher locations, prices, daily bonuses, or supplies in `config.lua`.

## License

Licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
