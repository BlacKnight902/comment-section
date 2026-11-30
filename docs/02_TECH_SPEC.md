# 02 — Tech Spec (v2)

## Engine

| Item | Value |
| --- | --- |
| Engine | Godot 4.7.2-stable — **VERIFIED** |
| Verification | Confirmed as the current stable release on godotengine.org (released 18 Aug 2026; 4.8 still in beta) on 2026-11-28 |
| Edition | Standard (not .NET) |
| Language | GDScript |
| Renderer | Compatibility (2D, widest hardware support) |
| License | Apache 2.0 (LICENSE file added in the first commit) |

Why GDScript, not C#: no .NET install for contributors, faster iteration, and
it keeps a web build possible later. Revisit only if performance demands it.

## Platforms

| Platform | Status |
| --- | --- |
| Windows | First build |
| Linux | First build, same project |
| macOS | LATER (needs paid Apple signing and notarization) |

## Architecture

Simulation and presentation are kept apart, so rules can be tested without a window
and an AI (or a future Kindred Polis link) can drive the same rules.

| Folder | Holds | May depend on |
| --- | --- | --- |
| `sim/` | Pure rules: page grid, factions, turn order, theme clock, seat count. No nodes, no rendering. | Nothing outside `sim/` and `data/` |
| `data/` | Faction and palette definitions (IDs, colors per theme) | Nothing |
| `ai/` | AI faction decision-making | `sim/` |
| `ui/` | Scenes and scripts that draw the page and take input | `sim/`, `data/` |
| `tests/` | Headless rule tests | `sim/`, `data/`, `ai/` |

Rules:

- All randomness uses one seeded RNG owned by the simulation, so any game can be replayed.
- Colors live only in `data/`, keyed by faction ID and theme. Code never hard-codes a hex value.
- Faction IDs match file 01 (F-COMMENTS, F-VARIABLES, F-COMMANDS, F-STRINGS).

## Testing and builds

- Tests run headless (`godot --headless`) so they can run in GitHub Actions on every change.
- Tests are plain Godot scripts with no add-on framework, so nothing depends on a third
  party keeping up with Godot. Run them with `godot --headless --path . -s tests/run_tests.gd`;
  the exit code is the number of failures.
- Windows and Linux exports are built by CI once the first scene runs.

## Risks

- **Godot 4.8 will ship soon** with some breaking changes. We stay on 4.7.2 and upgrade
  deliberately, not mid-gate.
- **Look-alike colors are a feature, not a bug** (the All the same layer), but the UI must
  still let a player tell factions apart on demand, for example by hover or a legend.
- **Color-only meaning hurts colorblind players.** Plan a non-color marker per faction
  (glyph or pattern) early; retrofitting it is harder.
