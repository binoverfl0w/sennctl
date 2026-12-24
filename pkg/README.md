Blood's own packages, copied from https://github.com/anomalyco/blood at v0.0.19 (MIT, see LICENSE).

They are copied because Blood refuses inline assembly in downloaded packages, and `ui` uses it on
Linux, so a plain `source: .Blood` dependency does not build. A workspace cannot mix these copies with downloaded
packages that use them, so `tui`, `terminal`, `ansi` and `fuzzy` are here too, for `sennctl`. Changes from the original:

- test files are left out, and the manifests no longer list them; so are the macOS and Windows sources
  of `ui`, so it only builds on Linux
- `ui` finds wgpu-native in `ui/linux/third_party/wgpu`, where `build.sh` puts it
- `ui` sets the normal arrow when the mouse enters a Wayland window (`cursor-shape-v1`); the original sets
  nothing, so the pointer kept the shape of the window it came from

Once a released Blood builds `ui` on Linux as a dependency, delete this folder,
take `pkg/**` out of `workspace.blood`, and use `source: .Blood` in the manifests again.
