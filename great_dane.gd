extends CharacterBody2D
@export var speed:float=52.0
@export var detect_range:float=300.0
@export var attack_range:float=85.0
@export var stop_distance:float=50.0
@export var max_hp:int=3
@export var bite_cooldown:float=1.2
@onready var anim_sprite:AnimatableBody2D=get_node_or_null("AnimatedSprite2D")
@onready var static_sprite: Sprite2D = get_node_or_null("Sprite2D")
@onready var hp_bar: ProgressBar=get_node_or_null("DogHealthBar")
var hp:int=3
var can_bite:bool=true
func _ready()->void:
	add_to_group("boss")
	collision_layer=2
	collision_mask=1
	hp = max_hp
	hp_bar.max_value=max_hp
	hp_bar.value=hp
func _physics_process(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		return

	var dist = global_position.distance_to(player.global_position)
	if dist<= detect_range:
		if dist>stop_distance:
			var dir=(player.global_position - global_position).normalized()
			if anim_sprite:
				anim_sprite.flip_h=dir.x<0
				if anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("run"):
					anim_sprite.play("run")
				elif static_sprite:
					static_sprite.flip_h=dir.x<0
					move_and_slide()
				else:
					velocity = Vector2.ZERO
					if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_franes.has_animation("idle"):
						anim_sprite.play("idle")
					if dist<=attack_range and can_bite:
						bite_player(player)
					else:
						velocity = Vector2.ZERO
						if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle"):
							anim_sprite.play("idle")
func bite_player(player:Node2D)->void:
	can_bite=false
	if player.has_method("take_damage"):
		player.take_damage(1)
	await get_tree().create_timer(bite_cooldown).timeout
	can_bite=true
func take_damage(amount: int) -> void:
	hp -= amount
	print(name, " took damage! HP left: ", hp)
	if hp_bar:
		hp_bar.value = hp
	modulate = Color(2.5, 0.2, 0.2)
	await get_tree().create_timer(0.18).timeout
	modulate = Color.WHITE
	if hp <= 0:
		remove_from_group("boss")
		if get_tree().get_nodes_in_group("boss").is_empty():
			get_tree().call_group("loot_chest", "unlock_chest")
		queue_free()
