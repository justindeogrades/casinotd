extends Node
class_name G

const PROJECTILE_Z = 1
const MOB_Z = [2, 3, 4, 5]
const TOWER_Z = 6
const SELECTED_TOWER_Z = 7
const TOWER_GHOST_Z = 8
const SIDE_PANEL_Z = 9
const SYMBOL_Z = 10
const TRANSITION_Z = 10
const SPLASH_TEXT_Z = 11

enum rarity {
	COMMON,
	UNCOMMON,
	RARE,
	LEGENDARY
}

	#"Damage:",
	#"Attack speed:",
	#"Range:",
	#"Crit chance:",
	#"Crit multiplier:",
	#"Projectile speed:",
	#"Projectile count:",
	#"Pierce:"
enum att {
	DAMAGE,
	ATTACK_SPEED,
	RANGE,
	CRIT_CHANCE,
	CRIT_MULT,
	PROJ_SPEED,
	PROJ_COUNT,
	PIERCE
}

enum face {
	JACK,
	QUEEN,
	KING,
	ACE
}

enum prio {
	FIRST,
	LAST,
	CLOSE
}

enum type {
	VOLLEY,
	FAN,
	SURROUND
}

static func face_to_letter(f : int) -> String:
	match f:
		face.JACK:
			return "J"
		face.QUEEN:
			return "Q"
		face.KING:
			return "K"
		face.ACE:
			return "A"
		_:
			push_error("Attempting to convert invalid face to letter!")
			return " "

static func rarity_to_colour(r : int) -> Color:
	match r:
		rarity.COMMON:
			return Color.from_rgba8(90, 197, 79)
			#return Color.from_rgba8(90, 255, 79, 255)
		rarity.UNCOMMON:
			return Color.from_rgba8(12, 241, 255)
			#return Color.from_rgba8(12, 241, 255)
		rarity.RARE:
			return Color.from_rgba8(196, 36, 48)
			#return Color.from_rgba8(255, 36, 48, 255)
		rarity.LEGENDARY:
			return Color.from_rgba8(255, 200, 37, 255)
			#return Color.from_rgba8(255, 255, 37, 255)
		_:
			push_error("Attempting to convert invalid rarity to colour!")
			return Color.WHITE

static func rarity_to_string(r : int) -> String:
	match r:
		rarity.COMMON:
			return "Common"
		rarity.UNCOMMON:
			return "Uncommon"
		rarity.RARE:
			return "Rare"
		rarity.LEGENDARY:
			return "Legendary"
		_:
			push_error("Attempting to convert invalid rarity to colour!")
			return " "

static func shot_type_to_string(t : int) -> String:
	match t:
		type.VOLLEY:
			return "Volley"
		type.FAN:
			return "Fan"
		type.SURROUND:
			return "Surround"
		_:
			push_error("Attempting to convert invalid shot type to string!")
			return " "
