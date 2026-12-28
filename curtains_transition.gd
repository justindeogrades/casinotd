extends Control

@export var anim_player : AnimationPlayer

func _ready():
	z_index = G.TRANSITION_Z
	anim_player.play("curtains_open")
