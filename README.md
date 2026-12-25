# Open Saber VR
This is a fork of [Beep Saber by NeoSpark314](https://github.com/NeoSpark314/BeepSaber) ported to Godot 4.3 and OpenXR (WIP)
(The OQ Toolkit is only partially ported/patched for it to work on Godot 4 with OpenXR, most features that are not used in this project will not work)

This fork tries to improve the experience and make it more of it's own game instead of just a demo.



# Steam Frame build and new looks
This fork of [leandrodreamer/BeepSaber](https://github.com/leandrodreamer/BeepSaber) adds a native Linux ARM64 build for the Steam Frame, removes frame spikes during songs and has new looks for the whole game. It has not been tested on a real Steam Frame or in any other headset yet.

## Looks
Left the default look, right the new one:

![Default look on the left, new look on the right](doc/images/look_comparison.jpg)

Everything can be switched on its own in the settings, and the buttons **Classic look** and **New look** change all of it at once.

**Scenery:** four new worlds. They follow the light events of the map, and their equalizers, mountains and signs move with the music. *Scenery Motion* turns the movement off.

![Neon Hall, Sunset Drive, Crystal Space and Aurora Lake](doc/images/sceneries.jpg)

**Blocks:** four styles.

![Classic, Neon, Obsidian and Crystal blocks](doc/images/block_styles.jpg)

**Sabers:** four blades with matching handles, next to the two original ones.

![Neon blade, Obsidian blade, Crystal blade and Katana](doc/images/sabers.jpg)

**Saber trails:** four styles that work with every saber.

![Classic, Ribbon, Streaks and Sparks](doc/images/trails.jpg)

**The rest:**
- *Neon Walls and Bombs*: glass walls and glowing mines
- *Cut Effects*: sparks, shock waves, and sparks when the sabers touch
- *Neon Score Display*: large combo, multiplier, grade and song progress

All glow is painted by the shaders, so it works without the *Glow* setting, which would switch off foveated rendering. GPU time per frame on an Intel UHD at 1280x720, one run each:

| scenery without blocks | | view full of blocks, in Neon Hall | |
|---|---|---|---|
| Classic look | 2.6 ms | Classic | 4.7 ms |
| Neon Hall | 2.7 ms | Neon | 3.8 ms |
| Crystal Space | 3.2 ms | Obsidian | 4.0 ms |
| Sunset Drive | 3.3 ms | Crystal | 4.7 ms |
| Aurora Lake | 4.0 ms | | |

Sabers and trails, while both sabers swing in Neon Hall, median of three alternating rounds:

| saber with Ribbon trail | | trail with Neon blade | |
|---|---|---|---|
| Neon blade | 2.95 ms | Classic | 2.8 ms |
| Obsidian blade | 3.0 ms | Ribbon | 2.95 ms |
| Crystal blade | 3.0 ms | Streaks | 3.1 ms |
| Katana | 3.2 ms | Sparks | 3.3 ms |

The default saber with the Classic trail takes 2.9 ms in the same test.

The new sceneries take 0.15 to 0.26 ms of CPU time per frame on a desktop PC.

## Readable menus
Menus are drawn at twice their size, filtered, and always with 4x MSAA. Songs use the setting *Smooth Edges in Songs*, 2x by default. GPU time in Neon Hall with 24 blocks, same PC as above: 3.0 ms without, 4.0 ms with 2x, 4.7 ms with 4x. *Foveated Rendering* is off by default and never touches the menus.

## Performance
CPU time on a desktop PC, median. At 90 Hz a whole frame has 11.1 ms.

| | before | after |
|---|---|---|
| an arc appears | 14.3 ms | 0.55 ms |
| a wall appears | 1.08 ms | 0.25 ms |
| a bomb appears | 0.49 ms | 0.21 ms |
| score text changes | 0.17 ms | 0.01 ms |
| saber trail, every frame | 0.029 ms | 0.009 ms |

Tags to compare: `v0.5.0-frame-pre` (native build only), `v0.5.0-frame-post` (with the optimizations), `v0.5.0-frame-neon` (with neon blocks), `v0.5.0-frame-scenery` (with sceneries, block styles and effects), `v0.5.0-frame-sabers` (with everything above), `v0.5.1-frame` (sharp menus, smooth edges, foveated rendering is now optional).

Installation and build steps: [STEAM_FRAME.md](STEAM_FRAME.md) (German).

# About Open Saber
This is a basic implementation of the beat saber game mechanic for VR using the [Godot Game Engine](https://godotengine.org/) and the [Godot Oculus Quest Toolkit](https://github.com/NeoSpark314/godot_oculus_quest_toolkit). The main objective of this project is to show how a VR game can be implemented using
the Godot game engine.

The main target platform is the Oculus Quest but it should also work with SteamVR if you add the OpenVR plugin to the addons folder in the godot project.

Originally this game was (and still is) a demo game as part of the Godot Oculus Quest Toolkit. To keep the demo implementation small
this stand alone version was forked so that it can be changed and developed independent of the original demo.

![screenshot01](doc/images/OS0.4.0_1.gif)
![screenshot02](doc/images/OS0.4.0_2.gif)
![screenshot03](doc/images/OS0.4.0_3.gif)
# About the implementation
This game uses godot 4.8. The implementation supports to load and play maps from [BeatSaver](https://beatsaver.com/).
To export for android headsets the godot openxr vendors plugin may be needed

There is one demo song included that is part of the deployed package.

You can play custom songs by downloading them in the in-game menu. 

# Credits
The included Music Track is Time Lapse by TheFatRat (https://www.youtube.com/watch?v=3fxq7kqyWO8)

# Licensing
The source code of the godot beep saber / open saber game in this repository is licensed under an MIT License.
