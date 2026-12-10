extends Area2D
@export_file("*.tscn") var next_scene_path: String = ""
var is_unlocked:bool=false
var is_opened:bool=false
func _ready()->void:
	add_to_group("loot_chest")
	body_entered.connect(_on_body_entered)
func unlock_chest() -> void:
	is_unlocked = true
	modulate = Color(1.3, 1.3, 0.7)
	for body in get_overlapping_bodies():
		_on_body_entered(body)
func _on_body_entered(body:Node2D)->void:
	if not body.is_in_group("player") or is_opened:
		return
	if get_tree().get_nodes_in_group("boss").is_empty():
		is_unlocked=true
	if not is_unlocked:
		print("Defeat all dogs first")
		return
	is_opened = true
	_give_fish_and_finish()
func _give_fish_and_finish() -> void:
	var canvas = get_node_or_null("../CanvasLayer")
	if canvas:
		for child in canvas.get_children():
			if child is Label and child.text.begins_with("Fish"):
				var count = int(child.text.replace("Fish:", "").strip_edges())
				child.text = "Fish: " + str(count + 1)

	var layer := CanvasLayer.new()
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.65)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)

	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.2))

	if next_scene_path != "":
		label.text = "FISH COLLECTED! NEXT LEVEL..."
		layer.add_child(label)
		get_tree().current_scene.add_child(layer)
		await get_tree().create_timer(1.5).timeout
		get_tree().change_scene_to_file(next_scene_path)
	else:
		label.text = "CAT WON! FISH CLAIMED!\nGAME OVER"
		layer.add_child(label)
		get_tree().current_scene.add_child(layer)
		get_tree().paused = true
