extends Area2D

func _ready() -> void:
	add_to_group("small_fish")
	body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node2D) -> void:   
	if body.has_method("add_small_fish"):
		body.add_small_fish()
		visible = false
		set_deferred("monitoring", false)

func respawn_fish() -> void:
	visible = true
	monitoring  =   true
