# Stinky Rat

This repository holds three Godot 4.5 projects.

## `reference/`

The existing game, **Stinky Rat Reborn**, kept as a design reference. Open `reference/project.godot` in Godot 4.5. Nothing here has been ported forward yet.

## `final/`

Where the new version is built. It is an empty Godot 4.5 project (default Forward+ renderer, no main scene, no game logic). Open `final/project.godot` to start the rebuild.

## `polished/`

A cleanup and polish pass of the current playable game, copied from `reference/` so the original project stays intact. Open `polished/project.godot` in Godot 4.5.

This folder keeps the same scenes, assets, and gameplay loop: movement, combat, weapons, abilities, enemies, the boss cat, pickups, chests, upgrades, and UI. The pass focuses on runtime safety, signal wiring, typing, and readability.

## Repository files

`.gitignore`, `.gitattributes`, and `.editorconfig` stay at the repository root and apply to all three projects. Godot cache folders (`.godot/` and `.import/`) are gitignored. Import metadata (`*.import`) that belongs to project assets lives with those assets under `reference/` and `polished/`.
