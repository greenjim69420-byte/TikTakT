# Changelog

What changed in the game, one section per day, newest first. Things marked **(check)** are new and not fully tested yet.
Report problems with a screenshot (`client\data\ScreenCapture`) and, for server problems, the newest `log_*.htm` from each server's `log` folder.

## 2026-12-03

**For testers:** run `update.bat` (or `run_db_updates.ps1`) after pulling; it adds the new Item Mall products (`db_updates6-12-03_item_mall.sql`). If buying anything in the Item Mall gives NetError 412, check that `JP_TW_EU_CN_US\Trunk\KncWX2Server\ClientScript\Major\Item.lua` has the size listed for Item.lua.zip in `game_files.txt` (4th column; 335,699,941 bytes after this update); if it is missing or a different size, run `download_game_files.ps1` again. The newest `GameServer\log\log_*.htm` must not say "Item.lua 스크립트 파싱 실패".

**Rena**
- Flexible Movement: fixed Rena staying stuck on the ground after a knockdown when she pressed a direction on a class other than Combat Ranger / Wind Sneaker (the quick get-up moves only existed for those two classes). **(check)**
- Prophetess dash jump Z Z (and other newer attacks that fire several arrows at once): the attack sound no longer plays three times on top of itself. **(check)**

**Dungeons**
- Invisible enemies fixed: newer monsters that fade in when they appear (for example the Orbis.Temper summons in En Tunnel, about 150 monster types) stayed invisible but could still attack. **(check)**

**Item Mall**
- Sage's Magic Stone is in the Item Mall's consumables tab (where the Skill Slot Change Medal is): 10 for 500, 30 for 1,000, 50 for 1,500, 100 for 2,000 K-Ching. **(check)**

**Ice Burners** (installed with mall_rework\install_paletwilight.ps1)
- New **Ice Burner (Pale/Twilight Shadows)**: one set of cubes for everyone - male characters get the Pale Shadows piece, female characters the Twilight Shadows piece. It is in the Item Mall (10 / 100) and in the Ice Crystalline exchange. **(check)**
- Every Ice Burner text now says: "Bonus: 3% chance of one more random Ice Burner." (that bonus is real; the new Ice Burner is in its range too).
- 11 more pieces whose model or icon exists in no game copy were taken out of the cubes (some had been put back by a later fill). Add gets the cube's pool item for those.
- Final check of all 74 Ice Burners: every piece cube gives only its own set and part, every Ice Burner has the same 70% pool, set pieces 30%, amulet / ring rates as set on 2026-12-02.
- IB collection: 74 sets (about 676 pieces per character). Your collected pieces are carried over to the new numbering. **(check)**

## 2026-12-02

**Character select**
- New character select screen: a 3D Ruben Hill scene with your characters in it, sitting on their spots (Rena on the tree stump). Hover a character for a yellow outline; click to select, double-click to start.
- The selected character stands up (or plays a pose on a standing spot) and the previously selected one sits back down. The stump fades out smoothly while Rena stands.
- Favourites instead of pages: the deploy button (top right) opens **Character Deploy Settings** - left-click characters to put up to 5 of them in the scene, left-click a top card to take one out, then Apply. A character that is not deployed is shown alone in the centre when selected.
- New card list on the right with up-to-date portraits for every class in our own crest shape (transcended art from Lv70), level, name and last location.
- F9 on the select screen switches the scene (Ruben Hill and three blue scenes).
- Exit Game now quits the game (it used to just reload the select screen).
- Characters on the select screen are turned a bit more toward the camera instead of facing left. **(check)**

**Start-up**
- No more channel screen: Start Game goes straight into the game.
- Start Game no longer waits about a minute after the servers start - the game server loads its channel list right away. If you press Start while the servers are still loading, it waits and gets in on its own. **(check)**
- Servers started by the tools stay hidden (no server windows in the taskbar).

**Other**
- Bank: the shared bank works for all your characters, and it uses the newer bank window.
- Lithia and the other new characters can be hit by monsters, and their attacks connect properly.
- [Enhanced] skills replace their normal version in the skill slots instead of sitting next to it. **(check)**
- Skill window: hovering a skill after scrolling the list no longer shows another skill's tooltip (icons scrolled out of view were still catching the mouse). **(check)**
- Rena - Flexible Movement: the quick get-up after a knockdown works on every Rena class that has the skill, including one kept through Rebirth (it only worked as Combat Ranger / Wind Sneaker). **(check)**

**Costumes and Ice Burners**
- 1,952 more costumes and accessories are in the game: items that were left out because one of their files does not exist in any game copy. That file is a second glow / shine layer; the costume shows without it. **(check)**
- Ice Burner piece cubes now include these pieces, so most sets have the part for every character (for example Brilliant Knight's Top was Lithia-only, now all 15 characters). New Top cubes for Horde of Darkness, Eligos, Ocean Pearl and Flos Magica. **(check)**
- Ice Burner text no longer says it can give "another Ice Burner" (it can't).
- Ice Burner drop rates: set pieces 30% (was 20%); Magic Amulet Lv.13 1%, Lv.14 0.1%, Lv.15 0.01%; the two rings 0.2% each; stones and materials fill the rest.
- The "Shadow" Ice Burner is now **Ice Burner (Dark Shadows)**: its cubes give the real Dark Shadows set to all 15 characters (it used to hand out random items with "Shadow" in the name), plus new accessory cubes. Add now gets his Velder Imperial Guard pieces from that Ice Burner. **(check)**
- Ice Burner piece cubes now also give the original nine characters' pieces of the older sets (Salvatore, Thanatos, Evil Tracer, Nasod Battle Suit, Miracle Alchemist, Dragon Knight accessories...): about 1,000 pieces were missing because those items still carry Japanese / Korean names. New Face Bottom cubes for Royal Maid/Servant, Royal Blood and Holy Unicorn. **(check)**
- 76 missing item icons added; 9 pieces whose model exists in no game copy were taken out of the cubes, and the Diamond Yaksha mask cube (both masks have no model) is gone from its Ice Burner.
- 1,099 of the new costumes that are not Ice Burner pieces are in the Item Mall.

## 2026-12-01

- New characters (Laby, Lithia, Noah, Rose, Ain) can be created in game and get their starting items.
- Nightmare dungeon tiers (I-X) with higher EXP / ED multipliers, and Nightmare Stones (11 stats).
- Item Mall costume collection (Esc -> Collection).
- Elements rework (3 element slots).
- Glowing aura on high-enhancement weapons; Item Mall accessories show their particle effects again.
- Item Mall cleaned up (consumable tabs emptied, loose costume pieces removed from the tabs).
- The game runs from any folder (it no longer needs the original install path).

## In the first upload (before 2026-12-01)

A solo version of the game: multiplayer, titles, achievements, attendance and similar online systems are off, and their rewards moved elsewhere. Highlights:
- Level cap 99, the newer stat system, El Resonance, transcendence, 3rd jobs and the 4th lines, Master Class with its cut-ins, Master Artifacts.
- New characters Laby, Lithia, Noah, Rose and Ain.
- Newer regions and dungeons with their story quests, the Unending Dungeon, Secret dungeons, the Prof. Pho growth guide.
- Newer gear, costumes, pets and pet growth, Weapon Advancement, Force Mods, El Search Party, Recycle, a 10-slot skill bar, quick slots 1-9 and stacks up to 99999.
