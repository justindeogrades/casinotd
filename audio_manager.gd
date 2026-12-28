extends Node

var current_song : AudioStreamPlayer = null

@export_category("Hits")
@export var hit_sfx : AudioStreamPlayer
@export var crit_sfx : AudioStreamPlayer
@export var doublecrit_sfx : AudioStreamPlayer
@export var triplecrit_sfx : AudioStreamPlayer
@export var multicrit_sfx : AudioStreamPlayer
@export_category("Selecteds")
@export var common_selected_sfx : AudioStreamPlayer
@export var uncommon_selected_sfx : AudioStreamPlayer
@export var rare_selected_sfx : AudioStreamPlayer
@export var legendary_selected_sfx : AudioStreamPlayer
@export_category("Cards")
@export var card_deal_sfx : AudioStreamPlayer
@export var card_hover_sfx : AudioStreamPlayer
@export var card_sparkle_sfx : AudioStreamPlayer
@export_category("Buttons")
@export var button_hover_sfx : AudioStreamPlayer
@export var button_pressed_sfx : AudioStreamPlayer
@export_category("Projectiles")
@export var shoot_a_sfx : AudioStreamPlayer
@export var shoot_b_sfx : AudioStreamPlayer
@export var explosion_a_sfx : AudioStreamPlayer
@export var explosion_b_sfx : AudioStreamPlayer
@export var explosion_c_sfx : AudioStreamPlayer
@export var cob_cannon_projectile_explosion_sfx : AudioStreamPlayer
@export_category("Tower Placement")
@export var tower_placement_success_sfx : AudioStreamPlayer
@export var tower_placement_failure_sfx : AudioStreamPlayer
@export_category("Money")
@export var money_gain_a_sfx : AudioStreamPlayer
@export var money_gain_b_sfx : AudioStreamPlayer
@export var money_gain_c_sfx : AudioStreamPlayer
@export var money_gain_d_sfx : AudioStreamPlayer
@export var money_spend_a_sfx : AudioStreamPlayer
@export var money_spend_b_sfx : AudioStreamPlayer
@export_category("Songs")
@export var spin_spin_spin_music : AudioStreamPlayer
@export var i_need_to_gamble_music : AudioStreamPlayer
@export_category("Other")
@export var slot_machine_sfx : AudioStreamPlayer
@export var wave_clear_sfx : AudioStreamPlayer

@onready var hits : Array[AudioStreamPlayer] = [hit_sfx, crit_sfx, doublecrit_sfx, triplecrit_sfx, multicrit_sfx]
@onready var selecteds : Array[AudioStreamPlayer] = [common_selected_sfx, uncommon_selected_sfx, rare_selected_sfx, legendary_selected_sfx]
@onready var shoots : Array[AudioStreamPlayer] = [shoot_a_sfx, shoot_b_sfx]
@onready var explosions : Array[AudioStreamPlayer] = [explosion_a_sfx, explosion_b_sfx, explosion_c_sfx]
@onready var money_gains : Array[AudioStreamPlayer] = [money_gain_a_sfx, money_gain_b_sfx, money_gain_c_sfx, money_gain_d_sfx]
@onready var money_spends : Array[AudioStreamPlayer] = [money_spend_a_sfx, money_spend_b_sfx]

func play_sound_with_random_pitch(sound : AudioStreamPlayer, range : float) -> void:
	var pitch_offset = randf_range(-range, range)
	
	sound.pitch_scale = 1 + pitch_offset
	sound.play()

func play_random_sound_from_list(list : Array[AudioStreamPlayer]):
	var index = randi_range(0, list.size() - 1)
	list[index].play()

func change_song_to(next_song : AudioStreamPlayer) -> void:
	if current_song != null:
		current_song.stop()
	current_song = next_song
	current_song.volume_db = -6
	current_song.play()

func fade_song_out() -> void:
	if current_song == null:
		push_error("No song playing!")
		return
	
	var tween = get_tree().create_tween()
	tween.tween_property(current_song, "volume_linear", 0, 2)

func set_music_low_pass_enabled(enabled : bool) -> void:
	var music_bus_index = AudioServer.get_bus_index("Music")
	var effect = AudioServer.get_bus_effect(music_bus_index, 0)
	AudioServer.set_bus_effect_enabled(music_bus_index, 0, enabled)
