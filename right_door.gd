extends Area2D

@export var next_scene: String = "res://parkour_1.tscn"
var is_unlocked: bool   =   false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
func unlock() -> void:
	is_unlocked = true
	modulate =  Color(0.4, 1.0, 0.4)
	
func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and is_unlocked:
		get_tree().change_scene_to_file(next_scene)
