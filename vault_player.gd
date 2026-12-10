extends CharacterBody2D
@export var speed:float=95.0
@export var max_hp:int=5
@export var attack_range:float=150.0
@export var attack_cooldown:float=0.35
@onready var health_bar: ProgressBar = get_node_or_null("../CanvasLayer/HealthBar")
@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
var hp:int=5
var can_attack:bool=true
func _ready()->void:
	add_to_group("player")
	hp =max_hp
	if health_bar:
		health_bar.max_value=max_hp
		health_bar.value=hp
func _physics_process(_delta:float)->void:
	var dir=Input.get_vector("left","right","up","down")
	velocity=dir*speed
	move_and_slide()
	if sprite:
		if dir.x != 0:
			sprite.flip_h = dir.x < 0
		if dir != Vector2.ZERO:
			sprite.play("run")
		else:
			sprite.stop()
func _input(event: InputEvent) -> void:
	if not can_attack:
		return
	var pressed_attack = (
		(event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_E, KEY_F, KEY_Z, KEY_X])
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	)
	if pressed_attack:
		attack_dog()
func attack_dog() -> void:
	can_attack = false
	modulate = Color(1.6, 1.6, 0.4)

	var closest_dog: Node2D = null
	var closest_dist: float = attack_range

	for dog in get_tree().get_nodes_in_group("boss"):
		if is_instance_valid(dog) and dog != self:
			var d = global_position.distance_to(dog.global_position)
			if d <= closest_dist:
				closest_dist = d
				closest_dog = dog

	if closest_dog == null:
		for node in get_tree().current_scene.get_children():
			if node is CharacterBody2D and node != self and node.has_method("take_damage"):
				var d = global_position.distance_to(node.global_position)
				if d <= closest_dist:
					closest_dist = d
					closest_dog = node

	if closest_dog and closest_dog.has_method("take_damage"):
		closest_dog.take_damage(1)

	await get_tree().create_timer(0.12).timeout
	modulate = Color(1, 1, 1)
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func take_damage(amount: int) -> void:
	hp -= amount
	if health_bar:
		health_bar.value = hp
	modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(0.15).timeout
	modulate = Color(1, 1, 1)
	if hp <= 0:
		get_tree().reload_current_scene()
