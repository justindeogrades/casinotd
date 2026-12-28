extends Node

@export_category("HUD")
@export var gui_manager : Control
@export var damage_indicator_placer : Node
@export_category("Stats")
@export var max_lives : int = 1
@export_category("Actions")
@export var tower_placer : Node
@export var wave_manager : Node
@export_category("Headstart changes")
@export var headstart_waves_skipped : int = 4
#Approximately 75 enemies in the first 4 waves, each with expected $6 drop
@export var headstart_money_bonus : int = 450

var side_panel : PanelContainer
var tower_data_container : VBoxContainer

var money : int = 50
var lives : int = max_lives
var total_money_earned : int = 0

var tower_cost : int = 40
var tower_cost_mult : float = 1.15
#Does nothing rn, rerolls are handled by the gui manager, delegate rerolls to the player object later
var reroll_cost_mult : float = 0.4
var max_rerolls : int

var placed_towers : Array[Tower]

var selected_tower : Tower = null

signal game_over

func _ready() -> void:
	wave_manager.wave_ended.connect(_on_wave_ended)
	
	side_panel = gui_manager.get_child(0)
	side_panel.update_requested.connect(_on_side_panel_update_requested)
	tower_data_container = side_panel.tower_data_container
	tower_data_container.set_enabled(false)
	
	gui_manager.tower_selected.connect(_on_gui_manager_tower_selected)
	gui_manager.next_wave_pressed.connect(_on_next_wave_pressed)
	gui_manager.game_over_confirmed.connect(_on_game_over_confirmed)
	
	update_side_panel()
	tower_placer.tower_created.connect(_on_tower_created)
	tower_placer.tower_placed.connect(_on_tower_placed)
	
	if Settings.get_headstart_enabled():
		apply_headstart()

#func _process(delta : float) -> void:
	#if Input.is_action_just_released("place_tower"):
		#var new_tower = tower_placer.place_tower(get_viewport().get_mouse_position())
		##new_tower.mousebox/$CollisionShape2D.mouse_entered.connect(_on_tower_mouse_entered)
		##new_tower.mousebox/$CollisionShape2D.mouse_exited.connect(_on_tower_mouse_exited)
		#if new_tower != null:
			#new_tower.clicked.connect(_on_tower_clicked)
			#placed_towers.append(new_tower)

func _unhandled_input(event: InputEvent) -> void:
	#if Input.is_action_just_released("place_tower") and not is_any_tower_mouseovered() and selected_tower != null:
		#deselect_tower(selected_tower)
	if Input.is_action_just_pressed("place_tower") and not is_tower_mouseovered(selected_tower) and selected_tower != null:
		deselect_tower(selected_tower)
	
	if OS.is_debug_build():
		if Input.is_action_just_pressed("cheat_tower_1"):
			tower_placer.create_temp_tower(load("res://towers/scenes/photocopier.tscn").instantiate( ))
		if Input.is_action_just_pressed("cheat_tower_2"):
			tower_placer.create_temp_tower(load("res://towers/scenes/cob_cannon.tscn").instantiate( ))
		if Input.is_action_just_pressed("cheat_tower_3"):
			tower_placer.create_temp_tower(load("res://towers/scenes/fishbowl.tscn").instantiate( ))
		
		if Input.is_action_just_pressed("cheat_money"):
			update_money(50000)
		if Input.is_action_just_pressed("cheat_wave"):
			wave_manager.wave_at += 1

func update_side_panel() -> void:
	side_panel.update_all(money, get_wave_at(), tower_cost, compute_reroll_cost(), compute_max_rerolls(), wave_manager.is_wave_active())

func apply_headstart() -> void:
	wave_manager.set_wave_at(headstart_waves_skipped)
	update_money(headstart_money_bonus)

func spend_money(amount : int) -> bool:
	if money >= amount:
		update_money(amount * -1)
		return true
	return false

func update_money(amount : int) -> void:
	var sound_index : int
	var sound_array : Array
	if amount >= 0:
		sound_array = AudioManager.money_gains
	else:
		sound_array = AudioManager.money_spends
	sound_index = randi_range(0, sound_array.size() - 1)
	sound_array[sound_index].play()
	
	money += amount
	
	if amount > 0:
		total_money_earned += amount
	
	side_panel.add_money_feed_label(amount)
	update_side_panel()

#Redundant
#func update_money_label() -> void:
	#side_panel.money_label.text = "Money: " + str(money)

func update_lives(amount : int) -> void:
	lives += amount
	update_side_panel()
	
	if lives <= 0:
		gui_manager.init_game_over(false, get_wave_at(), get_total_damage_dealt(), total_money_earned, get_mvp_tower())

#Redundant
#func update_lives_label() -> void:
	#side_panel.lives_label.text = "Lives: " + str(lives)

#Currently the selected tower will be displayed over other towers
func select_tower(tower : Tower) -> void:
	if selected_tower != null:
		deselect_tower(selected_tower)
	
	selected_tower = tower
	
	#side_panel.set_tower_data_container_visible(true)
	tower_data_container.set_enabled(true)
	tower.set_range_indicator_visibility(true)
	side_panel.tower_data_container.update_with_new_tower(tower)
	
	tower.set_z_index(G.SELECTED_TOWER_Z)
func deselect_tower(tower : Tower) -> void:
	selected_tower = null
	
	#side_panel.set_tower_data_container_visible(false)
	tower_data_container.set_enabled(false)
	tower.set_range_indicator_visibility(false)
	
	tower.set_z_index(G.TOWER_Z)

func compute_reroll_cost() -> int:
	return tower_cost * reroll_cost_mult
func compute_max_rerolls() -> int:
	return placed_towers.size()

func get_total_damage_dealt() -> int:
	var total : int = 0
	
	for t in placed_towers:
		total += t.total_damage_dealt
	
	return total

func get_wave_at() -> int:
	return wave_manager.wave_at

func get_mvp_tower() -> Tower:
	if not placed_towers.is_empty():
		var mvp : Tower = placed_towers[0]
		
		for t in placed_towers:
			if t.total_damage_dealt > mvp.total_damage_dealt:
				mvp = t
		
		return mvp
	else:
		return null

func _on_tower_clicked(tower : Tower) -> void:
	select_tower(tower)
	#call_deferred("select_tower", tower)

func _on_gui_manager_tower_selected(tower : Tower) -> void:
	#Old model
	#tower_cost = tower_cost ** tower_cost_mult
	#New model
	tower_cost = tower_cost ** 1.1 + 50 * (placed_towers.size() + 1)
	update_side_panel()
	tower_placer.create_temp_tower(tower)

func _on_side_panel_update_requested() -> void:
	update_side_panel()

func _on_tower_created(new_tower : Tower) -> void:
	new_tower.clicked.connect(_on_tower_clicked)
	new_tower.damage_dealt.connect(_on_tower_damage_dealt)
	
	#side_panel.tower_data_container.set_enabled(true)
	#side_panel.tower_data_container.update_with_new_tower(new_tower)
	select_tower(new_tower)
	
	placed_towers.append(new_tower)
	#gui_manager.hide_side_panel()
	side_panel.set_all_buttons_disabled(true)
	get_tree().paused = true

func _on_tower_placed(new_tower : Tower) -> void:
	#gui_manager.show_side_panel()
	side_panel.set_all_buttons_disabled(false)
	get_tree().paused = false
	
	select_tower(new_tower)

func _on_tower_damage_dealt(amount : int, crit_level : int, pos : Vector2) -> void:
	damage_indicator_placer.create_damage_indicator(amount, crit_level, pos)

func _on_next_wave_pressed() -> void:
	wave_manager.start_next_wave()
	update_side_panel()

func _on_wave_ended(all_waves_ended : bool) -> void:
	if all_waves_ended:
		gui_manager.init_game_over(true, get_wave_at(), get_total_damage_dealt(), total_money_earned, get_mvp_tower())
	else:
		gui_manager.wave_clear_indicator.start()
		
		#Update side panel gets called from getting money anyway
		update_side_panel()
		
		for t in placed_towers:
			#FIND A BETTER WAY TO DO THIS AT SOME POINT
			if t.tower_name == "Counterfeit Machine":
				update_money(100 + t.get_money_to_print())
				t.anim_player.play("print")
			
			t.reset_damage_dealt_this_round()

func _on_game_over_confirmed(win : bool) -> void:
	get_tree().paused = false
	game_over.emit(win)

func is_tower_mouseovered(tower : Tower) -> bool:
	if tower != null:
		return tower.mouseovered
	return false
func is_any_tower_mouseovered() -> bool:
	for tower_at in placed_towers:
		if tower_at.mouseovered:
			return true
	return false

#func get_mouseovered_tower() -> Tower:
	#for tower_at in placed_towers:
		#if tower_at.mouseovered:
			#return tower_at
	#return null
