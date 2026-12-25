# Horizon Engine Android Benchmark

A deterministic Godot project for establishing a repeatable rendering baseline. It is separate from engine source code.

## Test procedure

1. Open this folder as a Godot project.
2. Export and install the same build on the target Android device for every run.
3. Let the scene run for 30 seconds after loading to reduce shader-warmup effects.
4. Record device model, Android version, GPU, renderer, resolution, and thermal state.
5. Run Individual Meshes for 60 seconds and export CSV.
6. Switch to MultiMesh, warm up for 30 seconds, run for 60 seconds, and export again. Rename each CSV before the next export because the same user-data path is reused.
7. Repeat each mode three times. Compare average FPS and frame time; note stutter, heat, and memory use.

## What this measures

- A fixed 20 × 20 grid of 400 boxes.
- Individual mode creates 400 MeshInstance3D nodes.
- MultiMesh mode submits the same geometry through one MultiMeshInstance3D.
- Both modes share the same mesh and material.

This is a focused draw-submission experiment, not a complete game benchmark. It does not prove a universal FPS gain or measure every CPU/GPU bottleneck. Keep resolution, device state, renderer, and build settings identical.

## Android notes

Use an ARM64 Android export for the target device. The project requests Godot's Mobile renderer, but backend availability depends on the device and export configuration. Record the renderer reported by the running build. Do not compare results from different renderers as if they were equivalent.

CSV is written to user://horizon_benchmark.csv. On Android, retrieve it through the app's user-data directory; a share/export flow can be added later.

## Change policy

This benchmark does not modify engine source. It is the measurement baseline for future, evidence-driven engine work.
