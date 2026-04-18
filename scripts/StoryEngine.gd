extends Node

signal story_updated(node_id, text, location, characters)
signal choices_updated(choices)

var current_node_id: String = ""

func load_node(node_id: String) -> void:
	var story_data = StoryData.get_story()
	if not story_data.has(node_id):
		push_error("Story node not found: " + node_id)
		return
		
	current_node_id = node_id
	GameState.current_node = node_id
	var node = story_data[node_id]
	
	# Process any immediate effects of entering this node
	if node.has("on_enter"):
		for effect in node["on_enter"]:
			_apply_effect(effect)
			
	var text = node.get("text", "")
	var location = node.get("location", "Unknown Location")
	var characters = node.get("characters", [])
	
	story_updated.emit(node_id, text, location, characters)
	
	# Evaluate choices
	var available_choices = []
	if node.has("choices"):
		for choice in node["choices"]:
			if _evaluate_conditions(choice.get("conditions", [])):
				available_choices.append(choice)
				
	choices_updated.emit(available_choices)

func make_choice(choice: Dictionary) -> void:
	if choice.has("effects"):
		for effect in choice["effects"]:
			_apply_effect(effect)
			
	if choice.has("next"):
		load_node(choice["next"])

func _evaluate_conditions(conditions: Array) -> bool:
	for cond in conditions:
		match cond.get("type"):
			"stat_min":
				if GameState.stats.get(cond["stat"], 0) < cond["value"]:
					return false
			"has_item":
				if not GameState.has_item(cond["item"]):
					return false
			"flag_equals":
				if GameState.get_flag(cond["flag"]) != cond["value"]:
					return false
	return true

func _apply_effect(effect: Dictionary) -> void:
	match effect.get("type"):
		"set_flag":
			GameState.set_flag(effect["flag"], effect["value"])
		"add_item":
			GameState.add_item(effect["item"])
		"remove_item":
			GameState.remove_item(effect["item"])
		"modify_stat":
			GameState.modify_stat(effect["stat"], effect["value"])
		"discover_character":
			GameState.set_character_known(effect["character"])
		"complete_chapter":
			GameState.complete_chapter(effect["name"])
