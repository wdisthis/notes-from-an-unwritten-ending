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
var _pending_choices = []
var _current_tween: Tween
var _chapters_container: VBoxContainer

func _ready():
	# Configure fonts
	font_lora.font_names = PackedStringArray(["EB Garamond", "Lora", "Georgia", "Times New Roman", "Serif"])
	font_inter.font_names = PackedStringArray(["EB Garamond", "Lora", "Georgia", "Times New Roman", "Serif"])
	
	# Apply Inter to UI elements
	location_label.add_theme_font_override("normal_font", font_inter)
	location_label.add_theme_font_override("bold_font", font_inter)
	characters_label.add_theme_font_override("normal_font", font_inter)
	characters_label.add_theme_font_override("bold_font", font_inter)
	
	GameState.stats_changed.connect(_on_stats_changed)
	GameState.inventory_changed.connect(_update_inventory)
	GameState.flag_changed.connect(_on_flag_changed)
	GameState.chapter_completed.connect(_on_chapter_completed)
	StoryEngine.story_updated.connect(_on_story_updated)
	StoryEngine.choices_updated.connect(_on_choices_updated)
	
	# Setup Chapter History UI
	var left_vbox = $MarginContainer/HBoxContainer/LeftPanel/MarginContainer/VBoxContainer
	var sep = HSeparator.new()
	left_vbox.add_child(sep)
	
	var chap_title = Label.new()
	chap_title.text = "Chapter Selesai:"
	chap_title.add_theme_font_override("font", font_inter)
	chap_title.add_theme_font_size_override("font_size", 16)
	chap_title.modulate = Color(0.7, 0.7, 0.7)
	left_vbox.add_child(chap_title)
	
	_chapters_container = VBoxContainer.new()
	left_vbox.add_child(_chapters_container)
	
	_update_stats()
	_update_inventory()
	_update_chapters()
	
	# Start story
	if not GameState.load_game():
		StoryEngine.load_node("start")
	else:
		StoryEngine.load_node(GameState.current_node)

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
		var hbox = HBoxContainer.new()
		
		var lbl = Label.new()
		lbl.text = stat_name + ": " + str(GameState.stats[stat_name])
		lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		lbl.add_theme_font_override("font", font_inter)
		hbox.add_child(lbl)
		
		var change = GameState.last_stat_changes.get(stat_name, 0)
		if change != 0:
			var indicator = Label.new()
			var sign_str = "+" if change > 0 else ""
			indicator.text = "(%s%d)" % [sign_str, change]
			var color = Color(0.2, 0.8, 0.2) if change > 0 else Color(0.8, 0.2, 0.2)
			indicator.add_theme_color_override("font_color", color)
			indicator.add_theme_font_override("font", font_inter)
			hbox.add_child(indicator)
			
		stats_container.add_child(hbox)

func _on_stats_changed(_name, _val):
	_update_stats()

func _update_chapters():
	if not _chapters_container: return
	for child in _chapters_container.get_children():
		child.queue_free()
		
	for chap in GameState.completed_chapters:
		var lbl = Label.new()
		lbl.text = "✓ " + chap
		lbl.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
		lbl.add_theme_font_override("font", font_inter)
		lbl.add_theme_font_size_override("font_size", 14)
		_chapters_container.add_child(lbl)

func _on_chapter_completed(_name):
	_update_chapters()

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
	rtf.add_theme_font_size_override("normal_font_size", 22)
	rtf.add_theme_font_size_override("bold_font_size", 22)
	
	narrative_container.add_child(rtf)
	
	# Typewriter effect
	rtf.visible_ratio = 0.0
	var tween = create_tween()
	_current_tween = tween
	var duration = max(0.5, text.length() / 40.0)
	tween.tween_property(rtf, "visible_ratio", 1.0, duration)
	
	# Show choices after narrative finishes
	tween.finished.connect(_display_pending_choices)
	tween.finished.connect(func(): _current_tween = null)
	
	# Keep scrolling while tweening
	var scroll_tween = create_tween()
	scroll_tween.tween_method(func(_v): _scroll_to_bottom(), 0.0, 1.0, duration)

func _scroll_to_bottom():
	var v_scrollbar = scroll_container.get_v_scroll_bar()
	scroll_container.scroll_vertical = v_scrollbar.max_value

func _process(_delta):
	if _current_tween:
		if Input.is_action_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			_current_tween.set_speed_scale(3.0) # Faster speed
		else:
			_current_tween.set_speed_scale(1.0)

func _on_choices_updated(choices):
	_pending_choices = choices

func _display_pending_choices():
	for child in choices_container.get_children():
		child.queue_free()
		
	for choice in _pending_choices:
		var btn = Button.new()
		btn.text = choice["text"]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_override("font", font_inter)
		btn.add_theme_font_size_override("font_size", 18) # Slightly larger for buttons too
		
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
