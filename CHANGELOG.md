# Changelog
Written by the release pipeline from the commits; see `CONTRIBUTING.md`.

## [Unreleased](https://github.com/jordinbrouwer/GroupHighlight/compare/1.6.3...master)

## [1.6.3 (2026-12-29)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.6.3)

### Fixed
- Show names with a space in tooltips, and give their text the same room above and below. ([f1f368b](https://github.com/jordinbrouwer/GroupHighlight/commit/f1f368bbd0df59a01280af73e0d621f32aec446b))

## [1.6.2 (2026-12-29)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.6.2)

### Fixed
- Make the logo sharper in the addon list and the window. ([d12d5f2](https://github.com/jordinbrouwer/GroupHighlight/commit/d12d5f29c9332403998c3b6f4128a4dfcdef5d72))

## [1.6.1 (2026-12-04)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.6.1)

### Fixed
- Nameplates come back on logout, and drawings, the colour picker, member colours and target colours behave again. ([7e8637d](https://github.com/jordinbrouwer/GroupHighlight/commit/7e8637d1aa168ffeadffc0465c014c4c95d91e6a))

## [1.6.0 (2026-12-02)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.6.0)

### Added
- A bar at the top of the editor with Enabled, Show (Nobody, Party, Raid), Me and Target; boxes that do nothing are hidden. ([bcfe6d6](https://github.com/jordinbrouwer/GroupHighlight/commit/bcfe6d62a487e18edb16194542276bde283dd882))

### Fixed
- In a raid, Party only puts arrows above your own group. ([96d79af](https://github.com/jordinbrouwer/GroupHighlight/commit/96d79af50f9f3ab39211f7482667f037f1d303df))
- Names show with a space, as in the game. ([41e3c4b](https://github.com/jordinbrouwer/GroupHighlight/commit/41e3c4bf1408a6861805297f18b8e310a9fb331e))

## [1.5.0 (2026-12-01)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.5.0)

### Added
- The shape Drawing: draw your own pictures in the Draw window next to the editor, up to 64×64 pixels with a colour per pixel (or the player colour), and keep them by name under My drawings in the shape dropdown, for Look or for one player. Rename, copy and delete them there; a Target is there to start with.

### Changed
- Off now turns every arrow off, also the one above your target.
- Esc in the colour picker, the shape picker or the Draw window closes only that window, not the editor (in combat it still closes both).

### Fixed
- Colours and shapes are kept by name and realm, also for players of your own realm, so another character on another realm no longer gives them to a different player with the same name. Names you chose before get the realm of the first character you log in with.
- Your own nameplate settings are kept per character, and are no longer forgotten when the game refuses to put them back right away.
- No more stutter while dragging a colour or slider, or when many players join a raid at once: changes are now applied once per frame, and the arrow above yourself no longer looks up its look and colour 20 times a second.
- A player whose name loads late now gets their own colour and shape without waiting for the next group change.
- Resetting Members while a colour or shape picker is open can no longer be undone by that picker's Cancel.
- The reset icon's tooltip now changes to "Click again" while you hover it.
- A damaged saved setting (Lift, or a member colour) no longer stops the addon from loading its settings.

## [1.4.1 (2026-11-27)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.4.1)

### Fixed
- The header no longer cuts off the second line of its description when the window opens. ([8bf0f96](https://github.com/jordinbrouwer/GroupHighlight/commit/8bf0f966d90da4437fe3c10cf7f549a47407f768))

## [1.4.0 (2026-11-27)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.4.0)

### Added
- New arrow shapes: a diamond, a circle, a star, a map pin, a shield, a sword and a plus. The diamond, the circle, the star, the shield, the sword and the plus can be filled or drawn as an outline (an outline circle is a ring); the pin is solid or has a round hole.
- A shape per party member: Members has a Look column. Left-click it to open the shape picker next to the editor (the same dropdown, options, Shape size and Lift above name as Look; Okay keeps, Cancel or Esc undoes), right-click to go back to the shape from Look. Members without their own shape follow Look; the preview shows the member you are editing.

### Changed
- In Look, the shape is picked from a dropdown with an icon per shape instead of a row of buttons.
- The option Filled now works for every shape with an outline version, not only the triangle. Your setting is kept.
- The box Party colours is now called Members.
- The slider Arrow size is now called Shape size.
- In the colour picker the new colour now sits at the far right of the title bar, with the hex code to its left.
- Resetting Members also puts every member back on the shape from Look.

## [1.3.1 (2026-11-26)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.3.1)

### Fixed
- The description in the header stays inside the window and ends with "..." when it doesn't fit. ([18aad77](https://github.com/jordinbrouwer/GroupHighlight/commit/18aad77359d1dbb0c282031e0ff250b429854082))

## [1.3.0 (2026-11-25)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.3.0)

### Added
- The editor can be resized: drag the grip in the bottom right corner to change its width and height, right-click it to go back to the default size. Wide, the sections sit in two columns; narrow, in one column with a thin scroll bar.
- In a raid, Party colours lists everyone in the raid. With more than five names the list scrolls.
- A hint "or type /gh" under the button on the settings page.

### Changed
- New look for the editor, the colour picker and the settings page in GroupHighlight's own gold and grey: a header band with the logo, the name and a short description (drag it to move the window), every section (Who gets an arrow, Look, Preview, Party colours) in its own box, switches instead of check boxes, flat buttons, the addon's own tooltips and a thin outline on all texts.
- The key binding now shows a toast at the top of the screen ("Highlight: Off.") instead of a line in the chat. Click a toast to close it.
- The amber warning about dungeons and raids moved from under the title bar to the bottom of the editor.
- Reset next to each section title is now only an icon, without the word. The first click shows "Click again" in red.
- Party colours is a table with Name and Colour columns.
- The colour picker is called "Colour" and sits next to the editor at the height of the Party colours box.
- Shorter tooltips, for example on Also above your target.
- The code is split into smaller files; your settings are kept.

### Removed
- The Expressway font. The windows use the game's own fonts again.

## [1.2.0 (2026-11-19)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.2.0)

### Added
- A Reset link next to each section title (who gets an arrow, look, party colours) that puts only that section back to its defaults. It asks for a second click to confirm.
- Own font (Expressway) for the editor, colour picker and settings panel.
- Own flat check boxes and a new close cross in the editor title bar.

### Changed
- Friendly nameplates are no longer turned on inside dungeons, raids and scenarios, where arrows above friendly players can't be shown anyway. Your own setting comes back there.
- Lines and borders are now exactly one pixel thick at every UI scale.

### Removed
- The Defaults and Close buttons at the bottom of the editor.
- Dragging the arrow above yourself; it now always sits at its fixed spot.

## [1.1.0 (2026-11-17)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.1.0)

### Added
- `shell` (ShellCheck) and `smoke` checks. The `toc` check now also catches Lua files missing from the `.toc` and duplicate entries.

### Changed
- The editor title bar no longer shows the version number.
- CI runs every check as its own job, picked up automatically from `scripts/check/`.
- Tag releases run all checks before packaging and publishing.

## [1.0.0 (2026-11-11)](https://github.com/jordinbrouwer/GroupHighlight/releases/tag/1.0.0)

### Added
- Arrow above party and raid members, drawn on their nameplates.
- Modes: Off, Party and Party + Raid. The arrow above yourself is a separate option.
- Arrow shapes: a filled or outline triangle, or one to three chevrons that can fade out or stay equally bright.
- Class colors by default, with a colour per player that is remembered by name and realm.
- Own colour picker with a colour field, a hue bar, a preset for every class and a hex field.
- Arrow size and lift above the name.
- Optional arrow above your current target, for units with a nameplate. This never changes your nameplate settings.
- Editor window opened with `/gh`: movable, with a live preview and changes that show in the game world immediately.
- Amber strip under the editor title bar that says arrows don't work above friendly players inside dungeons and raids.
- The arrow above yourself can be dragged into place while the editor is open.
- Key binding to turn the arrows off and back on to the previous mode.
- Settings panel under Options > AddOns with a button that opens the editor.
- Addon icon.
- CD workflow that packages tagged releases, creates a GitHub release and publishes to CurseForge (requires the `CF_API_TOKEN` and `CF_PROJECT_ID` secrets).