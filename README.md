# GroupHighlight

Put an arrow above your party and raid members so you can find them in a crowd. One arrow per player in their class colour or a colour you pick.

<!-- release:start -->
[![CurseForge](https://img.shields.io/curseforge/v/1798373?label=CurseForge)](https://www.curseforge.com/wow/addons/group-highlight) [![Downloads](https://img.shields.io/curseforge/dt/1798373?label=downloads)](https://www.curseforge.com/wow/addons/group-highlight) [![GitHub release](https://img.shields.io/github/v/release/jordinbrouwer/GroupHighlight?label=GitHub)](https://github.com/jordinbrouwer/GroupHighlight/releases/latest)
<!-- release:end -->

## Usage

### Editor

<img src="docs/images/1-editor.png" alt="Editor: a header band with the logo, a bar with Enabled and who gets an arrow, and boxes for the look, a preview and the members, with the amber warning at the bottom." width="320">

- `/gh` or `/grouphighlight`: open the editor. Type it again (or press Esc) to close it.
- Drag the header band (with the logo and the name) to move the window. Everything you change shows up in the game world immediately, and the position of the window is kept.
- At the top is a bar with who gets an arrow; below it are the boxes **Look**, **Preview** and **Members**. Hover over any option for a tooltip.
- **Enabled** turns every arrow on or off, also above yourself and your target. While it is off, only the bar is shown.
- **Show**: Nobody, Party (your party except yourself; in a raid your own group) or Raid (everyone in the raid). **Me** and **Target** are separate switches that also work with Nobody.
- Boxes that do nothing right now are hidden: with Nobody and both switches off, Look, Preview and Members; with Nobody and without Me, Members. A narrow window puts the bar on two lines.
- **Reset**: the boxes Look and Members have a small reset icon next to their title that puts only that box back to its defaults. Click it twice: the first click shows **Click again** in red for three seconds.
- The amber band at the bottom says that arrows don't work above friendly players inside dungeons and raids.
- Close the window with the cross in the header band.

### Window size

- Drag the grip in the bottom right corner to change the width and height of the window (it can't be made wider than the default). The size is kept.
- Wide, the boxes sit in two columns; narrow, in one column. When the boxes don't fit, a thin scroll bar appears.
- Right-click the grip to go back to the default size.

### Look

<img src="docs/images/2-look.png" alt="Look: the shape dropdown open, with the shapes, My drawings with rename, copy and delete icons, and + New drawing." width="320">

- Pick a shape from the dropdown: a triangle, one, two or three chevrons (with or without fading out), a diamond, a circle, a star, a map pin, a shield, a sword or a plus. The triangle, diamond, circle, star, shield, sword and plus can be filled or an outline (an outline circle is a ring); the pin is solid or has a round hole.
- Or pick one of **My drawings**, under the shapes in the same dropdown, to use a picture of your own; **Draw** beside the dropdown opens the Draw window on it. A player with their own look in the shape picker can get their own drawing.
- **My drawings** are kept for all your characters. A **Target** is there to start with; it is an ordinary drawing you can change or delete (it does not come back). The icons on every drawing rename it, copy it (the copy gets a name like "Target copy", ready to rename) and delete it (click twice); **+ New drawing** starts an empty one and opens the Draw window. Changing a drawing changes it for everyone who uses it; for a variant, make a copy.
- **Shape size** and **Lift above name** set how big the shape is and how high it sits. The preview shows the result.

### Members

<img src="docs/images/3-members.png" alt="Members: a table with a name, a shape and a colour swatch per group member." width="320">

- Arrows use the class colour by default.
- The table lists the players who get an arrow: your party (in a raid your own group), with Raid everyone in the raid, and with Nobody only yourself. You are in it only when **Me** is on. With more than five names it scrolls.
- Left-click a swatch to open the colour picker for that player, right-click to go back to the class colour.
- The Look column gives a player their own shape: left-click to open the shape picker, right-click to go back to the shape from Look.
- A chosen colour or shape is remembered by name and realm, the same on all your characters.

### Colour picker

<img src="docs/images/4-colour-picker.png" alt="Colour picker: the hex code and the colour at the top, a colour field, a hue bar, presets, and Cancel and Okay." width="320">

- The picker is fixed to the editor, next to it at the height of the Members table, and moves with it.
- It has a colour field, a hue bar and a preset for every class. The hex code and the new colour (on the far right) are in its title bar; type six hex digits in the hex field, for example FF8800. The result shows in the game immediately.
- **Okay** keeps the colour, **Cancel** or Esc puts the old one back. Esc closes only the picker, not the editor (in combat it closes both).
- Choosing exactly the class colour stores nothing, so the player keeps following their class.

### Shape picker

- Opens next to the editor, in the same place as the colour picker (only one of the two is open at a time). Opening one of them closes the Draw window and keeps what you drew.
- The same dropdown, options, **Shape size** and **Lift above name** as Look. The result shows in the preview and in the game immediately.
- **Okay** keeps the shape, **Cancel** or Esc puts the old one back. Choosing exactly the look from Look stores nothing, so the player keeps following Look.

### Draw window

<img src="docs/images/5-draw.png" alt="Draw window: the pixel sizes, the grid with the Target drawing, the colours of the drawing, and Cancel and Okay." width="320">

- Opens next to the editor (next to the shape picker when that is open) with **Draw** beside the dropdown in Look or in the shape picker. It is only the board for that drawing; its name is in the title.
- Left-drag draws, right-drag erases. The mouse wheel zooms in and out (up to 8×) on the spot under the mouse; middle-drag moves the zoomed drawing.
- **Pixels**: 16, 32, 48 or 64 pixels wide and high. Going down loses detail.
- Colours: **Player colour** (half white in its swatch) follows the class colour or the colour you chose for that player; after it come the colours the drawing uses; **+** opens the colour picker. Up to 62 colours in one drawing.
- Every stroke shows in the game as soon as you let go of the mouse. **Okay** keeps the drawing, **Cancel** or Esc puts back its pixels and size.

### Key binding

- Settings > Keybindings > AddOns > GroupHighlight has **Turn the arrows on or off**. Bind a key to it yourself.
- Pressing it switches **Enabled** off or back on. The other options stay as they are.
- Each press shows the new state in a toast at the top of the screen, for example "Highlight: Off.". Click a toast to close it.

### Settings panel

- Settings > AddOns > GroupHighlight has an **Open GroupHighlight** button that opens the editor (or type `/gh`).

### Limitations

- **Arrows need nameplates.** An arrow only appears above a unit that has a visible nameplate. Units without one (objects, units out of nameplate range or out of view) get no arrow.
- **Friendly nameplates.** Only the party and raid modes change nameplate settings: while one is active, the `nameplateShowFriends`, `nameplateShowFriendlyPlayers` and `nameplateShowAll` CVars are turned on, and your previous values are restored when you select Nobody, turn Enabled off or log out (so they stay right if you disable the addon). The previous values are kept per character. CVar changes wait until combat ends; a change the game refuses is tried again later.
- **Dungeons and raids.** The game blocks addons from friendly nameplates there, so arrows above other players cannot be shown. Friendly nameplates are therefore not turned on inside dungeons, raids and scenarios: your own setting comes back on entering and the addon's again on leaving. Raid markers are no alternative: placing them is a protected action that addons are not allowed to do.
- **Your target.** Works for players and enemies, and for friendly NPCs when you have friendly NPC nameplates turned on in the game's nameplate settings. The target option never changes your nameplate settings, and its tooltip shows which case applies.
- **Yourself.** You have no nameplate, and addons cannot read the screen position of a character, so the arrow above yourself sits at a fixed spot above the screen centre and scales with the camera zoom.

## Development

Please see [CONTRIBUTING](CONTRIBUTING.md) for development checks and contribution guidance.

## Feedback

Please remember that I'm always working to improve the addon, so I'm interested in hearing directly from you about anything you want to share or ask. You can report this using the issues on GitHub.
When reporting bugs or unexpected behavior, include your addon version and an overview of your current options.

## Changelog

Please see the [CHANGELOG](CHANGELOG.md) for more information about recent changes.

## License

This project is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).

## Support me

If you find my work valuable or just want to show your appreciation, you can buy me a coffee!

[!["Buy Me A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://buymeacoffee.com/jordinbrouwer)
