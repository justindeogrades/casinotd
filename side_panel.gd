extends PanelContainer

@export var money_label : Label
@export var wave_label : Label
@export var best_wave_label : Label
@export var money_feed_container : VBoxContainer
@export var money_feed_resource : Resource
@export var tower_data_container : VBoxContainer
@export var buy_button : Button
@export var reroll_label : Label
@export var next_wave_button : Button

var player : Node
var buttons : Array[Button]

var max_waves : int

var money_gain_col : Color = Color.from_rgba8(51, 152, 75)
var money_loss_col : Color = Color.from_rgba8(196, 36, 48)

const MAX_MONEY_FEED_LABELS = 4

signal update_requested

func _ready() -> void:
	z_index = G.SIDE_PANEL_Z
	
	player = get_parent().get_parent()
	tower_data_container.player = player
	
	max_waves = player.wave_manager.waves.size()
	
	best_wave_label.text = "Best: " + str(SaveManager.load_file()["best_waves_survived"])
	
	init_buttons_array()
	
	update_requested.emit()

func init_buttons_array() -> void:
	buttons.append(buy_button)
	buttons.append(next_wave_button)
	buttons.append(tower_data_container.prio_forward_button)
	buttons.append(tower_data_container.prio_back_button)
	buttons.append(tower_data_container.upgrade_button)

func add_money_feed_label(amount : int) -> void:
	var money_feed_instance = money_feed_resource.instantiate()
	#money_feed_instance.init(amount)
	
	var sign_char : String
	
	if amount >= 0:
		sign_char = "+"
		#label_settings.font_color = positive_col
		money_feed_instance.set("theme_override_colors/font_color", money_gain_col)
	else:
		sign_char = ""
		#label_settings.font_color = negative_col
		money_feed_instance.set("theme_override_colors/font_color", money_loss_col)
	
	money_feed_instance.text = sign_char + str(amount)
	
	money_feed_container.add_child(money_feed_instance)
	money_feed_container.move_child(money_feed_instance, 0)
	
	
	
	if money_feed_container.get_child_count() > MAX_MONEY_FEED_LABELS:
		money_feed_container.get_child(MAX_MONEY_FEED_LABELS).queue_free()

#ONLY to be called from the player
func update_all(money : int, wave_at : int, tower_cost : int, reroll_cost : int, max_rerolls : int, wave_active : bool):
	money_label.set_effective_value(money)
	wave_label.text = "Waves cleared: " + str(wave_at) + " / " + str(max_waves)
	reroll_label.text = "Reroll cost - $" + str(reroll_cost) + " (max " + str(max_rerolls) + ")"
	
	update_buy_button(money, tower_cost)
	tower_data_container.update_upgrade_button()
	next_wave_button.disabled = wave_active

func set_all_buttons_disabled(d : bool) -> void:
	for i in buttons:
		i.disabled = d
	
	if not d:
		update_requested.emit()

func update_buy_button(money : int, tower_cost : int) -> void:
	buy_button.text = "Buy tower - $" + str(tower_cost)
	
	if tower_cost <= money:
		buy_button.disabled = false
	else:
		buy_button.disabled = true

#Replaced by function in the tower data container
#func set_tower_data_container_visible(vis : bool) -> void:
	#tower_data_container.visible = vis
