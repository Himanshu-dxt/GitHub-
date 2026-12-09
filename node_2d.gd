extends Node2D
@onready var fish_label: Label = $CanvasLayer/FishLabel
var fish_count: int = 0
func _ready() -> void:
	update_fish_ui()
func add_fish(amount: int = 1) -> void:
		fish_count +=  amount
		update_fish_ui()
func update_fish_ui() -> void:
	if fish_label:
				fish_label.text = "Fish: "+str(fish_count)
