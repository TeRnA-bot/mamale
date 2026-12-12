extends Node2D
const PLAYER_SCENE: PackedScene = preload("res://entities/player.tscn")
var player: PlayerController
var status_label: Label
var charge_bar: ProgressBar

func _ready() -> void:
	_setup_input()
	_build_tower()
	player = PLAYER_SCENE.instantiate() as PlayerController
	player.position = Vector2(0, 30)
	add_child(player)
	_build_hud()
	player.charge_changed.connect(_on_charge_changed)
	player.state_changed.connect(_on_state_changed)

func _setup_input() -> void:
	_add_keys("move_left", [KEY_A, KEY_LEFT])
	_add_keys("move_right", [KEY_D, KEY_RIGHT])
	_add_keys("jump_charge", [KEY_SPACE])
	_add_keys("roll_dice", [KEY_SHIFT, KEY_P])
	for i in range(5):
		_add_keys("lock_die_%d" % (i + 1), [KEY_1 + i])

func _add_keys(action: String, keys: Array[int]) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for keycode in keys:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)

func _build_tower() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#121014")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	layer.add_child(bg)
	_add_platform(Vector2(0, 80), Vector2(1000, 48), Color("#5c2c24"))
	var ledges: Array[Vector2] = [
		Vector2(170, -70), Vector2(-110, -230), Vector2(150, -390),
		Vector2(-140, -550), Vector2(120, -710), Vector2(-130, -870),
		Vector2(140, -1030), Vector2(-120, -1190), Vector2(120, -1350)
	]
	var colors: Array[Color] = [Color("#71392d"), Color("#76503a"), Color("#6a3931"), Color("#5b4540"), Color("#73543c")]
	for i in range(ledges.size()):
		_add_platform(ledges[i], Vector2(230, 28), colors[mini(4, int(i / 2))])
	_add_platform(Vector2(-420, -660), Vector2(36, 1550), Color("#33252a"))
	_add_platform(Vector2(420, -660), Vector2(36, 1550), Color("#33252a"))

func _add_platform(at: Vector2, size: Vector2, tint: Color) -> void:
	var body := StaticBody2D.new()
	body.position = at
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-size.x / 2, -size.y / 2), Vector2(size.x / 2, -size.y / 2),
		Vector2(size.x / 2, size.y / 2), Vector2(-size.x / 2, size.y / 2)
	])
	visual.color = tint
	body.add_child(visual)
	add_child(body)

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(360, 105)
	canvas.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "ALCHEMIC TOWER • TEST FIZYKI"
	title.add_theme_color_override("font_color", Color("#f59e0b"))
	column.add_child(title)
	status_label = Label.new()
	status_label.text = "A/D: ruch • Spacja: ładuj i puść, aby skoczyć"
	column.add_child(status_label)
	charge_bar = ProgressBar.new()
	charge_bar.max_value = 1.0
	column.add_child(charge_bar)
	var note := Label.new()
	note.text = "Krok 1: sterowanie i fizyka skoku"
	column.add_child(note)

func _on_charge_changed(amount: float) -> void:
	charge_bar.value = amount

func _on_state_changed(new_state: GameEnums.PlayerState) -> void:
	var names: Array[String] = ["Bez ruchu", "Chód", "Ładowanie skoku", "W locie", "Odbicie od ściany", "Ogłuszenie po upadku", "Odrzut"]
	status_label.text = names[int(new_state)]
