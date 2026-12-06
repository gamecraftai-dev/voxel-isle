# Team design decisions (delegated by the owner, 2026-12-06)
These are team decisions made under the owner's voice note ("make it professional, don't ask me"). They are NOT GDD change requests. The GDD still governs scope.

## D-01 Block placement: crosshair target + PLACE button (not tap-on-block)
Research (no assets copied):
- Minecraft touch controls offer a split-touch scheme with a crosshair; the classic scheme taps the block. https://minecraft.fandom.com/wiki/Controls , https://www.minecraftforum.net/forums/minecraft-pocket-edition/mcpe-discussion/1967837-control-schemes-most-preferable
- ARK Mobile moves nuance into buttons and menus, with tap used for gathering. https://ark.wiki.gg/wiki/Mobile:Controls_and_UI , https://www.pcgamer.com/ark-survival-evolved-mobile/
Decision: aim with the screen-centre crosshair, hold ATTACK to break, tap the place button to place. Tap-on-block conflicts with camera drag and finger occlusion on a phone. Deviation from GDD 12.1 wording "tap to place": placing is still one tap. The place button is the existing INTERACT button.
Follow-up for M5: relabel the button with a block icon when a block is held, and fix I-7 (crosshair on the character in third person).
