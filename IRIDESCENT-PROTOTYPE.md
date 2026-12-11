# DragonFly V0.6 (unofficial prototype)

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
- Independent toolbar placement continues in V0.3.4.

### V0.3.4 - Direct panel layout menus

- Each of the five editor panels has a local menu with eight independent dock positions, plus a restore-original-placement choice. The original placement remains unchanged until the first docking override. Docking preferences are stored locally. Main toolbar size and rows, zoom control layout, and property width are available locally. Existing View settings remain available; changing a legacy position clears that panel's override.

- User-facing settings hints use DragonFly branding; upstream attribution and compatibility identifiers are unchanged. Fix two neon-renderer lint warnings.

- Main tools and navigator buttons use compact grids at corners and vertical strips on side edges. Pen/color options use a responsive swatch grid at corners and a vertical list on the sides. Advanced text, component and presentation controls retain their scrollable original content within a bounded panel; further native reflow is pending.
- Panels sharing a dock stack. Existing note format, drawing tools, storage and licenses are unchanged. Direct freeform dragging is not included.
- Regression tests cover independent persisted positions, the eight-option local menu, and non-overlapping dock positions with canvas hit testing. Actual Flutter and device checks remain necessary.

### V0.3.5 - Adaptive advanced options

- Text and Markdown controls wrap into bounded, vertically scrollable groups at side and corner docks; font selectors and grouped toggles adapt to the available width.
- Component previews stack vertically on side docks and wrap at corners. Presentation controls wrap while the timeline retains its horizontal interaction.
- Horizontal layouts and existing tool actions are preserved. Full widget and device checks are pending.

### V0.3.6 - Hold-to-use modifier

- Optional on-screen modifier configured in the main toolbar layout menu: off, eraser, hand/pan or lasso. It uses the existing document tool settings where available and does not change the selected permanent tool.
- The modifier sits with the zoom controls. Pointer release, cancellation and app lifecycle changes release it; an in-progress canvas stroke retains the temporary tool until that stroke finishes. Activation is guarded against stale asynchronous requests.
- Settings persist locally; physical touch/stylus and live multi-pointer tests remain pending.

### V0.3.7 - Original canvas glyphs

- Original vector glyphs for common canvas tools, add and docking controls; selected state uses heavier strokes and existing theme colors. Alternate pen icons and specialized tool icons retain the original fallback. Artwork is provisional pending visual review.
- Rendering smoke tests cover every glyph and common tool mappings.

### V0.4.0 - Reflection and planning

- Optional, collapsed home-screen section with Daily journal, Thought map, and Weekly reflection layouts. Each starts with four editable labeled areas, theme-matching backgrounds and the standard drawing tools.
- Opens a new local-target canvas without automatic remote saving. Existing notes, favorites, file format and template menus are unchanged. Layouts are general-purpose, not clinical assessments or treatment recommendations.
- Tests create and serialize a fictional document from each template in light and dark modes.

### V0.4.1 - Analyzer correction

- Remove redundant type tests and unreachable fallback branches from temporary-tool icon selection, as identified in the V0.3.7 quality workflow. Keep all functional changes and tests.

### V0.6 - Drawing workspace and optional reflection tools

- Opt-in Drawing workspace preset (main toolbar menu): compact tool selector at the top, options/colors at left, navigator/layers at right, zoom at bottom left and properties at bottom right. The compact selector uses existing note tools, retains direct undo/redo and Add controls, and includes Edit selected tool. Switch compact mode off to restore the full reorderable toolbar. Restore original workspace removes dock overrides and compact mode, preserving unrelated preferences. The preset replaces existing custom dock positions only when selected.
- Direct Layers shortcut toggles the existing navigator on large screens and opens the existing layer dialog on smaller screens. No new layer storage model or proprietary note format.
- Reflection and planning now offers six editable layouts. Daily check-in has optional feeling, energy and activity descriptors, without scoring or submission; choices are inserted as editable text in a new local-target canvas without autosave. Small steps and Conversation notes provide blank prompts for goals, support and conversation preparation.
- Improve all reflection layouts with clear section outlines, initial canvas margins and separate outline, heading and writing layers. The original V0.4.1 Daily journal opened in the browser, but its upper-left heading overlapped the editor chrome.
- Interaction inspiration: [Procreate interface](https://help.procreate.com/procreate/handbook/interface-gestures/interface), [QuickMenu](https://help.procreate.com/procreate/handbook/interface-gestures/quickmenu), [Daylio](https://daylio.net/), [Finch self-care](https://help.finchcare.com/hc/en-us/articles/42149821015693-New-User-Guide). No copied artwork or proprietary implementation.
- Optional descriptors and layouts are general-purpose, not assessments, diagnosis, treatment, or clinician reporting. Prototype evaluation uses fictional entries only; privacy, storage and practice review are outstanding.
- Regression tests cover workspace settings persistence and restoration, compact menu selection, optional check-in choices/cancel/blank behavior, and serialization of all six light/dark layouts. Actual test and deployment results are tracked in GitHub Actions.

## Remaining roadmap toward V0.99 beta

- Finish V0.3: verify hold-to-use temporary tool, visual review of the original glyph set, and additional adaptive layout refinements. Preserve toolbar reordering and existing drawing behavior.
- V0.4: visually verify the optional non-clinical journaling and thought-organization layouts. No practice-specific clinical requirements or approval have been supplied.
- V0.5 and subsequent stabilization: mouse, touch, stylus/Apple Pencil, Windows, Android, Apple and browser/PWA testing; storage, offline behavior, updates and export checks. Review upstream updates separately rather than merging automatically.
- V0.6 through V0.99: evidence-driven stabilization iterations. Do not mark hardware tests complete without access to the relevant hardware or declare a beta ready merely by changing its version label.
- V1.0 remains subject to feedback, artwork rights review and explicit practice approval. This publicly hosted prototype is for fictional notes only.
- Every pushed application revision receives a unique visible version, including corrective builds.
