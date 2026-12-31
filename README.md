# TotK Recomp

<p>
  <a href="../../releases/latest">Download</a> ·
  <a href="#installing">Installation Guide</a> ·
  <a href="https://discord.gg/nrUt2wD8Qv">Discord</a> ·
  <a href="https://recomplauncher.com/game/totk-pc-recomp">Get in RecompLauncher</a> ·
  <a href="https://www.donationalerts.com/r/valentderah">Support Project</a>
</p>

**TotK Recomp** is a static recompilation of *The Legend of Zelda: Tears of the Kingdom* (Nintendo Switch, 2023) into a native x86-64 application for Windows and Linux ([docs/architecture.md](docs/architecture.md)).

> [!IMPORTANT]
> **No game files are included.** You need your own legally obtained copy of *Tears of the Kingdom*, dumped from your own console: the base game and the 1.1.0, 1.2.1 or 1.4.3 update. Instructions for obtaining those files will not be provided.
>
> The game is built from your files on your machine, so the result contains the game. It is for your own use. Do not share it.

## About this fork

This is a fork of [valentderah/totk-pc-recomp](https://github.com/valentderah/totk-pc-recomp) (MIT), kept on top of upstream's `main` (now v0.5.4) with a few additions below. Everything upstream has is still here. AMD upscaling, frame generation, `barrier_merge` and support for mods with their own code, which this fork carried first, are upstream's own versions now.

Written with Claude, tested on an AMD RX 7900 XT (RDNA 3) on Linux.

- **FSR 4 on native Linux (experimental).** `scene_upscaler = fsr4` works on Linux with a third-party `amd_fidelityfx_upscaler_vk.so` next to the game, tested with [Cyboman FSR 4](https://github.com/zgauthier2000/fsr4-shader-performance-overrides) (FSR 4.1.2 and 4.1.2 Lite). That library is GPL-2.0 and a beta: you download it yourself, and nothing of it is in this repository. Setup: [docs/building.md](docs/building.md), "Linux".
- **Frame generation with HDR output**, which upstream keeps off until it is tested on an HDR display, and **`frame_gen_hold`**, which keeps the game at half the frame limit while frame generation is on.
- **Renamed mod folders keep their code patches.** Upstream switches such a mod off until the game is rebuilt.
- **`shadow_split` and `tex_lod_bias`** settings: the spacing of the sun shadow's steps, and sharper distant ground textures.
- **Shader override.** A folder `shader_override` next to `totk` (or `shader_override = <folder>` in `totk.ini`) holds replacements for game fragment shaders, named by their SPIR-V hash, so a rendering fix can be tried without a rebuild; `shader_override = 0` turns it off. `tools/make_skin_override.py` uses it to give the character skin soft form shading (it needs `spirv-cross` and `glslangValidator`). The override files derive from the game's shaders, so they stay on your machine.
- **MAKO helper (Linux).** `tools/mako_run.sh [game folder]` runs the game with the [MAKO](https://github.com/eugeniosegala/MAKO) Vulkan layer for frame generation. The script downloads MAKO's own release and checks its SHA-256; this repository contains no MAKO code (it is GPL-3.0-or-later).

Earlier versions of this fork also had motion blur, `fsr_model`, `fsr_version`, `fg_provider`, `log_verbose`, Windows builds from Linux, FSR 4 through fsr4-vk, and capture keys and world-clock frame dumps. They were not carried over to v0.5.4 and are still in the git history. That work came in part from [VictorSCosta](https://github.com/VictorSCosta) (upstream PR #876), [Hatsune-Cthulhu](https://github.com/Hatsune-Cthulhu) (#906), [valentderah](https://github.com/valentderah) (#1084, #1089) and Eric Dallo, through [itaskaev2](https://github.com/itaskaev2/totk-pc-recomp)'s fork (The Second Quest on 1.4.3). Thanks to all of them, and to everyone credited in upstream's history.

## Status

Early development. The game is playable on Windows and Linux; visual bugs and crashes are still expected.

Report problems as issues, following [CONTRIBUTING.md](CONTRIBUTING.md).

## Features

- Native code, not emulation
- Game updates 1.1.0, 1.2.1 and 1.4.3; 1.2.1 and 1.4.3 saves carry over between them
- Takes NSP and XCI game files, and compressed NSZ and XCZ as they are: the setup unpacks them itself
- 60 fps by default; up to 144 fps or the monitor's refresh rate (experimental)
- Custom resolutions (1080p, 2k...), supersampling and AMD FSR 1 upscaling
- NVIDIA DLSS / DLAA on RTX GPUs: the setup downloads `nvngx_dlss.dll` from NVIDIA's DLSS SDK repository
  (github.com/NVIDIA/DLSS, NVIDIA RTX SDK license) when it finds an RTX GPU; untick it in the setup to skip it
- AMD FSR 3.1 on any GPU, and AMD FSR 4 on Windows on the Radeon GPUs AMD's FSR SDK libraries support, in the same
  modes as DLSS: for FSR 4 the setup downloads AMD's signed FSR SDK libraries
  (github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK, AMD FSR SDK license), ticked by default with an AMD GPU
- HDR10 output with peak, game and HUD brightness settings
- Ultrawide monitors, 21:9 and 32:9 (2560x1080, 3440x1440, 3840x1600, 5120x2160, 3840x1080, 5120x1440, 7680x2160):
  the camera sees the whole width, the map and the loading screen fill it without bars or stretching, and the HUD sits
  at the screen's edges or in the middle 21:9 or 16:9 (`hud_width`)
- Other screen shapes from 4:3 to 32:9, each with the camera and the interface in that shape: 16:10 (Steam Deck,
  handhelds), 3:2 (Surface, Framework), 4:3 (iPads, CRT monitors) and phones (19.5:9, 20:9) for streaming; on shapes
  narrower than 16:9 the view can keep the 16:9 width (`vert_plus`, off by default)
- Anisotropic texture filtering up to 16x, for sharp ground into the distance
- In-game settings menu (F1) and performance overlay (F10)
- Play time across runs on the Game tab of the settings menu, kept in `playtime.txt` next to the saves
- Discord Rich Presence ("Playing TotK Recomp" with the play time), off by default, own application id supported
- Setup in 12 languages, in-game menu in 12 ([Languages](#languages))
- Keyboard, mouse and gamepad with remapping, rumble and gyro
- Stereo or 5.1 surround sound output
- Xbox and PlayStation button prompts: Xbox's LB, RB, LT, RT, Menu, View and A, B, X, Y, or PlayStation's ○ × △ □, L1, R1, L2, R2, Options and Share, as labelled on the button to press, with either button layout
- Shaders prepared at install instead of during play
- Mods made for emulators: unpack a mod into the `mods` folder next to `totk.exe`; switch and order them in the menu. RomFS
  mods, TKMM's merged output and ExeFS code patches (`.ips`, `.pchtxt`) work; the game rebuilds itself for code patches
  ([docs/mods.md](docs/mods.md)). HD texture packs work: the port grows the texture heap a pack asks for by itself. Tested
  with the HDPacks.com 4K Texture Pack v1.0 on 1.4.3 and 1.2.1; other packs come with no guarantee
- Atmosphère cheats: put a cheat file into a mod and switch its cheats in the menu ([docs/cheats.md](docs/cheats.md))

## Languages

The game keeps the text and voices of every language it shipped with. The port's own setup and in-game menu (F1) come
in these; both follow the Windows display language, and you can change the menu language on the Game tab. A Traditional
Chinese Windows gets the Simplified Chinese setup and menu.

| Language | Setup | In-game menu |
|---|:---:|:---:|
| English | ✅ | ✅ |
| Русский | ✅ | ✅ |
| Português (Brasil) | ✅ | ✅ |
| 简体中文 | ✅ | ✅ |
| Deutsch | ✅ | ✅ |
| Français | ✅ | ✅ |
| Español | ✅ | ✅ |
| Italiano | ✅ | ✅ |
| Nederlands | ✅ | ✅ |
| 日本語 | ✅ | ✅ |
| 한국어 | ✅ | ✅ |
| Tiếng Việt | ✅ | ✅ |

Spotted a clumsy phrase, or want your language added? The setup texts are in `installer/text/<language>.json`, the
menu texts in `runtime/ui_text.c`; open an issue or a pull request ([CONTRIBUTING.md](CONTRIBUTING.md)). Fixes from
native speakers are welcome.

## Installing

### Windows

Requirements: Windows 10 or later, an x86-64 CPU with SSE4.2 (AVX2/FMA machines get a faster build), a GPU with Vulkan 1.3 (`VK_EXT_external_memory_host` recommended: without it the game copies its memory pools and runs slower), about 36 GiB free during setup (20 GiB after).

1. Download `TotK-Setup-<version>-windows.zip` from [Releases](../../releases/latest) and unpack it.
2. Start `TotK-Setup.exe`. If SmartScreen warns about an unsigned app, choose *More info*, then *Run anyway*.
3. Pick your game files, the language and an install folder, and press *Start*. The setup builds the game once. With
   an NVIDIA RTX GPU it also downloads NVIDIA DLSS, unless you untick *Download NVIDIA DLSS*; turn DLSS on in the
   menu (F1). With *Download AMD FSR 4* ticked (the default with an AMD GPU) it downloads AMD's FSR SDK libraries;
   in the menu, pick *AMD FSR 4* as the *3D scene upscaler*.
4. Play `totk.exe` from the install folder.

### Linux

Requirements: as on Windows, plus Linux 6.7 or later and glibc 2.34 or later (Ubuntu 22.04, Debian 12, Fedora 35, SteamOS 3).

1. Download `TotK-Setup-x86_64.AppImage` from [Releases](../../releases/latest), or build it ([docs/installer.md](docs/installer.md), "Linux release").
2. Make it executable (`chmod +x TotK-Setup-x86_64.AppImage`) and start it. On a Steam Deck, do this in Desktop Mode.
3. Pick your game files, the language and an install folder, and press *Start*.
4. Play `totk` from the install folder.

The installed game checks GitHub Releases at startup. Click the notification or open **Game → Updates** to see release notes and choose Stable or Preview. Save your game before selecting **Update**. The game closes after the download and Setup starts it again after a successful update. You can also run a newer setup on the same folder. Saves and settings are kept.

Settings are in the in-game menu and in `totk.ini` ([totk.ini.example](totk.ini.example) lists every key). Controls: [docs/controls.md](docs/controls.md).

## Credits

TotK Recomp builds on the projects below. What was taken from each, with its license, is listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

- [LAS Recomp](https://github.com/peiikai/LASRecomp)
- [MacNativeGames](https://github.com/ly05010419/MacNativeGames)
- [d2r-mobile](https://github.com/jhaizhou-ops/d2r-mobile) and [nxnative](https://github.com/seedds/nxnative)
- [SavageWindRecomp](https://github.com/Revivedx/SavageWindRecomp)
- [Ryujinx](https://github.com/Ryujinx/Ryujinx)
- [deko3d](https://github.com/devkitPro/deko3d)
- [hactool](https://github.com/SciresM/hactool)
- [SDL 3](https://libsdl.org), [Dear ImGui](https://github.com/ocornut/imgui), [AMD FSR 1](https://github.com/GPUOpen-Effects/FidelityFX-FSR), [Vulkan Memory Allocator](https://github.com/GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator), [libopus](https://opus-codec.org), [libvpx](https://chromium.googlesource.com/webm/libvpx), [Zstandard](https://github.com/facebook/zstd)
- [Switchbrew](https://switchbrew.org) and the Switch homebrew community
- This fork can also load [Cyboman FSR 4](https://github.com/zgauthier2000/fsr4-shader-performance-overrides) by zgauthier2000 (GPL-2.0) and run [MAKO](https://github.com/eugeniosegala/MAKO) by eugeniosegala (GPL-3.0-or-later). Both are separate programs the player downloads; no code of either is in this repository

## License

The project's own code is under the [MIT License](LICENSE); third-party code keeps its own license ([THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)). The license grants nothing for Nintendo's game.

TotK Recomp is an independent, non-commercial fan project, not affiliated with or endorsed by Nintendo. *The Legend of Zelda*, *Tears of the Kingdom* and *Nintendo Switch* are trademarks of Nintendo.

## Building from source

[docs/building.md](docs/building.md) lists the toolchain and the steps. Everything the build writes stays under `build\` and `generated\`, which git ignores; run `tools/check_content.py` before a commit. Testers: [docs/tester-guide.md](docs/tester-guide.md).

Most of the code and documentation is written by AI coding agents (Claude Code) under the maintainer's direction; the maintainer plays every build and decides what is merged. [AGENTS.md](AGENTS.md) holds the rules they work under.
