extends Node3D

var player: Node3D
var camera: Camera3D
var opponents: Array[Node3D] = []
var opponent_speeds: Array[float] = [43.0, 47.0, 40.0, 49.0, 45.0]
var opponent_lanes: Array[float] = [-6.5, 6.5, -3.5, 3.5, 0.0]
var speed_label: Label
var position_label: Label
var steer_left: bool = false
var steer_right: bool = false
var accelerate: bool = false
var brake: bool = false
var race_finished: bool = false
var finish_label: Label
var speed: float = 0.0
const MAX_SPEED: float = 55.0
const ACCELERATION: float = 22.0
const BRAKING: float = 38.0
const ROAD_LIMIT: float = 10.0
const FINISH_LINE_Z: float = -590.0

func _ready() -> void:
    _build_track()
    _build_finish_line()
    _build_environment()
    _build_player()
    _build_opponents()
    _build_camera()
    _build_hud()

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    speed_label = Label.new()
    speed_label.position = Vector2(30.0, 30.0)
    speed_label.add_theme_font_size_override("font_size", 32)
    layer.add_child(speed_label)
    position_label = Label.new()
    position_label.position = Vector2(30.0, 75.0)
    position_label.add_theme_font_size_override("font_size", 28)
    layer.add_child(position_label)
    finish_label = Label.new()
    finish_label.position = Vector2(390.0, 250.0)
    finish_label.add_theme_font_size_override("font_size", 42)
    layer.add_child(finish_label)
    _make_control_button(layer, "LEFT", Vector2(30.0, 520.0), "left")
    _make_control_button(layer, "RIGHT", Vector2(155.0, 520.0), "right")
    _make_control_button(layer, "BRAKE", Vector2(690.0, 520.0), "brake")
    _make_control_button(layer, "GAS", Vector2(815.0, 520.0), "gas")

func _make_control_button(layer: CanvasLayer, text_value: String, pos: Vector2, control_name: String) -> void:
    var button := Button.new()
    button.text = text_value
    button.position = pos
    button.custom_minimum_size = Vector2(110.0, 75.0)
    button.add_theme_font_size_override("font_size", 24)
    button.button_down.connect(_set_control.bind(control_name, true))
    button.button_up.connect(_set_control.bind(control_name, false))
    layer.add_child(button)

func _set_control(control_name: String, pressed: bool) -> void:
    match control_name:
        "left":
            steer_left = pressed
        "right":
            steer_right = pressed
        "gas":
            accelerate = pressed
        "brake":
            brake = pressed

func _get_race_position() -> int:
    var position := 1
    for rival in opponents:
        if rival.position.z < player.position.z:
            position += 1
    return position

func _build_track() -> void:
    var road := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(24.0, 0.2, 620.0)
    road.mesh = mesh
    road.position = Vector3(0.0, 0.0, -300.0)
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.13, 0.15)
    road.material_override = material
    add_child(road)
    var line_material := StandardMaterial3D.new()
    line_material.albedo_color = Color(0.95, 0.9, 0.65)
    for z in range(-600, 1, 20):
        for x in [-4.0, 4.0]:
            var marking := MeshInstance3D.new()
            var marking_mesh := BoxMesh.new()
            marking_mesh.size = Vector3(0.12, 0.025, 8.0)
            marking.mesh = marking_mesh
            marking.position = Vector3(x, 0.12, float(z))
            marking.material_override = line_material
            add_child(marking)

func _build_finish_line() -> void:
    for i in range(12):
        var tile := MeshInstance3D.new()
        var tile_mesh := BoxMesh.new()
        tile_mesh.size = Vector3(2.0, 0.04, 2.0)
        tile.mesh = tile_mesh

        var tile_material := StandardMaterial3D.new()
        if i % 2 == 0:
            tile_material.albedo_color = Color(1.0, 1.0, 1.0)
        else:
            tile_material.albedo_color = Color(0.02, 0.02, 0.02)

        tile.material_override = tile_material
        tile.position = Vector3(-11.0 + float(i) * 2.0, 0.15, FINISH_LINE_Z)
        add_child(tile)

func _build_environment() -> void:
    var sunlight := DirectionalLight3D.new()
    sunlight.rotation_degrees = Vector3(-48.0, -25.0, 0.0)
    sunlight.light_energy = 1.2
    add_child(sunlight)


func _build_player() -> void:
    player = Node3D.new()
    player.position = Vector3(0.0, 0.8, 0.0)
    add_child(player)
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(2.0, 0.9, 4.0)
    body.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.85, 0.08, 0.04)
    body.material_override = material
    player.add_child(body)

func _build_opponents() -> void:
    var colors: Array[Color] = [
        Color(0.05, 0.35, 0.95),
        Color(0.95, 0.65, 0.05),
        Color(0.1, 0.75, 0.3),
        Color(0.65, 0.15, 0.85),
        Color(0.9, 0.9, 0.9)
    ]
    for i in range(5):
        var rival := Node3D.new()
        rival.position = Vector3(opponent_lanes[i], 0.8, -18.0 - float(i) * 17.0)
        add_child(rival)
        var body := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(2.0, 0.9, 4.0)
        body.mesh = mesh
        var material := StandardMaterial3D.new()
        material.albedo_color = colors[i]
        body.material_override = material
        rival.add_child(body)
        opponents.append(rival)

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0.0, 7.0, 12.0)
    add_child(camera)
    camera.look_at(Vector3(0.0, 0.0, -12.0), Vector3.UP)
    camera.current = true

func _process(delta: float) -> void:
    if race_finished:
        return
    var gas_pressed := accelerate or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
    var brake_pressed := brake or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
    var left_pressed := steer_left or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
    var right_pressed := steer_right or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)

    if gas_pressed:
        speed = minf(speed + ACCELERATION * delta, MAX_SPEED)
    elif brake_pressed:
        speed = maxf(speed - BRAKING * delta, 0.0)
    else:
        speed = move_toward(speed, 0.0, 5.0 * delta)

    if left_pressed:
        player.position.x -= 8.0 * delta
    if right_pressed:
        player.position.x += 8.0 * delta

    player.position.x = clampf(player.position.x, -ROAD_LIMIT, ROAD_LIMIT)
    player.position.z -= speed * delta

    for i in range(opponents.size()):
        opponents[i].position.z -= opponent_speeds[i] * delta

    speed_label.text = "SPEED: %d KM/H" % int(speed * 3.6)
    position_label.text = "POSITION: %d / 6" % _get_race_position()

    camera.position = player.position + Vector3(0.0, 7.0, 12.0)
    camera.look_at(player.position + Vector3(0.0, 0.0, -12.0), Vector3.UP)

    if player.position.z <= FINISH_LINE_Z:
        race_finished = true
        finish_label.text = "RACE FINISHED!\nPOSITION: %d / 6" % _get_race_position()
