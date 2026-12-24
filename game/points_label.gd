extends Node3D

@onready var label := $mesh_instance as Label3D
@onready var player := $AnimationPlayer as AnimationPlayer

func show_points(_position: Vector3, value: String, color: Color):
	global_position = _position
	label.text = value
	label.modulate = color
	player.stop()
	player.play("hit")
