# Backlog / future changes

## SBS stereo (XR glasses)

1. **Linux SBS support.** Rendering already works on Linux (`stereo on` / `--stereo`
   draws side-by-side in the current window). Missing: finding the glasses display
   and moving the window onto it full-screen. Options, least dependency first:
   - parse `xrandr --query` output with `popen()` (no new library), or
   - link `libXrandr` (`-lXrandr`).
   Implement in `cpp/sbs_display.cpp` (the Linux stubs are marked there). Then test
   with the glasses on Linux, including freeglut's `glutFullScreen()` on a
   non-primary monitor.
2. **Port SBS to KGC 2010** (`ashlinrichardson/kgc2010`). Same approach: the
   "3d Cluster Plot" window (`GLUT3d::draw3d()` in `glut.cpp`) draws once per eye;
   `zpr.cpp` (`zprReshape`, mouse handlers) uses one eye's width. `sbs.*` and
   `sbs_display.*` from this repo can be reused nearly as-is.
3. **Software 2D/3D switching** (optional). Currently you hold the glasses' R1
   button. VITURE's developer SDK may allow switching from software, but it would be
   a closed vendor library (a real new dependency); check Luma Pro support and licence.
4. **If full-screen lands on the wrong display on macOS.** The program uses
   `glutPositionWindow()` then `glutFullScreen()` and prints a check
   ("stereo window covers the glasses display: OK" or a NOTE). If Apple's GLUT
   full-screens onto the main display instead, the fix is a few lines of
   Objective-C (Cocoa) to place a borderless window on the glasses' screen.
5. **Perspective stereo option** (asymmetric frustum) as an opt-in mode. The
   current orthographic + small-rotation method keeps the exact look of the plot.
6. **Half-SBS** (1920-wide, each eye squeezed) for hosts that can't output 3840 wide.
7. **Convergence control**: shift the zero-depth plane (currently the scene origin),
   and optionally place the text overlay at a chosen depth.
8. **Other versions in this repo**: `c/` (now builds on macOS too), `cu/` (CUDA),
   `py/` have no SBS support.

## Pre-existing quirks noticed (left unchanged so behaviour is identical)

- `zprReshape()` sets only `_left/_right` (wide windows) or only `_top/_bottom`
  (tall/square windows); the other pair stays 0. As a result, right-drag panning
  moves only vertically in the default square window, and only horizontally in wide
  windows (including each 1920x1200 stereo eye view).
- `WINDOWX/WINDOWY` stay at 400 and are not updated on reshape, so the mono text
  overlay is laid out for a 400x400 window (stereo uses the real eye size).
- The committed `c/zpr` file is a Linux x86-64 binary; run `make` in `c/` to rebuild
  it for your machine.
