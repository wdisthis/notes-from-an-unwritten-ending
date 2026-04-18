extends Node

signal stats_changed(stat_name, amount)
signal inventory_changed
signal flag_changed
signal chapter_completed(chapter_name)

var stats: Dictionary = {
	"STR": 10,
	"DEX": 10,
	"INT": 10,
	"CHA": 12
}

var last_stat_changes: Dictionary = {}
var completed_chapters: Array = []
var current_node: String = "start"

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
		last_stat_changes[stat_name] = amount
		stats_changed.emit(stat_name, amount)

func complete_chapter(chapter_name: String):
	if not completed_chapters.has(chapter_name):
		completed_chapters.append(chapter_name)
		chapter_completed.emit(chapter_name)
		save_game()

func save_game():
	var save_data = {
		"stats": stats,
		"inventory": inventory,
		"flags": flags,
		"completed_chapters": completed_chapters,
		"current_node": current_node,
		"characters_known": {}
	}
	for id in characters:
		save_data["characters_known"][id] = characters[id]["known"]
		
	var file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	if file:
		file.store_var(save_data)

func load_game():
	if not FileAccess.file_exists("user://savegame.save"):
		return false
		
	var file = FileAccess.open("user://savegame.save", FileAccess.READ)
	if not file:
		return false
		
	var save_data = file.get_var()
	
	stats = save_data["stats"]
	inventory = save_data["inventory"]
	flags = save_data["flags"]
	completed_chapters = save_data["completed_chapters"]
	current_node = save_data["current_node"]
	
	for id in save_data["characters_known"]:
		if characters.has(id):
			characters[id]["known"] = save_data["characters_known"][id]
			
	stats_changed.emit("", 0)
	inventory_changed.emit()
	return true
