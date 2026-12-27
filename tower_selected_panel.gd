extends PanelContainer

@export var accept_button : Button
@export var reroll_button : Button
@export var ban_button : Button
@export var rarity_label : Label
@export var name_label : Label
@export var gameplay_label : Label
@export var description_label : Label
@export var text_rect : TextureRect

var tower : Tower
var reroll_cost : int
var player_money : int
var rerolls_remaining : int
var ban_cost : int
var can_ban : bool

signal accepted(tower : Tower)
signal rerolled(cost : int)
signal banned(tower : Tower)

func init(t : Tower, rc : int, pm : int, rr : int, b : int, c : bool) -> void:
	tower = t
	reroll_cost = rc
	player_money = pm
	rerolls_remaining = rr
	ban_cost = b
	can_ban = c
	
	var rarity = tower.get_rarity()
	rarity_label.text = G.rarity_to_string(rarity).to_upper() + " TOWER"
	rarity_label.label_settings.font_color = G.rarity_to_colour(rarity)
	
	name_label.text = tower.get_tower_name()
	gameplay_label.text = tower.get_gameplay_description()
	description_label.text = "\"" + tower.get_tower_description() + "\""
	text_rect.texture = tower.get_portrait_texture()
	reroll_button.text = "Reroll - $" + str(reroll_cost) + " (" + str(rerolls_remaining) + " remaining)"
	ban_button.text = "Ban - $" + str(ban_cost)
	
	if rerolls_remaining <= 0 or player_money < reroll_cost:
		reroll_button.disabled = true
	
	text_rect.anim_completed.connect(_on_text_rect_anim_completed)
	
	text_rect.get_node("AnimationPlayer").play("enter")

func _on_accept_button_pressed() -> void:
	accepted.emit(tower)


func _on_reroll_button_pressed() -> void:
	if rerolls_remaining > 0:
		rerolled.emit(reroll_cost)

#Ban feature cut out
#func _on_ban_button_pressed() -> void:
#	if can_ban:
#		banned.emit(tower)
#	else:
#		ban_button.text = "Can't ban all towers of a rarity"

func _on_text_rect_anim_completed() -> void:
	AudioManager.set_music_low_pass_enabled(false)
	AudioManager.slot_machine_sfx.stop()
	AudioManager.selecteds[tower.get_rarity()].play()
