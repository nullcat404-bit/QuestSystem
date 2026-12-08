# Quest System

Quests for Roblox: defeat enemies, collect items and claim rewards.

<!-- TODO: add a GIF or video here -->

## Features

- Quests defined in config with an action type (`KillEnemy`, `CollectItem`) and coin rewards.
- Progress tracked on the server; rewards claimed through a validated request.
- Enemies and combat (`Enemy` class, `CombatService`).
- Item drops and inventory, reused from the Inventory System.
- Quest cards, HUD and notifications on the client.
- Saved with ProfileStore.

## Structure

```
src/
  server/Classes/    Quest, Enemy, Inventory, Item
  server/Services/   QuestService, CombatService, InventoryService, DropService
  client/            QuestController, QuestUIController, QuestCard
  shared/Config/     QuestConfig, InventoryConfig, visuals
```

## Tech

- Typed Luau
- [Knit](https://github.com/Sleitnick/Knit) services and controllers
- [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) for player data
- [Rojo](https://rojo.space) and [Wally](https://wally.run) for the project and packages

## Running it

You need [Rokit](https://github.com/rojo-rbx/rokit) to install the toolchain (Rojo and Wally).

```bash
rokit install
wally install
rojo build -o QuestSystem.rbxl
rojo serve
```

Open `QuestSystem.rbxl` in Roblox Studio and connect the Rojo plugin.
