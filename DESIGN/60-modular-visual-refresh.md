# 60 · Modular visual refresh

Build 8 local art pass. Keep the storybook lighting and use the existing scene, cutout and interface kits. Budget for this pass is 0 Buzz.

| Surface | Treatment |
|---|---|
| Towns and wilderness | Use subtle ink shading at the top and foot of the playable picture so navigation and place names hold up against bright skies and snow. Add reusable foreground ambience to the river, spring and mountain scenes with their own colour and movement. |
| Arenas | Blend the painted gravel tile into the trails and soften the edge into the existing grass. Preserve the terrain and prop layout. |
| Fighting figures | Give the four creation outfits distinct combinations of the existing plain and embroidered robe pieces. Use the matching geometry for every borrowed sprite and smooth the painted parts at combat scale. Ground actors with the soft scene-kit shadow and replace the stepped backdrop behind fighters with the shared glow part. |
| Menus | Carry lacquer and brass into the town navigation. Give the Cultivate action a warm highlight and keep dark ink on parchment. Preserve spacing and the existing text settings. |
| Combat HUD | Layer painted lacquer and brass onto the major HUD frames. Reuse the portrait ring and keep health, Qi, cooldowns and statuses legible. |

Verify through character creation, the world hub, a duel and a hunt. Run the full test suite and check the existing layout renderer. Outfit composition derives from the saved robe ID and requires no migration.

The town and wilderness navigation rows give long labels room at large text sizes. The creation layout scan checks the bounds of each clipped scene viewport so oversized scenery layers can extend past their visible frame.

## Verification

- Godot 4.8 on Windows rendered a hunt and a duel in Compatibility, and rendered a duel in Forward+. The outfit check verified four distinct torso and sleeve combinations for both genders at ages 16 and 30.
- Character creation passed at all three text sizes at 1920 × 1080. The hub scan found zero layout issues across 31 ultrawide screens at large text. The town and wilderness bars also passed at all three text sizes at 1920 × 1080 and 2520 × 1080.
- The headless age, rig parts, character looks, scene kit and combat HUD checks passed.
- The headless bullet timing check exceeded its 8 ms budget in both the starting revision and this refresh on this machine.
