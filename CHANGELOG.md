# Changelog

## 1.20.0
- Auto mode takes off the Level 30/50/75/99 <job> milestone RoEs of the other jobs when you change job (also ones you added yourself; 80%+ progress is kept). `/roehelper leveljobclean on|off`. Not tested in game.

## 1.19.0
- Leveling milestone RoEs (Level 30/50/75/99 <job>, Achieve Level 99) are only turned on by auto mode when you are exactly one level below the milestone on that job (lv98 for the Level 99 RoE; Achieve Level 99 at lv98). Adding them by hand still works at any level. Not tested in game.

## 1.18.0
- Subjugation / named-monster RoEs (the ones where you kill a named monster) are only on while that monster is your <bt>. Auto mode turns one on when you engage that monster, and takes it off 10 s after the monster is not your target any more (switch target, it died, you disengaged), with a chat line naming it.

## 1.17.0
- New: every RoE that is added or taken off now gets its own chat line ("Added: ..." / "Taken off: ...") so you can see which ones, and the RoE names are orange (also in the /roehelper add / remove lines). `/roehelper namelist on|off` switches the lines off. The orange is chat colour number 68, a guess: `/roehelper namecolor test` prints the palette and `/roehelper namecolor <n>` sets another. Not tested in game.

## 1.16.0
- New: **stone clean**. With auto mode on, when the day changes (and when the addon starts) the geode and -ite stone RoEs of every element that is not today's are taken off, also the ones you added yourself, so the list does not fill with stones of a day that is over. A stone that is 80% or more done stays. Not today's crystals. `/roehelper stoneclean [on|off]` or the Stone clean button. Not tested in game.

## 1.15.0
- The spoils offer also reads the treasure pool: when an item such as Bat Wing or Zinc Ore lands in the pool and its Spoils RoE is not on, the same window offers to turn it on (Add / Not now / Never for this one). With auto mode and Drops on the RoE is still turned on by itself, without asking. Works from the pool packet and, as a fallback, the "You find ..." chat line. Not tested in game.

## 1.14.0
- New: **spoils offer**. When you engage a monster, its name is read; if a word in it matches a Spoils RoE item (Giant Bat -> Spoils (Bat Wing), Killer Bee -> Honey, Wild Sheep -> Sheepskin ...), a small window offers to turn that RoE on: Add, Add all, Not now, Never for this monster. Works with or without auto mode. Crystals, geodes and the Unity ones are not offered. `/roehelper spoiloffer [on|off]` or the Spoils offer button in the window. Not tested in game.

## 1.13.0
- New: the addon now starts as a small draggable button with its own symbol (a medal). Click it to open the full window; closing the window brings the button back. It stays where you drag it, also after a reboot. `/roehelper button on|off|reset` (off = the plain window as before, reset = default place). Not tested in game.

## 1.12.3
- Drops: besides the treasure-pool packet, the chat lines for a drop ("You find a bat wing on ...", "You obtain a bat wing.", "<name> obtains ...") now also turn on the matching Spoils RoE, so it works even if the packet is not read as expected. Each item is handled once per 20 seconds. Not tested in game.

## 1.12.2
- Making room when the list is full: no longer needs the "more than 29 active" count to agree (being full is enough), and monster-drop Spoils (rabbit hide, ...) can now be taken off too. Order: off-day crystals/stones, RoEs of other zones, then Spoils; today's stones/crystals and RoEs with a requirement above 10 are never touched. A Region RoE of the region you are in is no longer treated as another zone's. Not tested in game.

## 1.12.1
- Mute: `/roehelper mute [on|off]` or the Mute button in the window turns off every chat message the addon prints on its own and the "do that again" box. Replies to commands you type (help, info, status, ...) still show. Saved. Not tested in game.

## 1.12.0
- Uses the April 2026 RoE list (by DTRXM): the "never take off a RoE that needs more than 10" rule now reads every RoE's objective count from it (184 RoEs, including ones the server data did not have); 22 RoEs that were missing (Vana'bout, Scenarios, Daily objectives, a fishing rod RoE) are added with categories. New /roehelper info <id or name> shows category, requirement and rewards; the repeatables list shows them on hover. New file roe_info.lua. Not tested in game.

## 1.11.7
- Auto mode only takes RoEs off when more than 29 are active, and only: Conflict / Region RoEs of a zone you are not in, and crystal / geode / -ite stone RoEs of an element that is not today's. It never takes off a RoE with a requirement higher than 10 (new file roe_goals.lua). The fight no longer takes its RoEs off afterwards, and make-room removes only as many as it needs. Not tested in game.

## 1.11.6
- Fight: a "Level N <job>" RoE is only taken when you are one level below it (a Level 75 RoE is not taken at level 71). Not tested in game.

## 1.11.5
- "Do that again" no longer fires for an NPC whose RoEs are in a category you turned off. Not tested in game.

## 1.11.4
- Categories window: when every subcategory is on, the group's box shows a filled circle instead of a tick (no glow). Some on: a dimmer tick. None: empty.

## 1.11.3
- Categories window: the glow is now around the check mark itself, not the box.

## 1.11.2
- Categories window: a group's box is ticked when at least one subcategory is on (dimmer tick when only some are on) and has a faint glow when all of them are on. Clicking a ticked box turns the whole group off; clicking an empty one turns it all on.

## 1.11.1
- Categories window: a group stays open while you tick its subcategories (its label changes with the on/off count, which made ImGui treat it as a new node and close it; the id is now fixed with ###).

## 1.11.0
- Categories window: **Grey out inactive** toggle (on by default). Categories the server does not implement are greyed and marked "(not active on server)"; partly implemented ones show "(x/y active)". "Active on the server" means the RoE has a record in LandSandBoat; another server may implement a different set. Display only: it does not change what auto mode turns on. Not tested in game.

## 1.10.1
- More categories (now 75): Vana'versary 15th I-V and 17th, Special Events (Vana'bout Daily / Round), Content: Ambuscade, Omen, Vagary, Sortie, Odyssey, Lair / Colonization Reives, Crafting: Escutcheons, Achievements: Fame, Fishing (General / Tenacity), Harvesting (Adoulin, Ra'Kaznar, Abyssea) and more. The extra sections come from the BG-Wiki RoE page, matched by RoE name. The names list the game does not have in RoE Helper's name table (e.g. newer Sortie / Odyssey objectives) cannot be sorted. Not tested in game.

## 1.10.0
- "Do that again" no longer triggers until First Step Forward is completed.
- **Category filter**: new window (Categories... button, `/roehelper cats`) with every RoE book category (Tutorial/Basics, Content/Dynamis, Combat (Region)/Original Areas, Unity/Leader ...) and a checkbox for each, plus the top-level group. Auto mode (zone and stone RoEs, drops, fight, do that again) only turns on the categories that are ticked; RoEs you add yourself are never blocked. `/roehelper cat <Top/Sub> on|off` does the same from the chat. New data file roe_cats.lua (sections from the LandSandBoat RoE records; RoEs the server does not implement take the section of the nearest lower id, so a few labels are a best guess).
- Messages that name a RoE now show its category, e.g. `Speak to Carpenters' Guild Master (Tutorial/Synthesis)`: the do-that-again box and chat, fight, "RoE taken", skipped lines, beginner mode. Not tested in game.

## 1.9.1
- "Do that again" is now simply part of auto mode: no button, no setting, no `/roehelper autoagain` command.

## 1.9.0
- Auto mode: **Do that again** box. When you talk to an NPC whose RoE is not on - guild masters (Speak to ... Guild Master), A.M.A.N. Liaison, Isakoth, Unity Concord, Greyson, Gorpa-Masorpa and Home Points - the RoE is turned on and a small box tells you to talk to the NPC again, because the game only counts the RoE when it is on at the time you talk. The box closes when you talk to him again, when the RoE completes, or after two minutes. It is part of auto mode (no separate switch). Reads outgoing action packet 0x01A (talk) and the NPC's name; NPC list in roe_npcs.lua from the LandSandBoat scripts. Not tested in game.
- Not covered: actions that are not talking to an NPC (casting a Trust, weapon skills, crafting, treasure caskets).

## 1.8.0
- Auto mode: **Fight**. When you are engaged with a monster, the RoEs that match it are turned on so the kill counts: Subjugation and other named-monster RoEs (matched by the monster's server id, or by name), the generic Vanquish One / Multiple Enemies RoEs, the next unreached "Level N <job>" RoE for the job you are on, and the RoE of the nation / Zilart / CoP mission you are on now. Repeatable ones are forced on. About 90 s after the fight ends, the RoEs the fight turned on are taken off again. Switch: Fight button in the auto section, `/roehelper autofight [on|off]`.
- New data file roe_fights.lua, generated from the LandSandBoat RoE records (Unity RoEs are left out: they need a Unity).
- The current mission is read from the server's mission packet (0x056); offsets come from the LandSandBoat source. Not tested in game.
- Not covered: "Vanquish <ecosystem>" RoEs (Aquans, Beasts...) because the client does not tell a monster's ecosystem; Physical / Magic Damage Kills are always on by the game.

## 1.7.0
- The level sync auto feature (automatically turning on the Level Sync RoEs) is gone. Instead, becoming level synced opens a window listing every Level Sync RoE with an on / off box. It closes when the sync ends. `/roehelper sync` opens it by hand; switch: "Level sync window" button or `/roehelper autosyncwin [on|off]`. The Level Sync status id is 269 (from memory); `/roehelper syncid <id>` changes it.
- Beginner mode (button in the window, `/roehelper beginner [on|off]`): a guide window that goes through the Basics > Tutorial RoEs in the game's order (First Step Forward, All for One, Fields of Valor, Heal Without Using Magic, Grounds of Valor, Vanquish One Enemy, Ambuscade, Alter Egos, A.M.A.N. Trove, Assist Channel). It accepts each RoE it can, prints what to do in the chat and shows it in the window, and moves on when the game marks the RoE complete. Skip / accept again / say it again buttons. Closing the window turns it off. Not tested in game.

## 1.6.0
Auto mode additions (all follow the Auto switch; not tested in game):
- Drops: when a monster drops an item (it appears in the treasure pool, packet 0x0D2, as XIUI's notifications read it) that has a "Spoils (<item>)" RoE, that RoE is turned on, e.g. a Rabbit Hide drop turns on Spoils (Rabbit Hide). The drop that triggered it is not counted by the game. Switch: Drops button, `/roehelper autodrops [on|off]`. Unity (UC) spoils are skipped.
- Leaving a zone: the Conflict / Region RoEs of the zone you left are taken off (also ones you added yourself), and so are the Spoils RoEs turned on by drops.
- Full list: if a RoE cannot be added because all slots are used, the geode and -ite stone RoEs that do not match the day are taken off and the add is tried again.
- Level sync: while the Level Sync status is on, "Level Sync to Vanquish Enemies I and II" are turned on, and taken off again when the sync ends (only the ones auto mode turned on). Switch: Level sync button, `/roehelper autosync [on|off]`. The status id is 269; `/roehelper syncid <id>` changes it for the session.

## 1.5.1
- Clear All Spoils now removes every "Spoils (...)" RoE (crystals, geodes, -ite stones, monster drops, chips and the Unity ones), not just geodes and -ites.
- New Clear All Zone Conflicts button (Conflict RoEs only; Clear All Zone RoEs still removes Conflict and Region). `/roehelper clearconflicts`. Also in the mini window. Not tested in game.

## 1.5.0
- Auto mode (button in the window, `/roehelper auto [on|off]`): reads your zone and the day; a few seconds after either changes (and once the new zone's RoE list has arrived) it adds the zone's Conflict RoEs and today's geode and -ite stone, and takes off the ones it added earlier that no longer fit. RoEs you added yourself are left alone. It goes by the day only (not weather) and does not add the Region RoE.
- Mini mode (the - / + button in the header, `/roehelper mini`): a compact window with the zone, day, Auto, Add Zone RoEs and the clear buttons. Remembered.
- New buttons: Clear All Zone RoEs (Conflict and Region), Clear All Crystals, Clear All Spoils (geodes and -ite stones). Commands: `/roehelper clearzone`, `clearcrystals`, `clearspoils`.
- Not tested in game.

## 1.4.0
- New looks from Rune Fencer: Modern, Aurora, Game (the game's windows), YunaUI and VenGo. Pick one with the Look button at the bottom left of a window (remembered in config\addons\roehelper\skin.cfg). Needs the new files skins.lua, windowskin.lua, yunastyle.lua and the assets / fonts folders. The addon is now distributed under GPL-3.0 (see README). Not tested in game.

## 1.3.3
- "Conflict:" RoEs are always accepted: they are repeatable, so they are no longer skipped as "completed" (zone button, `/roehelper add`, window list). Not tested in game.

## 1.3.2
- The scale bar is pinned to the bottom right of the window and no longer scrolls away with the content.

## 1.3.1
- The scale control only accepts numbers (typed values are clamped to 25-150).

## 1.3.0
- New Aurora look (aurora.lua) and a 25-150% font scale slider at the bottom right of the window (live, remembered in config\addons\roehelper\ui.cfg). Not tested in game.

## 1.2
- Renamed to `roehelper`; the command is now `/roehelper` (the original `/roe` addon can run alongside).

## 1.1
- Window UI, shared theme, `/roe` opens the window.
- Logs the id of RoEs you take yourself.
