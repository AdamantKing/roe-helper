
# RoE Helper

<img width="915" height="885" alt="Screenshot 2026-10-25 030207" src="https://github.com/user-attachments/assets/156d2cd1-4fa2-4620-9e40-cc9fcd7c825e" />


A window-based Records of Eminence helper for Ashita v4, built on [commandobill/roe](https://github.com/commandobill/roe) (original by Cair, ported to Ashita by Commandobill).

Everything from the original is kept (profiles, blacklist, settings), plus:

- `/roehelper` opens the helper window (zone RoEs, element stones, dailies, repeatables).
- Per-zone combat RoEs and day/weather stones.
- Repeatables list (`/roehelper repeat add|rem|list`).
- When you take an RoE yourself, its id is logged to chat so you can add it to the repeatables.
- Shared theme with a pinned close button.

## The button
The addon starts as a small button (a medal symbol). Click it to open the window; closing the window brings the button back. Drag it anywhere: it stays there, also after a reboot. `/roehelper button on|off|reset` (off = the plain window as before, reset = default place).

## Install

1. Make sure no older copy of the addon is loaded (`/addon unload roehelper`).
2. Clone (or download and unzip) this repository into your Ashita addons folder, **in a folder named `roehelper`**:
   ```
   cd <Ashita>\addons
   git clone https://github.com/Adamantking/roe-helper.git roehelper
   ```
3. In game: `/addon load roehelper`  (add it to your default script to load it on startup).

> Everything here is tested to the best of my ability - please report what breaks.
>Claude was used in the creation of this addon.

The addon is called `roehelper` and its command is `/roehelper`, so it can be loaded next to the original `roe` addon. Saved profiles and settings of the original live in `<Ashita>\config\addons\roe\` - copy that folder to `...\config\addons\roehelper\` if you want to keep them.

## Commands

`/roehelper help` lists every command: `/roehelper`, `/roehelper zone`, `/roehelper repeat ...`, `/roehelper add|rem <id or name>`, `/roehelper save|set|unset|list`, `/roehelper settings`, `/roehelper blacklist`, `/roehelper status`.

## Notes

Like the original, this sends accept (0x10C) and cancel (0x10D) RoE packets directly, one every 0.5-0.6 seconds. Check your server's rules on automation.

## Credits

Original addon by Cair, Ashita port by Commandobill (MIT). This fork keeps their copyright notices - see `LICENSE`.

## AI assistance

The window UI and additions to the original addon were written with the help of Claude (Anthropic); the original code by Cair and Commandobill is theirs. It has not been fully tested in game, so expect bugs and please report them.

## Looks

The window can be switched between five looks with the **Look** button at the bottom left: Modern (the classic gold), Aurora, Game (the game's own menu windows), YunaUI and VenGo (with 7 accent colours and 6 backgrounds). The choice is remembered per addon.

Based on YunaUI by Yunas - https://github.com/YunasXI/yunaui

The VenGo colour themes are based on VenGo by ChadBrowick - https://github.com/ChadBrowick/VenGo (GPL-3.0). The window textures of the Game look are from XIUI - https://github.com/tirem/XIUI (GPL-3.0). The artwork they show belongs to Square Enix. The font is TeX Gyre Adventor (GUST Font License, see fonts\GUST-texgyreadventor.txt).

### License
The original code stays under its MIT license (LICENSE). The additions that use GPL-3.0 material (skins.lua, windowskin.lua, yunastyle.lua, assets, fonts), and therefore the addon as distributed with them, are under the GNU GPL v3 (LICENSE-GPL-3.0.txt, NOTICE-YunaUI.txt, NOTICE-VenGo.txt).


## Categories (1.10.0)
- **Categories...** button / `/roehelper cats`: tick which RoE categories auto mode may turn on (e.g. untick Content/Dynamis). `/roehelper cat <Top/Sub> on|off` for the chat. RoEs you add yourself are never blocked.
- Messages show the category after the RoE name, e.g. `Vanquish One Enemy (Tutorial/Basics)`.
- "Do that again" waits until First Step Forward is complete.

## Do that again (1.9.0)
Talk to a guild master, A.M.A.N. Liaison, Isakoth, Unity Concord, Greyson, Gorpa-Masorpa or a Home Point while its RoE is off: auto mode turns the RoE on and a box says "talk to him again". It is part of auto mode, with no separate switch.

## Fight (1.8.0)
- **Fight**: while you are engaged with a monster, auto mode turns on the RoEs that match it - Subjugation / named-monster RoEs (by server id or name), Vanquish One / Multiple Enemies, the next "Level N <job>" RoE of your job and the RoE of your current mission. They come off 90 s after the fight. Toggle in the window or `/roehelper autofight [on|off]`.
- Not done: ecosystem RoEs ("Vanquish Beasts"...), because the client cannot tell a monster's ecosystem. Unity RoEs are skipped.

## Auto mode extras (1.6.0)
- **Drops**: an item that lands in the treasure pool and has a `Spoils (item)` RoE turns that RoE on. Toggle in the window or `/roehelper autodrops [on|off]`.
- **Leaving a zone** takes off that zone's Conflict / Region RoEs and the drop-triggered Spoils RoEs.
- **Full RoE list**: off-day geode and -ite stone RoEs are taken off to make room, then the add is retried.

## Level sync window and beginner mode (1.7.0)
- **Level sync window**: becoming level synced opens a window with every Level Sync RoE and an on / off box for each. `/roehelper sync`, `/roehelper autosyncwin [on|off]`, `/roehelper syncid <id>`.
- **Beginner mode**: a guide for the Basics > Tutorial RoEs. `/roehelper beginner [on|off]`.
