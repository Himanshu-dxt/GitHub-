extends CharacterBody2D

@export var speed: float = 52.0
@export var detect_range: float = 300.0
@export var attack_range: float = 85.0
@export var stop_distance: float = 45.0
@export var hits_to_defeat: int = 3
@export var bite_cooldown: float = 1.2
@export var end_game_on_clear: bool = true

@onready var anim_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var static_sprite: Sprite2D = get_node_or_null("Sprite2D")

var hp: int = 3
var can_bite: bool = true

func _ready() -> void:
	add_to_group("boss")
	collision_layer = 2
	collision_mask = 1
	hp = hits_to_defeat

func _physics_process(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		return

	var dist = global_position.distance_to(player.global_position)
	if dist <= detect_range:
		if dist > stop_distance:
			var dir = (player.global_position - global_position).normalized()
			velocity = dir * speed
			if anim_sprite:
				anim_sprite.flip_h = dir.x < 0
				if anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("run"):
					anim_sprite.play("run")
			elif static_sprite:
				static_sprite.flip_h = dir.x < 0
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle"):
				anim_sprite.play("idle")

		if dist <= attack_range and can_bite:
			bite_player(player)
	else:
		velocity = Vector2.ZERO
		if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle"):
			anim_sprite.play("idle")

func bite_player(player: Node2D) -> void:
	can_bite = false
	if player.has_method("take_damage"):
		player.take_damage(1)
	await get_tree().create_timer(bite_cooldown).timeout
	can_bite = true

func take_damage(amount: int) -> void:
	if hp <= 0:
		return
	hp -= amount
	print(name, " took damage! HP left: ", hp)
	modulate = Color(2.5, 0.2, 0.2)
	await get_tree().create_timer(0.18).timeout
	if is_instance_valid(self):
		modulate = Color.WHITE
	if hp <= 0:
		remove_from_group("boss")
		if get_tree().get_nodes_in_group("boss").is_empty():
			_award_fish_to_cat()
			get_tree().call_group("loot_chest", "unlock_chest")
			if end_game_on_clear:
				_show_game_over_screen()
		queue_free()

func _award_fish_to_cat() -> void:
	if not get_tree().current_scene:
		return
	for node in get_tree().current_scene.find_children("*", "Label", true, false):
		if node is Label and node.text.begins_with("Fish"):
			var count := int(node.text.replace("Fish:", "").strip_edges())
			node.text = "Fish: " + str(count + 1)

func _show_game_over_screen() -> void:
	var viewport_size := get_viewport().get_visible_rect().size

	var layer := CanvasLayer.new()
	layer.layer = 100
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().current_scene.add_child(layer)

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.72)
	bg.position = Vector2.ZERO
	bg.size = viewport_size
	layer.add_child(bg)

	var center := CenterContainer.new()
	center.position = Vector2.ZERO
	center.size = viewport_size
	layer.add_child(center)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.1, 0.18, 0.95)
	style.border_color = Color(1.0, 0.85, 0.2)
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)

	var fish_wrap := CenterContainer.new()
	vbox.add_child(fish_wrap)

	var fish_holder := Control.new()
	fish_holder.custom_minimum_size = Vector2(120, 44)
	fish_wrap.add_child(fish_holder)

	var fish_body := Polygon2D.new()
	fish_body.color = Color(1.0, 0.65, 0.15)
	fish_body.polygon = PackedVector2Array([
		Vector2(22, 22), Vector2(44, 8), Vector2(74, 10),
		Vector2(88, 22), Vector2(74, 34), Vector2(44, 36)
	])
	fish_holder.add_child(fish_body)

	var fish_tail := Polygon2D.new()
	fish_tail.color = Color(1.0, 0.45, 0.1)
	fish_tail.polygon = PackedVector2Array([
		Vector2(85, 22), Vector2(106, 10), Vector2(106, 34)
	])
	fish_holder.add_child(fish_tail)

	var fish_eye := Polygon2D.new()
	fish_eye.color = Color(0.1, 0.1, 0.1)
	fish_eye.polygon = PackedVector2Array([
		Vector2(36, 17), Vector2(41, 17), Vector2(41, 22), Vector2(36, 22)
	])
	fish_holder.add_child(fish_eye)

	var title := Label.new()
	title.text = "YOU WON!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.2))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "THE CAT GOT ITS FISH FROM THE DOG!\nGAME IS OVER"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 22)
	subtitle.add_theme_color_override("font_color", Color(0.85, 0.97, 1.0))
	vbox.add_child(subtitle)

	var restart_btn := Button.new()
	restart_btn.text = "Play Again"
	restart_btn.add_theme_font_size_override("font_size", 20)
	restart_btn.pressed.connect(func():
		get_tree().paused = false
		get_tree().reload_current_scene()
	)
	vbox.add_child(restart_btn)

	get_tree().paused = true
