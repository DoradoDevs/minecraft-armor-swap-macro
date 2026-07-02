# Minecraft Armor Swap Macro

A small [AutoHotkey v2](https://www.autohotkey.com/) macro that swaps your equipped
Minecraft armor with spare armor kept in your inventory, with a single hotkey.

It works by clicking on screen coordinates that **you** calibrate on first launch,
so it works with any resolution, GUI scale, or inventory layout — nothing is
hardcoded. There is no memory reading, no injection, and no network access: it is
just automated mouse clicks driven by AutoHotkey.

## How it works

1. A one-time **calibration wizard** asks you to click 8 slots in your inventory
   screen: the 4 equipped armor slots (helmet, chestplate, leggings, boots) and
   the 4 inventory slots where you keep the spare set.
2. Those coordinates are saved to `settings.ini` next to the script.
3. When you press the hotkey, the macro opens the inventory (`E`), click-swaps
   each of the four pieces (spare → equipped → back), then closes the inventory.

## Requirements

- Windows
- [AutoHotkey v2](https://www.autohotkey.com/) (v2.0 or newer) installed
- Minecraft (or any game with a click-driven inventory) running in a **fixed**
  window/resolution — if you resize the window or change GUI scale, the saved
  coordinates no longer line up and you need to recalibrate.

## Setup & usage

1. Install AutoHotkey v2.
2. Double-click `ArmorSwap.ahk` to run it.
3. On first launch the calibration wizard opens. Open your Minecraft inventory,
   click **Start Calibration**, then click each of the 8 slots as prompted.
4. Put your spare armor into the 4 inventory slots you calibrated.
5. In-game, press your hotkey (default **F6**) to swap.

The main window lets you:

- Change the **swap hotkey** (F1–F12).
- Change the **click delay** (ms between clicks — raise it if the game drops
  fast clicks).
- **Recalibrate** if your layout changed.
- **Test Swap** — runs the swap after a 3-second countdown so you can focus the game.

### Configuration file

Settings live in `settings.ini`, created next to the script on first run. It holds
your chosen hotkey, click delay, and the calibrated screen coordinates. This file
is machine-specific (the coordinates are tied to *your* screen), so it is
**gitignored** and should not be committed. A commented
[`settings.ini.example`](settings.ini.example) is included to show the format.

To start calibration over, delete `settings.ini` (or use the **Recalibrate**
button) and relaunch.

## Notes on fair play

This is a game-input automation macro. Many multiplayer Minecraft servers,
including most competitive PvP servers, **prohibit macros and automated inputs**
in their rules. Using it on such a server can get you banned. Use it only in
singleplayer, on servers where it is explicitly allowed, or for local testing.
You are responsible for complying with the rules of any server you play on.

## License

[MIT](LICENSE)
