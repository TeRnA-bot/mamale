extends Control

const DIE_STONE := 0
const DIE_GOLD := 1
const DIE_FIRE := 2
const FLOOR_MAX := 20
const ROLL_TIME := 1.5

var dice: Array[Dictionary] = []
var player_floor := 1
var lava := 0.0
var pocket_gold := 0
var vault_gold := 0
var rolling := false
var roll_left := 0.0
var freeze_left := 0.0
var balcony_left := 0.0
var message := "Rzuć kośćmi i uciekaj przed lawą!"
var can_climb := false
var jump_power := 1
var run_over := false
var rng := RandomNumberGenerator.new()

var title_label: Label
var floor_label: Label
var lava_label: Label
var gold_label: Label
var message_label: Label
var dice_row: HBoxContainer
var roll_button: Button
var climb_button: Button
var freeze_button: Button
var restart_button: Button
var tower_bar: ProgressBar

func _ready() -> void:
	rng.randomize()
	_build_ui()
	_new_run()

func _process(delta: float) -> void:
	if run_over:
		return
	var dt := minf(delta, 0.1)
	if freeze_left > 0.0:
		freeze_left = maxf(0.0, freeze_left - dt)
	elif balcony_left > 0.0:
		balcony_left = maxf(0.0, balcony_left - dt)
		lava += _lava_speed() * 0.2 * dt
	else:
		lava += _lava_speed() * dt
	if rolling:
		roll_left -= dt
		_update_dice_visuals(true)
		if roll_left <= 0.0:
			_finish_roll()
	if lava >= float(player_floor) - 0.15:
		_game_over("Lawa dosięgła wspinacza!")
	_update_hud()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#120f1d")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 14)
	root.add_theme_constant_override("margin_left", 28)
	root.add_theme_constant_override("margin_right", 28)
	root.add_theme_constant_override("margin_top", 22)
	root.add_theme_constant_override("margin_bottom", 22)
	add_child(root)
	title_label = Label.new()
	title_label.text = "PŁONĄCA WIEŻA CHCIWOŚCI"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 30)
	title_label.add_theme_color_override("font_color", Color("#ffb347"))
	root.add_child(title_label)
	var stats := HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(stats)
	floor_label = _label("PIĘTRO 1 / 20", 20)
	lava_label = _label("LAWA 0.00", 20)
	gold_label = _label("KIESZEŃ 0  •  SKARBIEC 0", 20)
	stats.add_child(floor_label)
	stats.add_child(lava_label)
	stats.add_child(gold_label)
	tower_bar = ProgressBar.new()
	tower_bar.max_value = 20
	tower_bar.value = 1
	tower_bar.custom_minimum_size = Vector2(0, 18)
	root.add_child(tower_bar)
	message_label = _label(message, 18)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(message_label)
	var tower_caption := _label("TWOJE KOŚCI", 16)
	tower_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(tower_caption)
	dice_row = HBoxContainer.new()
	dice_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dice_row.add_theme_constant_override("separation", 12)
	root.add_child(dice_row)
	var help := _label("Kliknij kość lub użyj 1–5, aby ją zablokować. Spacja: przerzut • W: wspinaczka • Q: zamrożenie lawy", 13)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(help)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	root.add_child(actions)
	roll_button = _button("SPACJA  •  PRZERZUĆ", "#d97706")
	roll_button.pressed.connect(_start_roll)
	actions.add_child(roll_button)
	climb_button = _button("W  •  WSPINAJ SIĘ", "#15803d")
	climb_button.pressed.connect(_climb)
	actions.add_child(climb_button)
	freeze_button = _button("Q  •  AZOT (60 zł)", "#0369a1")
	freeze_button.pressed.connect(_use_nitrogen)
	actions.add_child(freeze_button)
	restart_button = _button("NOWA GRA", "#7c3aed")
	restart_button.pressed.connect(_new_run)
	actions.add_child(restart_button)
	var shop_text := _label("SKLEP (między podejściami): Szybsze dłonie 100 zł  •  Azot 60 zł  •  Azbestowe buty 150 zł", 14)
	shop_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(shop_text)
	var shop := HBoxContainer.new()
	shop.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(shop)
	var fast := _button("SZYBSZE DŁONIE", "#854d0e")
	fast.pressed.connect(func(): _buy_upgrade("fast"))
	shop.add_child(fast)
	var nitrogen := _button("DOKUP AZOT", "#075985")
	nitrogen.pressed.connect(func(): _buy_upgrade("nitrogen"))
	shop.add_child(nitrogen)
	var boots := _button("AZBESTOWE BUTY", "#7f1d1d")
	boots.pressed.connect(func(): _buy_upgrade("boots"))
	shop.add_child(boots)

func _label(text_value: String, size: int) -> Label:
	var item := Label.new()
	item.text = text_value
	item.add_theme_font_size_override("font_size", size)
	item.add_theme_color_override("font_color", Color("#f8fafc"))
	return item

func _button(caption: String, color_value: String) -> Button:
	var item := Button.new()
	item.text = caption
	item.custom_minimum_size = Vector2(170, 52)
	item.add_theme_font_size_override("font_size", 14)
	item.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color_value)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	item.add_theme_stylebox_override("normal", style)
	return item

func _new_run() -> void:
	player_floor = 1
	lava = 0.0
	pocket_gold = 0
	rolling = false
	run_over = false
	freeze_left = 0.0
	balcony_left = 0.0
	can_climb = false
	jump_power = 1
	dice.clear()
	for i in range(5):
		var kind := DIE_STONE
		if i == 3:
			kind = DIE_GOLD
		elif i == 4:
			kind = DIE_FIRE
		dice.append({"type": kind, "value": 1, "locked": false, "special": ""})
	_roll_all_initial()
	message = "Wieża czeka. Rzuć kośćmi!"
	_update_dice_visuals(false)
	_update_hud()

func _roll_all_initial() -> void:
	for die in dice:
		_roll_die(die)

func _roll_die(die: Dictionary) -> void:
	die["special"] = ""
	match int(die["type"]):
		DIE_STONE:
			die["value"] = rng.randi_range(1, 6)
		DIE_GOLD:
			var face := rng.randi_range(0, 5)
			if face == 0:
				die["special"] = "GOLD"
			elif face == 1:
				die["special"] = "DOUBLE"
			elif face == 2:
				die["special"] = "SKULL"
			else:
				die["value"] = face + 1
		DIE_FIRE:
			var face := rng.randi_range(0, 5)
			if face == 0:
				die["special"] = "JUMP2"
			elif face == 1:
				die["special"] = "JUMP3"
			elif face == 2:
				die["special"] = "FREEZE"
			else:
				die["special"] = "SKULL"

func _start_roll() -> void:
	if run_over or rolling:
		return
	var unlocked := false
	for die in dice:
		if not bool(die["locked"]):
			unlocked = true
			_roll_die(die)
	if not unlocked:
		message = "Wszystkie kości są zablokowane — odblokuj przynajmniej jedną."
		return
	rolling = true
	roll_left = ROLL_TIME
	can_climb = false
	message = "Kości wirują... lawa nie czeka!"
	_update_dice_visuals(true)
	_update_hud()

func _finish_roll() -> void:
	rolling = false
	var skulls := 0
	var total := 0
	var gold := 0
	var multiplier := 1
	var special_jump := 1
	var freeze := false
	var numbers: Array[int] = []
	for die in dice:
		var special: String = die["special"]
		if special == "SKULL":
			skulls += 1
		elif special == "GOLD":
			gold += int(15 * (1.0 + 0.1 * player_floor))
		elif special == "DOUBLE":
			multiplier *= 2
		elif special == "JUMP2":
			special_jump = maxi(special_jump, 2)
		elif special == "JUMP3":
			special_jump = 3
		elif special == "FREEZE":
			freeze = true
		else:
			var value := int(die["value"])
			total += value
			numbers.append(value)
	if skulls >= 3:
		player_floor = maxi(1, player_floor - 5)
		message = "PRZEPAŚĆ! 3+ czaszki — spadasz o 5 pięter."
		_check_fall()
		return
	if skulls == 2:
		player_floor = maxi(1, player_floor - 2)
		message = "POŚLIZG! Dwie czaszki — spadasz o 2 piętra."
		_check_fall()
		return
	if freeze:
		freeze_left += 5.0
	var condition := _condition_met(total, numbers)
	can_climb = condition or special_jump > 1
	jump_power = special_jump
	if can_climb:
		pocket_gold += (10 + player_floor * 2 + gold) * multiplier
		message = "WARUNEK SPEŁNIONY! Wciśnij W, aby skoczyć o %d piętro(a)." % jump_power
	else:
		message = "Brak układu. Zablokuj kości i spróbuj ponownie."
	for die in dice:
		die["locked"] = false
	_update_dice_visuals(false)
	_update_hud()

func _condition_met(total: int, numbers: Array[int]) -> bool:
	var counts := {}
	for n in numbers:
		counts[n] = int(counts.get(n, 0)) + 1
	var pairs := 0
	var triples := false
	var four := false
	for count in counts.values():
		if int(count) >= 2:
			pairs += 1
		if int(count) >= 3:
			triples = true
		if int(count) >= 4:
			four = true
	if player_floor <= 5:
		return total >= (12 if player_floor == 5 else 10) or pairs >= 1 or numbers.has(5) or numbers.has(6)
	if player_floor <= 10:
		return total >= (16 if player_floor == 10 else 14) or triples or pairs >= 2
	if player_floor <= 15:
		return total >= (18 if player_floor == 15 else 16) or triples or _has_straight(numbers, 4)
	return total >= (20 if player_floor == 20 else 18) or four or _has_straight(numbers, 5) or triples

func _has_straight(numbers: Array[int], length: int) -> bool:
	var unique := {}
	for n in numbers:
		unique[n] = true
	var run := 0
	var previous := 0
	for n in range(1, 7):
		if unique.has(n) and (previous == 0 or n == previous + 1):
			run += 1
		elif unique.has(n):
			run = 1
		else:
			run = 0
		if run >= length:
			return true
		previous = n
	return false

func _climb() -> void:
	if run_over or rolling or not can_climb:
		return
	player_floor = mini(FLOOR_MAX, player_floor + jump_power)
	pocket_gold += 0
	can_climb = false
	for die in dice:
		die["locked"] = false
	if player_floor >= FLOOR_MAX:
		vault_gold += pocket_gold + 250
		pocket_gold = 0
		_game_over("SZCZYT! Zwycięstwo — złoto zabezpieczone.", false)
		return
	if player_floor in [5, 10, 15]:
		balcony_left = 3.0
		message = "BALKON %d! Lawa zwalnia. Zsyp: zabezpiecz ładunek złota." % player_floor
		# Balcony stash is automatic in this compact playable build.
		vault_gold += pocket_gold
		pocket_gold = 0
	else:
		message = "Wskakujesz na piętro %d. Nie trać czasu!" % player_floor
	_update_dice_visuals(false)
	_update_hud()

func _use_nitrogen() -> void:
	if run_over or vault_gold < 0:
		return
	if pocket_gold < 60:
		message = "Potrzebujesz 60 złota w kieszeni na ciekły azot."
		return
	pocket_gold -= 60
	freeze_left += 8.0
	message = "CIEKŁY AZOT! Lawa zamrożona na 8 sekund."
	_update_hud()

func _buy_upgrade(which: String) -> void:
	if not run_over:
		message = "Ulepszenia kupujesz po zakończeniu podejścia."
		return
	var cost := 100 if which == "fast" else (150 if which == "boots" else 60)
	if vault_gold < cost:
		message = "Za mało złota w skarbcu."
		return
	vault_gold -= cost
	message = "Zakupiono ulepszenie: " + which
	_update_hud()

func _check_fall() -> void:
	if lava >= float(player_floor) - 0.15:
		_game_over("Upadek prosto w lawę!")
	else:
		can_climb = false
		for die in dice:
			die["locked"] = false
		_update_dice_visuals(false)
		_update_hud()

func _game_over(reason: String, lost: bool = true) -> void:
	run_over = true
	rolling = false
	if lost:
		pocket_gold = 0
	message = reason + (" Kieszonkowe złoto przepadło." if lost else "")
	_update_hud()

func _lava_speed() -> float:
	var f := maxi(player_floor, int(lava))
	if f <= 5:
		return 1.0 / 12.0
	if f <= 10:
		return 1.0 / 10.5
	if f <= 15:
		return 1.0 / 8.5
	return 1.0 / 7.0

func _toggle_die(index: int) -> void:
	if rolling or run_over or index < 0 or index >= dice.size():
		return
	dice[index]["locked"] = not bool(dice[index]["locked"])
	_update_dice_visuals(false)

func _update_dice_visuals(animated: bool) -> void:
	if not is_instance_valid(dice_row):
		return
	for child in dice_row.get_children():
		child.queue_free()
	for i in range(dice.size()):
		var die: Dictionary = dice[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(125, 125)
		b.add_theme_font_size_override("font_size", 23)
		var kind := int(die["type"])
		var symbol := str(die["value"])
		match str(die["special"]):
			"GOLD": symbol = "ZŁOTO\n+15"
			"DOUBLE": symbol = "ZŁOTO\nx2"
			"SKULL": symbol = "☠"
			"JUMP2": symbol = "SKOK\n+2"
			"JUMP3": symbol = "SKOK\n+3"
			"FREEZE": symbol = "LÓD\n5s"
		var prefix: String = ["KAMIENNA", "ZŁOTA", "OGNISTA"][kind]
		b.text = "%s\n%s\n[%d]" % [prefix, symbol, i + 1]
		var color := Color("#64748b") if kind == DIE_STONE else (Color("#b7791f") if kind == DIE_GOLD else Color("#991b1b"))
		if bool(die["locked"]):
			color = Color("#0f766e")
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(12)
		b.add_theme_stylebox_override("normal", style)
		b.add_theme_stylebox_override("hover", style)
		b.disabled = rolling or run_over
		b.pressed.connect(_toggle_die.bind(i))
		dice_row.add_child(b)

func _update_hud() -> void:
	if not is_instance_valid(floor_label):
		return
	floor_label.text = "PIĘTRO %d / 20" % player_floor
	lava_label.text = "LAWA %.2f%s" % [lava, "  ❄" if freeze_left > 0.0 else ""]
	gold_label.text = "KIESZEŃ %d  •  SKARBIEC %d" % [pocket_gold, vault_gold]
	message_label.text = message
	tower_bar.value = player_floor
	roll_button.disabled = rolling or run_over
	climb_button.disabled = rolling or run_over or not can_climb
	freeze_button.disabled = rolling or run_over or pocket_gold < 60
	if run_over:
		restart_button.text = "NOWE PODEJŚCIE"
	else:
		restart_button.text = "RESTART"

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: _start_roll()
			KEY_W: _climb()
			KEY_Q: _use_nitrogen()
			KEY_R: _new_run()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				_toggle_die(event.keycode - KEY_1)
