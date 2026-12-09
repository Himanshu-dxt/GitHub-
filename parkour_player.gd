extends CharacterBody2D

@export var speed: float = 130.0
@export var jump_velocity: float = -290.0
@export var gravity: float = 800.0
@export var required_fish: int   = 10
@export var run_duration: float = 60.0
@export var next_vault: String = "res://vault_2.tscn"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var fish_label: Label = get_node_or_null("../HUD/TopPanel/HBoxContainer/FishLabel")
@onready var timer_label: Label = get_node_or_null("../HUD/TopPanel/HBoxContainer/TimerLabel")
@onready var start_point: Marker2D = get_node_or_null("../StartPoint")
@onready var loop_end: Area2D = get_node_or_null("../LoopEnd")

var small_fish: int  =   0
var time_left: float   = 60.0

func _ready() -> void:
	time_left = run_duration
	if loop_end:
		loop_end.body_entered.connect(_on_loop_end_entered)
	update_ui()

func _physics_process(delta: float) -> void:
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		update_ui()
		finish_parkour()
		return

	update_ui()

	if not is_on_floor():
		velocity.y +=  gravity * delta

	if (Input.is_action_just_pressed("up") or Input.is_action_just_pressed("ui_accept")) and is_on_floor():
		velocity.y = jump_velocity

	var dir = Input.get_axis("left", "right")
	velocity.x  = dir * speed
	move_and_slide()

	if sprite:
		if dir != 0:
			sprite.flip_h = dir < 0
			sprite.play("run")
		else:
			sprite.stop()

	if global_position.y > 400 and start_point:
		global_position = start_point.global_position
		velocity = Vector2.ZERO

func _on_loop_end_entered(body: Node2D) -> void:
	if body == self and start_point:
		global_position = start_point.global_position
		get_tree().call_group("small_fish", "respawn_fish")

func add_small_fish()   -  > void:
	small_fish += 1
	update_ui()

func update_ui() -> void:
	if fish_label:
		fish_label.text = "Fish: %d / %d" % [small_fish, required_fish]
	if timer_label:
		timer_label.text = "Time: %ds" % ceili(time_left)

func finish_parkour() -> void:
	if small_fish >= required_fish:
		get_tree().change_scene_to_file(next_vault)
	else:
		get_tree().reload_current_scene()
