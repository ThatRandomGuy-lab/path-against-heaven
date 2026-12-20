# M1b.1 report: systems revisions + UI/HUD polish

**Status:** both builds done, all 12 test suites pass, ready for your playtest.
**Design:** `DESIGN/12-m1b1-polish.md` (approved).
**Builds:**
- `builds/path-against-heaven-m1b1-windows.zip`
- `builds/path-against-heaven-m1b1-linux.tar.gz`

These include everything from M1b.1a. Saves carry over.

**Art spend:** 391 Buzz in this pass (cap 1,000). The project total is 1,757 charged, plus 4 still waiting for a refund, out of 20,000.

![screens](../art/m1b1b_screens.jpg)

## Your 9 points

| # | You asked | Done |
|---|---|---|
| 1 | Pity +20% | Done in build 1 (M1b.1a). |
| 2 | Foundation quality | Five grades with forecast, effects, mending, and shatter and rebuild. Build 1, see `DESIGN/M1b1a-report.md`. |
| 3 | No Auto-battle button | A clickable button that stays in sync with T. It is now styled with the new HUD. |
| 4 | Weaker heart demon | The Dao heart scales it; Heart-Calming Incense and the Pure Heart Pill help. Build 1. |
| 5 | Flying travel | Flying treasures (×0.5 and ×0.33 travel days). Build 1. |
| 6 | Chronicle not in the tavern | The Chronicle lives in the character screen (milestones only), and the tavern gives rumours. Build 1. |
| 7 | Character tab | Character screen (C) with 7 tabs, now with your portrait and item icons. |
| 8 | Polish the UI and HUD | **This build**, details below. |
| 9 | Don't skip on Buzz | 391 Buzz spent, including rerolls wherever the first try wasn't good enough. |

## UI/HUD polish (your choice: a mix of styles)

**Big screens: painted ink and parchment.**
- **Theme:** one theme for the whole game.
  - Rice-paper panels in a dark lacquered-wood frame, with a gold line and gold cloud corners.
  - Lacquered-wood buttons with gold edges (normal, hover, pressed, disabled).
  - **EB Garamond** (OFL font) for body text and the brush font for headings.
  - Styled dropdowns, sliders, scrollbars, bars and tooltips.
- **Title screen:** painted key art (a lone cultivator on a cliff before a sky split by golden light) and the title 逆天之路 in brush. The combat sandbox folds away under a button.
- **Character creation:** a painted ink landscape behind the panels.
- **Place hub, new layout:**
  - **Left:** your portrait card with your realm (and foundation) on a red seal.
  - **Centre:** the place's painting with its brush title, the description, and a collapsible life log.
  - **Right:** actions grouped as Cultivate · Here · Travel & you · System, each with a seal glyph (修 破 歇 猎 市 宗 酒 图 我 录 …).
- **Stores and character screen:** item icons on every buy, sell, use and equip button.
- **Events:** the illustration sits in a gold-edged frame, with larger serif prose.
- **Map:** a legend for place kinds, danger rings and your caves. The Character button sits under the side panel.
- **Pause menu:** the 18+ and event-density settings are now there too, so settings are reachable everywhere.

**Combat HUD: clean and modern.** Dark translucent panels with thin gold lines:
- Your round portrait, a realm badge, HP and shield, a qi bar, stamina pips and status glyphs.
- A target frame with name, realm, HP and statuses.
- **A minimap** of the whole ground: solid rocks and trees, foes (red; kings ringed), loot (gold), allies, you, and your view box.
- **Painted skill icons** with a radial cooldown sweep, key chips and AUTO tags; the Divine slot fills as it charges.
- Quick items with painted icons and counts.
- **A battle log panel** (kills, drops, statuses).
- The Auto-battle button and the 逃 Run circle.
- **An HP bar and a realm badge over every foe** (kings get a longer bar).

## Art made this pass

![icons](../art/m1b1b_icons.jpg)

| Batch | Buzz | What |
|---|---|---|
| Icon pilot | 54 | 3 skills × 4 recipes. **Anima** won: clean glowing symbols that read at HUD size. |
| UI kit | 40 | Paper, wood, jade and ink textures; ornaments; frames; title and creation art; portraits. Brush strokes, frames, scrolls and seals came with calligraphy inside, so those were built in code from the textures. |
| Icons | 244 | 12 skills and 7 basic-art forms (Anima), 27 items and gear (DreamShaper). |
| Rerolls | 53 | Portrait in the right grey tunic; 4 bolder skill icons; anklets and the Cloud-Piercing Sword. |

**Notes:**
- The anklets kept coming out as feet, so they became the **Swallow-Feather and Gale-Feather Charms** (same stats), using recoloured feather icons.
- The Cloud-Piercing Sword icon is a gold recolour of the Wind-Riding Sword.

## Tests
- 12 suites pass.
- Screens rendered and checked: title, creation, hub, store, character, event, map, combat.

## Known limits
- The portrait is the current prototype hero. It changes when the final protagonist designs arrive (M2).
- The Cloud Boat has no icon yet (it isn't obtainable).
- Generated art has small flaws: the iron sword icon has a tiny speck, and the Qi Restoring Pill shows only the pills, without the dish.

## Next
1. **Your playtest of M1b.1.**
2. **M1b.2** (designed earlier):
   - ruins as event chains with guardian fights;
   - sect mission boards and the Wanbao bounty board;
   - the Xuesha raids world event;
   - about 10 more illustrated events.
