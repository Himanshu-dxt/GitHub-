extends  Node
var player: AudioStreamPlayer
func _ready()->void:
	player=AudioStreamPlayer.new()
	player.stream=load("res://assets/bg_music.ogg")
	player.volume_db = -8.0
	player.process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(player)
	player.play()
func _input(event:InputEvent)-> void:
	if player and not player.playing and (event is InputEventKey or event is InputEventMouseButton):
		player.play()
