# Horizon FPS — Engine and Game Technical Plan

## Scope
This repository is a Godot 4.9.0 development fork. The target is an original competitive tactical first-person shooter, Android-first, with desktop builds later.

The reference is the competitive tactical-FPS genre: readable sightlines, responsive movement, consistent hit registration, round-based team play and low-latency multiplayer. This project does not use Counter-Strike assets, maps, branding or proprietary code. It is not a claim that this engine already matches Counter-Strike 2.

## Repository audit — confirmed
- SCons 4.4+ and Python 3.10+ are required by the root build script.
- Android uses Java/C++ JNI and Gradle.
- Android Gradle configuration lists ARM32, ARM64, x86 and x86_64; ARM64 is the selected default ABI.
- Android build code includes Swappy/frame-pacing integration checks.
- The engine has RenderingDevice/Vulkan support and a Mobile renderer path.
- Renderer code includes effects such as FSR, SMAA and VRS; support varies by GPU and driver.
- Threading is configurable. More threads do not automatically mean better frame times.

## Android performance strategy
1. Build an ARM64 release template first, separately from debug/profile builds.
2. Use Mobile renderer as the baseline and retain Compatibility as a fallback for devices with problematic Vulkan drivers.
3. Measure frame-time percentiles, not just average FPS.
4. Record CPU main-thread, render-thread and GPU time, memory use, temperature and thermal throttling.
5. Benchmark the same greybox scene, resolution, quality settings and thermal state before and after every change.
6. Profile shadow count/distance, overdraw, transparent materials, post-processing, visibility culling, physics, animation, resource loading and shader compilation.
7. Do not remove engine features or change global defaults without repeatable evidence.

## Tactical FPS architecture

### Gameplay
- First-person controller with acceleration, air control, crouch, jump and configurable movement states.
- Server-authoritative match state and player movement.
- Server-validated fire requests and hit results.
- Team and round state machines, buy phase, round timer, objective rules and match results.
- Spectator mode and reconnect handling.
- Separate touch HUD and control layout for Android.

### Networking
- Dedicated headless server.
- Server authority for movement validation, inventory, round state and hit results.
- Client prediction for local movement, interpolation for remote players and reconciliation after server corrections.
- Sequence numbers, bounded rewind history, packet validation and rate limits.
- Never trust client-reported damage or hit outcomes.
- Start with a 60 Hz simulation target. Test higher rates only after measuring server CPU and network load.

### Competitive integrity
- Server-side validation of important gameplay state.
- Reproducible match logs and optional replay/event recording.
- Basic abuse detection and movement limits.
- No client-only authority for competitive outcomes.

### Rendering and content
- Mobile renderer first on Android; Forward+ may be used on capable desktop hardware.
- Low-cost materials, static/baked lighting where appropriate, controlled shadow distance, LODs and visibility ranges.
- Low, Balanced and High visual presets.
- Avoid expensive screen-space effects in the competitive preset.
- Preserve player silhouette and map readability.

## Milestones
1. Foundation: starter project, input, greybox room and baseline profiling.
2. Movement: tune acceleration, crouch, camera and mobile controls.
3. Weapon framework: abstract fire requests, cooldown/state, server-confirmed hit events and feedback.
4. Networking: dedicated server, prediction, interpolation, reconciliation and lag-compensation tests.
5. Match loop: teams, rounds, objective, scoreboard and reconnect.
6. Performance: optimize measured bottlenecks on target Android devices.
7. Content: original maps, models, sound and UI.

## Current status
- Starter project added under HORIZON_FPS/.
- Greybox room and basic desktop first-person controller added.
- Minimal ray-query prototype emits a hit signal; it is not authoritative multiplayer combat.
- Android touch controls, networking, dedicated server, final weapon systems and benchmark scenes are not implemented.
- No engine C++ performance changes have been made because no reproducible Android benchmark or profiler trace is available. Changing renderer internals without that evidence would be guesswork.
