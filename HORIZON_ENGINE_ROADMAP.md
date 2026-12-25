# Horizon Engine

Horizon Engine is a mobile-first 3D engine initiative built on this Godot fork.

The project keeps Godot's proven editor, scene system, renderer backends, import pipeline, and platform support. Engine changes are developed incrementally and measured against an unchanged baseline. The goal is a dependable Android-first 3D workflow, not a risky rewrite of the entire engine.

## Initial targets

- Android-first runtime, with desktop builds retained for development and profiling.
- ARM64 as the primary Android architecture.
- Scalable rendering presets for low, medium, and high capability devices.
- Stable frame pacing and predictable memory use before adding expensive visual effects.
- Preserve compatibility with existing Godot projects wherever possible.

## Engineering rules

1. Never claim a performance improvement without a repeatable before/after benchmark.
2. Keep experimental work on dedicated branches; do not replace upstream engine systems without profiling evidence.
3. Prefer small, reviewable changes with tests and clear rollback paths.
4. Keep optional visual features scalable or disabled on low-end devices.
5. Do not introduce Rust into the core until a concrete subsystem benefits from it. Rust experiments should begin as optional GDExtensions.

## Roadmap

### Phase 0 — Baseline and build reliability
- Record the exact upstream revision and fork-specific changes.
- Verify the Android export/build configuration and supported ABIs.
- Establish a reproducible test scene and performance measurement procedure.
- Capture CPU, GPU, memory, frame-time, and thermal-throttling observations on target devices.

### Phase 1 — Android profiling
- Inspect renderer selection and mobile rendering defaults.
- Profile draw calls, shader compilation, texture memory, shadows, and scene traversal.
- Identify bottlenecks before changing rendering code.
- Define low/medium/high quality presets with explicit memory and GPU budgets.

### Phase 2 — Mobile runtime improvements
- Make only evidence-backed changes to rendering, resource loading, and runtime scheduling.
- Add regression tests for correctness and stability.
- Keep device-specific workarounds isolated and documented.

### Phase 3 — Developer tools
- Add project templates and a lightweight mobile performance overlay.
- Provide repeatable benchmark scenes and reports.
- Document Android export and profiling workflows.

### Phase 4 — Optional extensions
- Evaluate Rust GDExtensions for isolated systems such as procedural generation or specialized simulation.
- Keep the core engine buildable without Rust extensions.

## First milestone: Android baseline

Before optimizing, collect:
- Device model, Android version, GPU, and available RAM.
- Renderer and graphics API used by the exported build.
- Average FPS and frame-time percentiles in a fixed test scene.
- Peak memory use and behavior after several minutes of load.
- Build/export success for the primary Android ABI.

No optimization is accepted solely because it sounds faster. It must preserve correctness and improve measured results on a defined device.

## Current status

This document establishes the project direction only. No engine source code has been changed by this roadmap commit.
