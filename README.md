# Open Saber VR
This is a fork of [Beep Saber by NeoSpark314](https://github.com/NeoSpark314/BeepSaber) ported to Godot 4.3 and OpenXR (WIP)
(The OQ Toolkit is only partially ported/patched for it to work on Godot 4 with OpenXR, most features that are not used in this project will not work)

This fork tries to improve the experience and make it more of it's own game instead of just a demo.



# Steam Frame build and Neon Blocks
This fork of [leandrodreamer/BeepSaber](https://github.com/leandrodreamer/BeepSaber) adds a native Linux ARM64 build for the Steam Frame, removes frame spikes during songs and has a new look for the blocks. It has not been tested on a real Steam Frame yet.

## Neon Blocks
Left the default look, right the new one. Switch between them with **Neon Blocks** in the settings.

![Default blocks on the left, Neon Blocks on the right](doc/images/neon_blocks_closeup.jpg)
![The same comparison during a song](doc/images/neon_blocks_ingame.jpg)

The blocks have rounded edges, reflections, a recessed glowing arrow and a hot cut surface, and they light up when a saber comes close. There are no post effects involved. With the view full of blocks a frame took 4.1 ms on the GPU, compared to 4.6 ms with the default look (Intel UHD, 1280x720).

## Performance
CPU time on a desktop PC, median. At 90 Hz a whole frame has 11.1 ms.

| | before | after |
|---|---|---|
| an arc appears | 14.3 ms | 0.55 ms |
| a wall appears | 1.08 ms | 0.25 ms |
| a bomb appears | 0.49 ms | 0.21 ms |
| score text changes | 0.17 ms | 0.01 ms |
| saber trail, every frame | 0.029 ms | 0.009 ms |

Tags to compare: `v0.5.0-frame-pre` (native build only), `v0.5.0-frame-post` (with the optimizations), `v0.5.0-frame-neon` (with Neon Blocks).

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
