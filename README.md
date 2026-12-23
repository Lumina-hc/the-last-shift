# The Last Shift

A first-person horror game built with Godot 4.7.2. You are a night-shift security guard in a large, dimly lit hospital. The shift runs from 00:00 to 06:00. After dark, a ghost appears in a random ward and begins hunting you. Only when you raise your DSLR camera can you see her. Take her photo and she vanishes, only to respawn somewhere else in the building. Survive until 06:00 and the night is over.

## Gameplay

- **Shift timer**: one night lasts six real-time minutes, from 00:00 to 06:00. Survive until sunrise to win.
- **The ghost**: she spawns in a random accessible ward and hunts you through the corridors and halls. She grows faster as the night goes on and as you take more photos.
- **The camera**: the ghost is invisible to the naked eye. Raise the DSLR (viewfinder mode) to see her. A photo within range banishes her and she respawns in another ward. The camera runs on a battery that drains while raised and recharges while lowered.
- **Heartbeat**: a low heartbeat plays and speeds up the closer she gets.
- **Getting caught**: if she reaches you, a close-up jumpscare plays and the run ends.
- **End screen**: shows how long you lasted, how many photos you took, shutter count and accuracy.

## Controls

| Action | Input |
| --- | --- |
| Move | W / A / S / D |
| Sprint | Shift |
| Raise / lower camera | Right mouse button, or F |
| Take a photo | Left mouse button (camera raised) |
| Zoom | Mouse wheel (camera raised) |
| Pause | Esc |

## Features

- Realistic, high-detail hospital map generated from an external asset bundle: three wings, a central lobby, connecting corridors, 29 rooms and 23 enterable wards.
- Grid-based pathfinding for the ghost across the whole building.
- Dark, heavy atmosphere: filmic tonemapping, fog, SSAO, glow, flickering corridor lights and low-frequency ambient sound design.
- Fully scripted runtime world construction: layout data, lighting, ward signs, scrawls, spawning, state machine and UI are all built in code.
- Clean, hard-edged UI with no rounded corners.

## Requirements

- Godot 4.7.2 (desktop development uses the Forward+ renderer).
- No third-party plugins or addons.

## Running

Open the project folder in Godot 4.7.2 and press F5, or run from a terminal:

```
Godot_v4.7.2-stable_win64_console.exe --path "D:\dev\The Last Shift"
```

Export presets for **Windows Desktop** and **Web** are included in `export_presets.cfg` (export templates for 4.7.2 are required).

Note: `main.tscn` only contains a root node with `main.gd`. The hospital, lights, labels, player, ghost and UI are created at runtime in `_ready()`, so the editor's 3D viewport is empty until the game runs.

## Project Structure

```
assets/          Models (hospital, ghost, DSLR), audio, textures, fonts
scenes/          main.tscn (entry scene)
scripts/         Game logic
  main.gd        State machine, environment, lights, labels, ghost spawning, jumpscare, results
  map_data.gd    Ward tables, spawn points and the pathfinding grid
  player.gd      Movement, camera handling, shutter and battery
  ghost.gd       Ghost states, visibility rules, hunt and attack poses
  audio.gd       Sound effects and distance-driven heartbeat
  game_ui.gd     Menus, settings, pause, HUD, viewfinder overlay, results
  cam_overlay.gd Camera viewfinder overlay
  ui_kit.gd      Shared UI drawing helpers
shaders/         Surface, viewfinder and danger effects
icon.svg         Project icon
export_presets.cfg
```

## License

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE) for the full text.