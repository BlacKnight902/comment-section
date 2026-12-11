# Comment Section

Turn-based strategy game: invented peoples made of colored code text fight for seats on a page
of script. Godot 4.7.2 standard (not .NET), GDScript, Compatibility renderer, 1280x720. Apache 2.0.
Version 0.1.0. No scenes yet: only the simulation and tests exist.

## Layout
- `sim/` pure rules: `page_grid`, `theme_clock`, `seat_count`, `influence`, `pooling`, `victory`.
  No nodes, no rendering; may only depend on `sim/` and `data/`.
- `data/factions.json` faction ids and colors per theme (never hard-code hex in code).
- `tests/run_tests.gd` headless rule tests; `tools/simulate.gd` batch AI-only game simulator.
- `docs/01_GAME_OVERVIEW.md` design, `docs/02_TECH_SPEC.md` architecture and engine decisions.
- Planned but absent: `ai/` and `ui/` (see tech spec).

## Run / test
Run from the repo root (any Godot 4.7.2, e.g. `~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64`):
```
godot --headless --path . -s tests/run_tests.gd        # exit code = number of failures
godot --headless --path . -s tools/simulate.gd -- --games 1000 --seed 1
```
Simulator options: `--size small|standard|large`, `--public 0.20`, `--cycles N`.

## Rules that bite
- All randomness goes through one seeded RNG owned by the simulation, so games replay.
- Faction ids match the overview doc (F-COMMENTS, F-VARIABLES, F-COMMANDS, F-STRINGS).
- Tests are plain scripts with no add-ons; keep it that way.
- Simulator spread/AI rules are marked PLACEHOLDER; do not treat them as design.
- Keep the spec docs and code in step when a rule changes.
