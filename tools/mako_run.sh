#!/usr/bin/env bash
# Optional helper (Linux): run the game with the MAKO frame-generation Vulkan layer.
#
#   tools/mako_run.sh [game folder] [totk arguments...]
#
# The game folder is the one with the totk binary; without one, the current folder. Environment: MAKO_MULT=2 (output
# frames per game frame), MAKO_DIR (where MAKO is downloaded: build/mako in this repository when the script runs from its
# tools folder, otherwise ~/.cache/totk-mako, so the script can also be copied next to the game).
#
# HDR: MAKO supports HDR only through Gamescope (its HDR pipeline guide, "Toggle and launch contract"), so when the game
# runs with HDR (TOTK_HDR=1, or hdr = 1 in the game folder's totk.ini) the script starts it inside `gamescope
# --hdr-enabled` with the variables MAKO's HDR toggle exports (DISABLE_GAMESCOPE_WSI=1, DXVK_HDR=1,
# MAKO_DISABLE_HDR_EXPOSURE=0) and the game on X11, the window MAKO's Gamescope bridge looks for. It stops when
# gamescope is missing. MAKO_GAMESCOPE=1 or 0 forces Gamescope on or off (default: on with HDR); GAMESCOPE_ARGS replaces
# the default Gamescope arguments (--hdr-enabled -f, and -W/-H/-w/-h from window_size of the environment or totk.ini);
# MAKO_DRY_RUN=1 prints the command and exits. HDR on a desktop session needs Gamescope to be allowed HDR output.
#
# MAKO (https://github.com/eugeniosegala/MAKO) is GPL-3.0-or-later software, so nothing of it is copied into this
# repository or shipped by it. The script downloads upstream's release tarball, checks its SHA-256, and starts ./totk
# with the layer enabled through the Vulkan loader's own variables. It does not need mako-launch.
set -euo pipefail
URL=https://github.com/eugeniosegala/MAKO/releases/download/render-v5.0.0/MAKO-Renderer-v5.0.0-linux.tar.xz
SHA=c59eda9681aab614474fc74a99194fe6445190fcea500eed89367e09b299fb9f
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -n "${MAKO_DIR:-}" ]; then work="$MAKO_DIR"
elif [ -d "$here/runtime" ] && [ -d "$here/tools" ]; then work="$here/build/mako"
else work="${XDG_CACHE_HOME:-$HOME/.cache}/totk-mako"; fi
prefix="$work/prefix"
if [ -d "${1:-}" ]; then game="$1"; shift; else game="$PWD"; fi
[ -x "$game/totk" ] || { echo "no totk binary in $game (usage: mako_run.sh [game folder] [totk arguments...])" >&2; exit 2; }

if [ ! -f "$prefix/lib/libmako-render.so" ]; then
    mkdir -p "$work" "$prefix"
    tar_file="$work/mako.tar.xz"
    [ -f "$tar_file" ] || curl -fL --retry 3 -o "$tar_file" "$URL"
    [ "$(sha256sum "$tar_file" | cut -d' ' -f1)" = "$SHA" ] || { echo "SHA-256 mismatch for $tar_file" >&2; rm -f "$tar_file"; exit 1; }
    tar -xJf "$tar_file" -C "$prefix"
fi

# ---- HDR and Gamescope
ini_get() {   # ini_get <key>: the first uncommented "key = value" of the game folder's totk.ini
    sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*\([^#;[:space:]]*\).*/\1/Ip" "$game/totk.ini" 2>/dev/null | head -1
}
if [ -n "${TOTK_HDR+x}" ]; then hdr_val="$TOTK_HDR"; else hdr_val="$(ini_get hdr)"; fi
case "${hdr_val,,}" in 1|true|on|yes) hdr=1;; *) hdr=0;; esac
case "${MAKO_GAMESCOPE:-auto}" in 1) use_gs=1;; 0) use_gs=0;; *) use_gs=$hdr;; esac
if [ "$use_gs" = 1 ] && ! command -v gamescope >/dev/null 2>&1; then
    echo "mako_run.sh: HDR with MAKO needs Gamescope, which is not installed (MAKO supports HDR only through it)." >&2
    echo "  Install gamescope, or run without HDR (TOTK_HDR=0, or hdr = 0 in totk.ini), or MAKO_GAMESCOPE=0 to try anyway." >&2
    exit 1
fi

mkdir -p "$work/cfg"
cat > "$work/cfg/conf.toml" <<T
version = 2

[global]
allow_fp16 = true

[[profile]]
name = "totk"
active_in = ["totk"]
frame_generation_provisioned = true
frame_generation_enabled = true
multiplier = ${MAKO_MULT:-2}
scaling_enabled = false
T

cd "$game"
# The game's own frame generation must stay off: two generators in one swapchain do not work.
export ENABLE_MAKO=1 MAKO_CONFIG="$work/cfg/conf.toml" MAKO_PROFILE=totk TOTK_FRAME_GEN=0
export VK_ADD_IMPLICIT_LAYER_PATH="$prefix/share/vulkan/implicit_layer.d${VK_ADD_IMPLICIT_LAYER_PATH:+:$VK_ADD_IMPLICIT_LAYER_PATH}"
if [ "$use_gs" = 1 ]; then
    # MAKO's HDR launch contract: Gamescope WSI off for the game, HDR exposure on
    export DISABLE_GAMESCOPE_WSI=1 DXVK_HDR=1 MAKO_DISABLE_HDR_EXPOSURE=0
    export SDL_VIDEODRIVER="${SDL_VIDEODRIVER:-x11}"   # the X11 window of Gamescope's Xwayland, which MAKO's bridge validates
    if [ -z "${GAMESCOPE_ARGS+x}" ]; then
        GAMESCOPE_ARGS="--hdr-enabled -f"
        size="${TOTK_WINDOW_SIZE:-$(ini_get window_size)}"
        if [[ "$size" =~ ^([0-9]+)x([0-9]+)$ ]]; then
            GAMESCOPE_ARGS="$GAMESCOPE_ARGS -W ${BASH_REMATCH[1]} -H ${BASH_REMATCH[2]} -w ${BASH_REMATCH[1]} -h ${BASH_REMATCH[2]}"
        fi
    fi
    if [ -n "${MAKO_DRY_RUN:-}" ]; then
        echo "gamescope $GAMESCOPE_ARGS -- ./totk $*"
        echo "env: DISABLE_GAMESCOPE_WSI=1 DXVK_HDR=1 MAKO_DISABLE_HDR_EXPOSURE=0 SDL_VIDEODRIVER=$SDL_VIDEODRIVER ENABLE_MAKO=1 TOTK_FRAME_GEN=0"
        exit 0
    fi
    # shellcheck disable=SC2086
    exec gamescope $GAMESCOPE_ARGS -- ./totk "$@"
fi
if [ -n "${MAKO_DRY_RUN:-}" ]; then echo "./totk $*"; echo "env: ENABLE_MAKO=1 TOTK_FRAME_GEN=0"; exit 0; fi
exec ./totk "$@"
