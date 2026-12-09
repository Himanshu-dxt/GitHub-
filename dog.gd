extends CharacterBody2D
@export var speed:float=48.0
@export var detect_range:float=240.0
@export var attack_range:float=42.0
@export var stop_distance:float=28.0
@export var max_hp:int=3
@export var bite_cooldown:float=1.2
var gravity: float=ProjectSettings.get_setting("physics/2d/defauly_gravity")
@onready var anim_sprite: AnimatableBody2D = get_node_or_null("AnimatedSprite2D")
@onready var static_sprite:Sprite2D=get_node_or_null("Sprite2D")
@onready var hp_bar: ProgressBar = get_node_or_null("DogHealthBar")
var hp:int=3
var can_bite: bool=true
func _ready()->void:
	add_to_group("boss")
	hp=max_hp
	if hp_bar:
		hp_bar.max_value=max_hp
		hp_bar.value=hp
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	var player = get_node_or_null("../Player")
	if not player:
		move_and_slide()
		return

	var dist = global_position.distance_to(player.global_position)
	if dist <= detect_range:
		var dx = player.global_position.x - global_position.x
		if abs(dx) > stop_distance:
			var dir_x = sign(dx)
			velocity.x = dir_x * speed
			if anim_sprite:
				anim_sprite.flip_h = dir_x < 0
				if anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("run"):
					anim_sprite.play("run")
			elif static_sprite:
				static_sprite.flip_h = dir_x < 0
		else:
			velocity.x = 0.0

		if dist <= attack_range and can_bite:
			bite_player(player)
	else:
		velocity.x = 0.0
		if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle"):
			anim_sprite.play("idle")

	move_and_slide()
func bite_player(player: Node2D)->void:
	can_bite=false
	if player.has_method("take_damage"):
		player.take_damage(1)
	await get_tree().create_timer(bite_cooldown).timeout
	can_bite = true
func take_damage(amount:int)->void:
	hp -= amount
	if hp_bar:
		hp_bar.value=hp
	modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(0.15).timeout
	modulate = Color.WHITE
	if hp<=0:
		if get_tree().get_nodes_in_group("boss").size()<=1:
			get_tree().call_group("loot_chest","unlock_chest")
			queue_free()
