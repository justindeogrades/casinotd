extends Control

@export var level_label : Label
@export var name_label : Label
@export var shot_type_label : Label
@export var total_damage_label : Label
@export var best_damage_label : Label
@export var priority_label : Label
@export var attribute_names_label : Label
@export var attribute_data_label : Label
@export var prio_forward_button : Button
@export var prio_back_button : Button
@export var upgrade_button : Button
@export var reroll_label : Label

var tower : Tower = null
var player : Node

@onready var buttons : Array[Button] = [prio_forward_button, prio_back_button, upgrade_button]

signal upgrade_tower

#func _ready() -> void:
	#update_priority_label()

func _process(delta: float) -> void:
	update()

func update() -> void:
	if tower != null:
		total_damage_label.set_effective_value(tower.total_damage_dealt)

func update_with_new_tower(new_tower : Tower) -> void:
	#Setting tower's range visibility has been delegated to the Player object
	#if tower != null:
		#tower.set_range_indicator_visibility(false)
	tower = new_tower
	#tower.set_range_indicator_visibility(true)
	
	level_label.text = "Level " + str(tower.level)
	name_label.text = tower.tower_name
	shot_type_label.text = "Shot type: " + G.shot_type_to_string(tower.shot_type)
	total_damage_label.set_effective_value(tower.total_damage_dealt)
	total_damage_label.fix_displayed_value()
	reroll_label.text = "Reroll cost - $" + str(int(tower.upgrade_cost * 0.2)) + " (max " + str(tower.level) + ")"
	
	var format_attribute_names_string = "%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s"
	attribute_names_label.text = format_attribute_names_string % [
	"Damage:",
	"Attack speed:",
	"Range:",
	"Crit chance:",
	"Crit multiplier:",
	"Projectile speed:",
	"Projectile count:",
	"Pierce:"
	]
	
	var format_attribute_data_string = "%.f\n%.f\n%.f\n%.1f%%\n%.1fx\n%.f\n%.f\n%.f"
	attribute_data_label.text = format_attribute_data_string % [
		tower.attribute[G.att.DAMAGE],
		tower.attribute[G.att.ATTACK_SPEED],
		tower.attribute[G.att.RANGE],
		tower.attribute[G.att.CRIT_CHANCE],
		tower.attribute[G.att.CRIT_MULT],
		tower.attribute[G.att.PROJ_SPEED],
		tower.attribute[G.att.PROJ_COUNT],
		tower.attribute[G.att.PIERCE]
	]
	
	update_upgrade_button()
	
	update_priority_label()

func update_upgrade_button() -> void:
	if tower != null:
		upgrade_button.text = "Upgrade - $" + str(tower.upgrade_cost)
		
		if tower.upgrade_cost <= player.money:
			upgrade_button.disabled = false
		else:
			upgrade_button.disabled = true

func update_priority_label() -> void:
	var prio = tower.get_target_priority()
	priority_label.text = target_priority_to_string(prio)

func target_priority_to_string(prio : int) -> String:
	match prio:
		G.prio.FIRST:
			return "First"
		G.prio.LAST:
			return "Last"
		G.prio.CLOSE:
			return "Close"
		_:
			push_error("Invalid target priority!")
			return ""

func _on_upgrade_button_pressed() -> void:
	upgrade_tower.emit(tower)


func _on_prio_back_pressed() -> void:
	var new_prio = posmod(tower.get_target_priority() - 1, G.prio.size())
	tower.set_target_priority(new_prio)
	update_priority_label()

func _on_prio_forward_pressed() -> void:
	var new_prio = posmod(tower.get_target_priority() + 1, G.prio.size())
	tower.set_target_priority(new_prio)
	update_priority_label()

func set_enabled(show : bool) -> void:
	modulate = Color(1, 1, 1, show)
	
	for i in buttons:
		i.disabled = not(show)
