# Horizon Android Performance Profile

This records the initial Android strategy without changing global engine defaults.

## Initial target
- ABI: arm64-v8a
- Build: template_release
- Renderer: Mobile
- Physics target: 60 ticks per second for the first gameplay prototype
- Frame pacing: use the existing Android Swappy integration when available
- Keep debugging/profile builds separate from release builds

## Build notes
Use the repository's supported Android build instructions with a valid Android SDK/NDK setup. The exact Android API value must match the installed NDK and the requirements in platform/android/detect.py. Do not copy an API level from an old guide without checking the toolchain.

Build the full native engine with a supported desktop or cloud build environment. A phone-only workflow is not a realistic way to compile the entire engine.

## Benchmark protocol
Record device model, SoC/GPU, Android version, available RAM, build commit, build type, renderer, resolution, quality preset, average FPS, 1% low, frame-time graph, CPU/GPU time, memory and temperature.

Run the same scene for at least three repeatable sessions. Compare warm runs separately from cold-start runs.

## Initial low-end project preset
- Mobile renderer.
- MSAA disabled initially; evaluate 2x only if GPU time allows.
- Shadow casting limited to important lights and a short distance.
- No real-time global illumination.
- Low-cost materials and limited transparency.
- LOD and visibility ranges for distant geometry.
- Conservative texture sizes and GPU-friendly compressed formats.
- Avoid heavy depth-of-field, motion blur and multiple full-screen effects.

These are project-level starting points, not universal engine defaults.

## Optimization gate
Do not merge a renderer or physics optimization until a reproducible baseline exists, a profiler trace identifies the bottleneck, the change is isolated, the same benchmark is run before/after, and visual correctness/stability/frame pacing are checked on the target device.
