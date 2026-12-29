extends Node

@export var anim_players : Array[AnimationPlayer]
@export var anim_names : Array[String]

func _ready() -> void:
	for i in anim_players.size():
		anim_players[i].play(anim_names[i])
