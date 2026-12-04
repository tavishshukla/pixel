# pixel

## standalone Windows engine / editor (current preview)

Pixel now has an independent desktop editor preview that runs without Godot. Download [v0.2.0-preview](https://github.com/txvish22/pixel/releases/tag/v0.2.0-preview), extract the Windows x64 ZIP and run `Pixel.exe`. The release includes nine placeable assets, object movement via left-drag, elevation adjustment via Shift + left-drag, and matching desktop source and build instructions in the ZIP. Core tests passed according to the release notes; interactive Windows testing is still pending.

[Download Windows x64](https://github.com/txvish22/pixel/releases/download/v0.2.0-preview/Pixel-Windows-x64-preview-2.zip) · [Pixel website](https://txvish22.github.io/pixel/)

## original Godot prototype

The sections below describe the earlier procedural terrain prototype retained on `main`, not the standalone desktop editor.

a procedural world generation playground. the plan is to turn this into a proper world-building tool, one working feature at a time.

## what's in it right now

- seeded 3d terrain made from layered noise
- elevation-based terrain colors
- basic water, sky and directional lighting
- orbit camera with zoom
- seed box so you can revisit a world
- copy seed button for sharing a world with someone else
- terrain height and detail sliders
- regional temperature and moisture fields that create broad biome zones
- elevation-aware climate cooling and biome-based terrain colours
- random seed button for quick exploring
- remembers the last seed and settings between launches

## run it

1. install Godot 4.3 or newer: https://godotengine.org/download
2. clone this repo
3. open the folder with `project.godot` in Godot
4. press **F5**

no asset packs or plugins needed.

## controls

- hold right mouse button and move to orbit
- scroll to zoom
- press escape to release the mouse

## roadmap

- [x] first 3d terrain prototype
- [x] seeded generation
- [x] basic lighting and water
- [x] terrain height and detail controls
- [x] save the last-used world settings
- [x] copy a seed to the clipboard
- [ ] live terrain regeneration while adjusting settings
- [x] first regional biome colours driven by temperature and moisture
- [ ] editable climate controls and a biome legend
- [x] save and load world presets
- [ ] rivers and erosion
- [ ] export heightmaps and meshes
- [ ] visual node graph

## layout

```
pixel/
├── scenes/
│   └── main.tscn
├── scripts/
│   ├── main.gd
│   ├── orbit_camera.gd
│   └── world_generator.gd
├── project.godot
└── .github/workflows/godot.yml
```

github actions also opens the project headlessly and tries to boot the scene on pushes and pull requests.

the biome colours are an early procedural approximation, not a full climate simulation yet. the goal is real features and small commits, not pretending it's finished already.
