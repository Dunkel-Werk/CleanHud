# Changelog

## 1.3.0

### Added

- Continuous preview with fixed values while the Position tab of the settings window is open.
- Sphere highlight that follows the sun and moon based on the server time.
- Scale marks at 25, 50, and 75 percent on the arcs.
- Opt-in debug mode with a window for copying up to 500 messages.
- `THIRD_PARTY_LICENSES.txt` with the license notices for third-party code.

### Changed

- Converted bars, spheres, arcs, portrait rings, and the laurel wreath to SVG for clean edges at different scales. Failed SVG files are retried up to three times.
- Replaced the logo and minimap textures with PNG files and removed all TGA textures.
- Matched the arc border, background, and scale mark colors to the bars, and aligned the sphere scale marks with the fill level.
- Portrait rings now surround the portrait, and the laurel wreath of rare and elite units sits directly on the ring.
- `/cleanhud preview` now shows incoming healing and placeholder portraits, and respects hidden displays.
- `/cleanhud size` is limited to the 100–500 range used in the settings.

### Fixed

- Unit menu buttons could block showing or hiding displays in combat.
- Portrait click area changes made in combat were not applied when combat ended.
- Portrait click areas were misplaced at scales other than 1 and for the target of target in the arc style.
- Combat opacity and the pet's idle fade did not update when combat started or ended.
- The pet display stayed translucent after opening the settings without a pet.
- Hidden Blizzard frames stayed hidden while the HUD was turned off.
- Custom health colors turned red below 25 percent health.
- Player and pet units without a resource showed an empty resource display.
- Arcs did not update when the fallback for protected target values was used.
- `/cleanhud calib` stored invalid values and rejected `reverse false`; invalid saved values are now reset.

## 1.2.1

- Made left-clicking the pet and target-of-target portraits target the corresponding unit.
- Updated target debuff duration labels to show seconds with `s` through 99 seconds and rounded-up whole minutes with `m` from 100 seconds.
- Added a target threat percentage display that can be positioned independently.
- Added remaining-duration text to player and target debuff icons when supported by the client.
- Added separate options to fade the chat and quest tracker after five seconds without mouse hover; chat reappears when opened or when whisper and group messages arrive.
- Added incoming direct-heal previews behind the current health value.

## 1.2.0

- Added three display styles: bars, split spheres, and radial arcs.
- Added independent positioning for health values, resource values, portraits, and unit groups.
- Added editable size and scale ranges, custom health and resource colors, and position reset defaults.
- Added health and resource scale marks to bars and spheres, matching the arc display.
- Added unit portraits, levels, context menu buttons, and native aura containers.
- Added options for hiding Blizzard unit frames, the player debuff display, chat, and the quest tracker.
- Standardized slash commands under `/cleanhud`; removed the `/chud` and `/chudarc` aliases.
- Placed drag handle labels below the settings window in the frame hierarchy.

## 1.1.0

- Added configurable HUD positioning and controls for size, scale, and opacity.
- Added a settings window with German and English text and a minimap button.
- Added position reset controls and separate positioning for health and resource values.
- Added bars and split spheres alongside the radial display, with scale marks and matching outlines.
- Added configurable colors and per-unit display options.

## 1.0.0

- Initial release of CleanHud for World of Warcraft: Forever (Interface 16001).
- Added radial health and resource displays for the player, pet, target, and target of target.
- Added numeric displays, portraits, and options to hide selected Blizzard unit frames.
- Added support for the client's protected health and resource values.
