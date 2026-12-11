# DragonFly V0.3.3 (unofficial prototype)

A ZyraAudio prototype based on Linwood Butterfly v2.6.3. Not endorsed by or affiliated with Iridescent Counseling. For evaluation with fictional notes only.

- Original application and copyright: [LinwoodDev/Butterfly](https://github.com/LinwoodDev/Butterfly).
- Modified source: [DragonFly_Prototype](https://github.com/ZyraAudio/DragonFly_Prototype/tree/dragonfly-prototype).
- Software remains under AGPL-3.0; see LICENSE and upstream branding notices.
- V0.2 changes the web identity, artwork, splash, default color schemes and home banner. Drawing, storage and .bfly compatibility are unchanged by design.
- High, medium and low artwork variants are separate assets. The wordmark has no tagline; the optional additional splash glow is a CSS variable.
- The practice's original logo is not included. Practice approval and artwork rights review are required before official distribution.

## V0.3 - Canvas-first interface

- Branded home screen, direct blank canvas creation matching the active theme, and four suggested backgrounds (when no favorites have been set).
- New boards start with pen, text, translucent highlighter, eraser, straight-line connector, lasso select, pan, undo and redo. Existing notes and the full Add Tool menu remain unchanged.
- Personalization includes three dragonfly designs and adjustable UI logo glow; preferences are stored locally.
- The web app checks for new versions on startup and focus, and periodically while open. It prompts to save and close all app tabs before applying the new cached build. No automatic reload or clearing note data.
- Browser installation icon and startup artwork remain fixed to the approved low/high variants respectively.

### V0.3 Personalization hotfix

- Use the same Material UI controls as the rest of the application and a bounded layout for appearance controls. Add a widget regression test for rendering and choosing a logo.
- Follow-up interface goals: independent left/right placement for the color/options bar; a configurable press-and-hold on-screen modifier (for example, temporary eraser); test shape recognition and toolbar reordering separately with mouse, touch and stylus. Existing working behavior is preserved.

### V0.3.2 - Independent accents and quality repairs

- Accent defaults to 2/24 and can be turned completely off. By default its colors follow the active Design palette; Custom Accent unlocks an independent palette picker with three calm presets and existing design palettes.
- Experiments unlocks the optional Skateland Glow Skate Night palette, disabled by default. No automatic increase in intensity, animation or flashing.
- Static gradient edge accents on cards, dialogs, menus and branded surfaces; logo halo follows the artwork instead of a circular backdrop. High contrast suppresses decoration.
- Version label is DragonFly V0.3.2. Original Butterfly package/file version remains separate.

### V0.3.3 - Skateland Glow Skate Night

- Experiments unlocks a separate Personalization switch, which temporarily overrides the normal accent without changing its saved palette or Custom Accent setting.
- The regular palette is visibly crossed out during the override; switching Skateland off restores the normal selection.
- The neon renderer uses saturated colors, layered wide halos and bright tube edges. Normal accents are unchanged; the existing slider controls both modes, with zero disabling glow and high contrast suppressing decorative effects. No flashing or pulsing.
- Legacy selected neon palettes migrate to the override with Tranquility as the regular fallback.
- Independent toolbar placement remains a later V0.3 milestone.
