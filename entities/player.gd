class_name PlayerController
extends CharacterBody2D

signal charge_changed(amount: float)
signal state_changed(new_state: GameEnums.PlayerState)
signal landed(fall_distance: float)

@export var walk_speed: float = 210.0
@export var gravity: float = 1450.0
@export var min_jump_velocity: float = -320.0
@export var max_jump_velocity: float = -760.0
@export var steam_jump_velocity: float = -1150.0
@export var charge_max_time: float = 0.7
@export var wall_bounce_factor: float = 0.65
@export var floor_height_px: float = 160.0

var state: GameEnums.PlayerState = GameEnums.PlayerState.IDLE
var charge_time: float = 0.0
var jump_start_y: float = 0.0
var splat_timer: float = 0.0
var steam_jump_ready: bool = false
var facing: float = 1.0

func _ready() -> void:
	floor_snap_length = 8.0

func _physics_process(delta: float) -> void:
	if state == GameEnums.PlayerState.FALL_SPLAT:
		splat_timer -= delta
		velocity = Vector2.ZERO
		if splat_timer <= 0.0:
			_set_state(GameEnums.PlayerState.IDLE)
		return

	if is_on_floor():
		if state in [GameEnums.PlayerState.AIRBORNE, GameEnums.PlayerState.WALL_BOUNCE, GameEnums.PlayerState.KNOCKBACK]:
			var fall_distance: float = maxf(0.0, global_position.y - jump_start_y)
			landed.emit(fall_distance)
			if fall_distance > floor_height_px * 2.0:
				splat_timer = 0.6
				_set_state(GameEnums.PlayerState.FALL_SPLAT)
				return
		if state != GameEnums.PlayerState.CHARGING_JUMP:
			var axis: float = Input.get_axis("move_left", "move_right")
			velocity.x = axis * walk_speed
			if not is_zero_approx(axis):
				facing = signf(axis)
				_set_state(GameEnums.PlayerState.WALKING)
			else:
				_set_state(GameEnums.PlayerState.IDLE)

		if Input.is_action_just_pressed("jump_charge"):
			charge_time = 0.0
			_set_state(GameEnums.PlayerState.CHARGING_JUMP)
		if state == GameEnums.PlayerState.CHARGING_JUMP:
			charge_time = minf(charge_time + delta, charge_max_time)
			charge_changed.emit(charge_time / charge_max_time)
			if Input.is_action_just_released("jump_charge"):
				_launch_jump()
	else:
		velocity.y += gravity * delta
		# Kierunek poziomy jest zablokowany w powietrzu.
		if velocity.y < 0.0:
			velocity.x = move_toward(velocity.x, 0.0, 30.0 * delta)

	move_and_slide()

	if not is_on_floor() and is_on_wall() and state == GameEnums.PlayerState.AIRBORNE:
		var collision: KinematicCollision2D = get_last_slide_collision()
		if collision != null and absf(collision.get_normal().x) > 0.7:
			velocity.x = -velocity.x * wall_bounce_factor
			facing = signf(velocity.x)
			_set_state(GameEnums.PlayerState.WALL_BOUNCE)
	elif state == GameEnums.PlayerState.WALL_BOUNCE and not is_on_wall():
		_set_state(GameEnums.PlayerState.AIRBORNE)

func _launch_jump() -> void:
	var ratio: float = clampf(charge_time / charge_max_time, 0.0, 1.0)
	var jump_velocity: float = lerpf(min_jump_velocity, max_jump_velocity, ratio)
	if steam_jump_ready:
		jump_velocity = steam_jump_velocity
		steam_jump_ready = false
	velocity = Vector2(facing * walk_speed * 1.15, jump_velocity)
	jump_start_y = global_position.y
	charge_time = 0.0
	charge_changed.emit(0.0)
	_set_state(GameEnums.PlayerState.AIRBORNE)

func grant_steam_jump() -> void:
	steam_jump_ready = true

func apply_skull_knockback(strength: float = 520.0) -> void:
	charge_time = 0.0
	velocity = Vector2(-facing * strength * 0.55, strength)
	_set_state(GameEnums.PlayerState.KNOCKBACK)

func _set_state(next_state: GameEnums.PlayerState) -> void:
	if state == next_state:
		return
	state = next_state
	state_changed.emit(state)
	queue_redraw()

func _draw() -> void:
	var tint: Color = Color("#d6b27a")
	if state == GameEnums.PlayerState.CHARGING_JUMP:
		tint = Color("#f59e0b")
	elif state == GameEnums.PlayerState.FALL_SPLAT:
		tint = Color("#64748b")
	draw_rect(Rect2(-12, -32, 24, 32), tint)
	draw_circle(Vector2(0, -39), 10, Color("#e8c99a"))
	draw_rect(Rect2(-8, -43, 3, 3), Color("#201a18"))
	draw_rect(Rect2(3, -43, 3, 3), Color("#201a18"))
