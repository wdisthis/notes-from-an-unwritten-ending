extends Node

signal stats_changed
signal inventory_changed
signal flag_changed

var stats: Dictionary = {
	"STR": 10,
	"DEX": 10,
	"INT": 10,
	"CHA": 12 # High enough for diplomacy option
}

# Player starts with some gold for testing
var inventory: Array = ["Kantung Emas"]
var max_inventory_slots: int = 5

var flags: Dictionary = {}

var characters: Dictionary = {
	"penjaga": {"alias": "Pria Berjubah", "name": "Garret si Penjaga", "known": false}
}

func get_character_display(id: String) -> String:
	if characters.has(id):
		if characters[id]["known"]:
			return characters[id]["name"]
		else:
			return characters[id]["alias"]
	return id

func set_character_known(id: String, is_known: bool = true):
	if characters.has(id):
		characters[id]["known"] = is_known
		flag_changed.emit("characters", id)

func set_flag(key: String, value: Variant) -> void:
	flags[key] = value
	flag_changed.emit(key, value)

func get_flag(key: String, default_value: Variant = false) -> Variant:
	return flags.get(key, default_value)

func has_item(item_id: String) -> bool:
	return inventory.has(item_id)

func add_item(item_id: String) -> bool:
	if inventory.size() < max_inventory_slots:
		inventory.append(item_id)
		inventory_changed.emit()
		return true
	return false

func remove_item(item_id: String) -> void:
	if inventory.has(item_id):
		inventory.erase(item_id)
		inventory_changed.emit()

func modify_stat(stat_name: String, amount: int) -> void:
	if stats.has(stat_name):
		stats[stat_name] += amount
		stats_changed.emit()
