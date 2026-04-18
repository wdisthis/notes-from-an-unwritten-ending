extends Control

@onready var location_label = $MarginContainer/HBoxContainer/LeftPanel/MarginContainer/VBoxContainer/LocationLabel
@onready var characters_label = $MarginContainer/HBoxContainer/LeftPanel/MarginContainer/VBoxContainer/CharactersLabel
@onready var stats_container = $MarginContainer/HBoxContainer/LeftPanel/MarginContainer/VBoxContainer/StatsContainer
@onready var inventory_container = $MarginContainer/HBoxContainer/LeftPanel/MarginContainer/VBoxContainer/InventoryContainer
@onready var narrative_container = $MarginContainer/HBoxContainer/RightPanel/NarrativeScroll/NarrativeContainer
@onready var choices_container = $MarginContainer/HBoxContainer/RightPanel/ChoicesPanel/MarginContainer/ChoicesContainer
@onready var scroll_container = $MarginContainer/HBoxContainer/RightPanel/NarrativeScroll

var font_lora = SystemFont.new()
var font_inter = SystemFont.new()

func _ready():
	# Configure fonts
	font_lora.font_names = PackedStringArray(["Lora", "Times New Roman", "Serif"])
	font_inter.font_names = PackedStringArray(["Inter", "Arial", "sans-serif"])
	
	# Apply Inter to UI elements
	location_label.add_theme_font_override("normal_font", font_inter)
	location_label.add_theme_font_override("bold_font", font_inter)
	characters_label.add_theme_font_override("normal_font", font_inter)
	characters_label.add_theme_font_override("bold_font", font_inter)
	
	GameState.stats_changed.connect(_update_stats)
	GameState.inventory_changed.connect(_update_inventory)
	GameState.flag_changed.connect(_on_flag_changed)
	StoryEngine.story_updated.connect(_on_story_updated)
	StoryEngine.choices_updated.connect(_on_choices_updated)
	
	_update_stats()
	_update_inventory()
	
	# Start story
	StoryEngine.load_node("start")

func _on_flag_changed(key, _value):
	if key == "characters":
		# Trigger re-render of current story node characters if a name is discovered
		if not StoryEngine.current_node_id.is_empty():
			var node = StoryData.get_story()[StoryEngine.current_node_id]
			_update_characters_label(node.get("characters", []))

func _update_stats():
	for child in stats_container.get_children():
		child.queue_free()
		
	for stat_name in GameState.stats:
		var lbl = Label.new()
		lbl.text = stat_name + ": " + str(GameState.stats[stat_name])
		lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		lbl.add_theme_font_override("font", font_inter)
		stats_container.add_child(lbl)

func _update_inventory():
	for child in inventory_container.get_children():
		child.queue_free()
		
	if GameState.inventory.is_empty():
		var lbl = Label.new()
		lbl.text = "Kosong"
		lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		lbl.add_theme_font_override("font", font_inter)
		inventory_container.add_child(lbl)
	else:
		for item in GameState.inventory:
			var lbl = Label.new()
			lbl.text = "- " + item
			lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
			lbl.add_theme_font_override("font", font_inter)
			inventory_container.add_child(lbl)

func _update_characters_label(characters: Array):
	if characters.is_empty():
		characters_label.text = "Tidak ada orang lain."
	else:
		var char_names = []
		for c_id in characters:
			var display_name = GameState.get_character_display(c_id)
			char_names.append(display_name)
		characters_label.text = "Terlibat:\n" + ", ".join(char_names)

func _on_story_updated(_node_id, text, location, characters):
	location_label.text = "Lokasi:\n" + location
	_update_characters_label(characters)
		
	_clear_choices()
	
	var rtf = RichTextLabel.new()
	rtf.bbcode_enabled = true
	rtf.text = text
	rtf.fit_content = true
	rtf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	# Apply Lora font to Narrative
	rtf.add_theme_font_override("normal_font", font_lora)
	rtf.add_theme_font_override("bold_font", font_lora)
	rtf.add_theme_font_size_override("normal_font_size", 18)
	rtf.add_theme_font_size_override("bold_font_size", 18)
	
	narrative_container.add_child(rtf)
	
	# Typewriter effect
	rtf.visible_ratio = 0.0
	var tween = create_tween()
	var duration = max(0.5, text.length() / 40.0)
	tween.tween_property(rtf, "visible_ratio", 1.0, duration)
	
	# Keep scrolling while tweening
	var scroll_tween = create_tween()
	scroll_tween.tween_method(func(_v): _scroll_to_bottom(), 0.0, 1.0, duration)

func _scroll_to_bottom():
	var v_scrollbar = scroll_container.get_v_scroll_bar()
	scroll_container.scroll_vertical = v_scrollbar.max_value

func _on_choices_updated(choices):
	for child in choices_container.get_children():
		child.queue_free()
		
	for choice in choices:
		var btn = Button.new()
		btn.text = choice["text"]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_override("font", font_inter)
		
		# Visual marker for item/stat specific choices
		if choice.has("conditions"):
			btn.modulate = Color(0.6, 1.0, 0.6) # Subtle green hint
			
		btn.pressed.connect(func(): _on_choice_made(choice, btn))
		choices_container.add_child(btn)

func _clear_choices():
	for child in choices_container.get_children():
		child.queue_free()

func _on_choice_made(choice, selected_btn):
	# Disable all buttons
	for btn in choices_container.get_children():
		btn.disabled = true
		if btn != selected_btn:
			var tw = create_tween()
			tw.tween_property(btn, "modulate:a", 0.0, 0.3)
	
	# Small pause before continuing
	var t = get_tree().create_timer(0.8)
	await t.timeout
	
	_clear_choices()
	
	# Add a visual separator in narrative history
	var sep = HSeparator.new()
	narrative_container.add_child(sep)
	
	StoryEngine.make_choice(choice)
