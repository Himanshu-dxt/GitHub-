extends CharacterBody2D
@export var speed: float=42.0
@export var detect_range:float=200.0
@export  var attack_range:float=38.0   
@export var stop_distance:float=26.0
@export var max_hp:int=3
@export  var bite_cooldown: float=1.2
var gravity:float=ProjectSettings.get_setting("physics/2d/default_gravity")   
@onready var sprite:Sprite2D=get_node_or_null("Sprite2D")
@onready var hp_bar:ProgressBar=get_node_or_null("DogHealthBar")
var hp:int=3
var can_bite:bool=true
var anim_timer:float=0.0
func _ready()->void:
	add_to_group("boss")
	hp=max_hp
	if hp_bar:
		hp_bar.max_value=max_hp
		hp_bar.value   =  hp
func _physics_process(delta:float)->void:
	if not is_on_floor():
		velocity.y+=gravity * delta

	var player =get_node_or_null("../Player")
	if not player:
		return

	var dist=global_position.distance_to(player.global_position)
	if dist<=detect_range:
		if dist>stop_distance:
			var dir=(player.global_position  -  global_position).normalized()
			velocity.x=dir.x * speed
			if sprite:
				sprite.flip_h=dir.x<0
		else:
			velocity.x=0.0

		if dist<=attack_range and can_bite:
			bite_player(player)
	else:
		velocity.x=0.0

	move_and_slide()

	if sprite and sprite.hframes > 1:
		anim_timer+=delta
		if anim_timer >= 0.12:
			anim_timer=0.0
			sprite.frame=(sprite.frame + 1)  % sprite.hframes

func bite_player(player:Node2D)->void:
	can_bite = false   
	if player.has_method("take_damage"):
		player.take_damage(1)
	await get_tree().create_timer(bite_cooldown).timeout
	can_bite  = true

func take_damage(amount: int)   -> void:
	hp -= amount
	if hp_bar:
		hp_bar.value   = hp
	modulate = Color(12, 0.5, 0.4)
	await get_tree().create_timer(0.15).timeout
	modulate = Color(1, 1, 1)
	if hp<=0:
		get_tree().call_group("loot_chest", "unlock_chest")
		queue_free()
