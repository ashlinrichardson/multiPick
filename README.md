# multiPick
[Nigel Stewart](http://www.nigels.com/glt/gltzpr/)'s ZPR interface: plus object picking example for linux. Have used on mac and windows before; this version is Ubuntu / linux oriented

![alt text](screenshot.png)

Note to self: should update this with the "moveAtom" feature

## Build and run (Linux and macOS)

    cd cpp
    make
    ./zpr.exe

The same `make` works on Linux (freeglut: `sudo apt install freeglut3-dev`) and on
macOS, Apple Silicon or Intel (Apple's built-in OpenGL/GLUT; needs only the Xcode
Command Line Tools: `xcode-select --install`). The `c/` version builds the same way.

## Side-by-side (SBS) stereo for XR glasses (cpp/ version, macOS)

Tested target: VITURE Luma Pro XR glasses (3840x1200 in 3D mode = 1920x1200 per eye).

With no glasses in 3D mode connected, the program behaves exactly as before.

**Recommended setup:** glasses connected as an *extended* display; VITURE's
Immersive 3D (2D-to-3D conversion) turned off; then press and hold the right-arm
button (R1) for ~3 s to put the glasses in 3D (SBS) mode.

**Automatic:** on macOS the program checks for glasses at startup and every 2 s.
When the glasses are in 3D mode, the 3D window moves onto them, goes full-screen,
and draws a left-eye view in the left half and a right-eye view in the right half.
When the glasses go back to 2D, the window returns to normal.

**Console commands** (type in the window, press Enter):

| Command | Effect |
|---|---|
| `stereo` | toggle stereo (F3 also toggles; on a Mac laptop that's fn+F3) |
| `stereo on` / `stereo off` | force on / off (`off` pauses automatic switching until `stereo on`) |
| `swap` | swap left and right eyes |
| `sep <deg>` | total eye-separation angle in degrees (default 3; larger = more depth) |
| `displays` | list connected displays (macOS) |
| `stereo help` | list these commands |

**Command-line flags:** `--mono` (never switch automatically), `--stereo` (start in
stereo, even with no glasses: draws SBS in the normal window, for testing),
`--sep=<deg>`, `--swap`.

How it works: the same orthographic projection as the mono view is used for each eye;
each eye's view is rotated by +/- sep/2 degrees about the vertical axis, giving real
binocular depth without changing the look of the plot. The mouse maps across the
whole window onto one eye's view; the system cursor is hidden and a small cursor is
drawn in both eyes. Picking, rotate, zoom and pan work as in mono.

Files: `cpp/sbs.h`, `cpp/sbs.cpp` (stereo rendering, commands),
`cpp/sbs_display.h`, `cpp/sbs_display.cpp` (finds the glasses display; macOS
CoreGraphics, part of macOS). Future work: `BACKLOG.md`.
