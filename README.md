# AsciiShader

A **real-time ASCII rendering** proof-of-concept built with Godot 4.7. The left half of the screen shows the raw procedural world; the right half shows the same image converted to ASCII characters. The yellow divider line between them follows the mouse.

![ASCII POC — raw world on the left, ASCII render on the right](poc.png)

## How it works

A two-layer, fully shader-based setup:

### 1. Procedural world — `world.gdshader`

The bottom layer turns an animated height map generated from fbm noise into biome colors:

| Elevation | Biome |
|-----------|-------|
| < 0.38 | Deep water |
| 0.38 – 0.48 | Shallow water |
| 0.48 – 0.53 | Sand |
| 0.53 – 0.63 | Grass → forest |
| 0.63 – 0.72 | Rock |
| 0.72 – 0.82 | Mountain |
| > 0.82 | Snow |

It also scatters random bright specks (flowers/lights) on land — these show up as bright-colored glyphs on the ASCII side. Press `R` to reseed the world.

### 2. ASCII conversion — `ascii.gdshader`

The top layer samples the screen texture (`hint_screen_texture`) and, for every character cell to the right of the divider:

1. **Glyph selection** — The luminance of the cell color (`0.299R + 0.587G + 0.114B`) maps to an index in a 10-character density ramp (`" .:-+=*%@#"`): dark cells become spaces, bright cells become `#`.
2. **Background color** — The closest color (by RGB distance) to the cell color is picked from a 16-color **dark palette**.
3. **Foreground color** — The glyph pixels get the closest color from a 16-color **light palette**.

Both palettes consist of 7 hues × 2 brightness levels + 2 grays, generated at runtime in `main.gd`.

### 3. Glyph atlas — `main.gd`

Characters are hand-defined as 5×7 bitmaps, packed into 8×8 cells (with a 1px left offset), and drawn into an `ImageTexture` atlas (80×8) at runtime. There is no font file — glyphs come straight from code.

## Controls

| Input | Effect |
|-------|--------|
| Mouse (horizontal) | Slides the divider line |
| Wheel up / down | Cell size ±1 px (4–32 px) |
| ↑ / ↓ | Cell size ×2 or ÷2 (4–32 px) |
| `R` | New world (reseed) |
| `ESC` | Quit |

## Running

Requires [Godot 4.7](https://godotengine.org).

```sh
# Normal run
godot --path .

# POC mode: fixed seed (20261202), saves a screenshot to res://poc.png
# after 1.2 seconds and quits
godot --path . -- --poctest

# POC + debug grid that draws cell borders in red
godot --path . -- --poctest --griddebug
```

The `poc.png` in this repository is the output produced by `--poctest` mode.

## Verification tools

Two helper scripts exist to verify the POC output mechanically:

```sh
# Extracts every ASCII cell from poc.png and compares it against the
# expected 5x7 bitmap patterns; prints the match percentage and the
# character distribution
godot --path . -s analyze.gd

# Measures the real cell size from the red borders in --griddebug output
godot --path . -s inspect.gd
```

## Files

| File | Purpose |
|------|---------|
| `main.tscn` / `main.gd` | Scene, layer setup, glyph atlas, palettes, input handling, POC mode |
| `world.gdshader` | Procedural fbm world (biomes, animation, bright specks) |
| `ascii.gdshader` | ASCII conversion sampling the screen texture |
| `analyze.gd` | `poc.png` verification: cell ↔ bitmap pattern matching |
| `inspect.gd` | Cell size measurement from the debug grid |
| `poc.png` | Screenshot produced by `--poctest` mode |
