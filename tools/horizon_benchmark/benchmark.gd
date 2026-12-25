extends Node3D

const GRID_SIZE := 20
const SPACING := 2.2
const SAMPLE_INTERVAL := 0.5

var use_multimesh := false
var sample_elapsed := 0.0
var sample_count := 0
var fps_sum := 0.0
var frame_ms_sum := 0.0
var status_label: Label
var mode_button: Button
var benchmark_root: Node3D

func _ready() -> void:
	_setup_camera()
	_setup_light()
	_setup_ui()
	_build_scene()

func _process(delta: float) -> void:
	var fps := Engine.get_frames_per_second()
	var frame_ms := delta * 1000.0
	status_label.text = "HORIZON ENGINE | ANDROID BASELINE\nMode: %s\nFPS: %d   Frame: %.2f ms\nObjects: %d   Renderer: %s\nCSV: user://horizon_benchmark.csv" % [
		"MultiMesh (1 draw)" if use_multimesh else "Individual Meshes",
		fps, frame_ms, GRID_SIZE * GRID_SIZE,
		RenderingServer.get_current_rendering_method()
	]
	sample_elapsed += delta
	if sample_elapsed >= SAMPLE_INTERVAL:
		sample_elapsed = 0.0
		sample_count += 1
		fps_sum += fps
		frame_ms_sum += frame_ms

func _setup_camera() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(0, 17, 27)
	camera.rotation_degrees = Vector3(-32, 0, 0)
	camera.current = true
	add_child(camera)

func _setup_light() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	add_child(light)

func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(390, 190)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	status_label = Label.new()
	status_label.text = "Starting benchmark..."
	status_label.add_theme_font_size_override("font_size", 18)
	box.add_child(status_label)
	mode_button = Button.new()
	mode_button.text = "Switch to MultiMesh"
	mode_button.pressed.connect(_toggle_mode)
	box.add_child(mode_button)
	var export_button := Button.new()
	export_button.text = "Export CSV results"
	export_button.pressed.connect(_export_csv)
	box.add_child(export_button)

func _build_scene() -> void:
	if is_instance_valid(benchmark_root):
		benchmark_root.queue_free()
	benchmark_root = Node3D.new()
	benchmark_root.name = "BenchmarkGeometry"
	add_child(benchmark_root)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.2, 1.2, 1.2)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.55, 0.82)
	material.roughness = 0.78
	mesh.material = material
	if use_multimesh:
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		multi.instance_count = GRID_SIZE * GRID_SIZE
		var index := 0
		for z in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				var transform := Transform3D(Basis.IDENTITY, Vector3(
					(x - GRID_SIZE / 2.0) * SPACING, 0,
					(z - GRID_SIZE / 2.0) * SPACING
				))
				multi.set_instance_transform(index, transform)
				index += 1
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = multi
		benchmark_root.add_child(instance)
	else:
		for z in range(GRID_SIZE):
			for x in range(GRID_SIZE):
				var instance := MeshInstance3D.new()
				instance.mesh = mesh
				instance.position = Vector3(
					(x - GRID_SIZE / 2.0) * SPACING, 0,
					(z - GRID_SIZE / 2.0) * SPACING
				)
				benchmark_root.add_child(instance)

func _toggle_mode() -> void:
	use_multimesh = not use_multimesh
	mode_button.text = "Switch to Individual Meshes" if use_multimesh else "Switch to MultiMesh"
	_build_scene()
	_reset_samples()

func _reset_samples() -> void:
	sample_count = 0
	fps_sum = 0.0
	frame_ms_sum = 0.0

func _export_csv() -> void:
	var path := "user://horizon_benchmark.csv"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		status_label.text += "\nCSV export failed: %s" % error_string(FileAccess.get_open_error())
		return
	file.store_line("mode,samples,average_fps,average_frame_ms,objects")
	var average_fps := fps_sum / maxf(1.0, float(sample_count))
	var average_ms := frame_ms_sum / maxf(1.0, float(sample_count))
	file.store_line("%s,%d,%.2f,%.2f,%d" % [
		"multimesh" if use_multimesh else "individual",
		sample_count, average_fps, average_ms, GRID_SIZE * GRID_SIZE
	])
	file.close()
	status_label.text += "\nSaved: %s" % ProjectSettings.globalize_path(path)
