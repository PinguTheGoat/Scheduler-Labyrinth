@tool
class_name DialogSystemNode extends CanvasLayer

@onready var dialog_ui: Control = $DialogUI
@onready var panel_container: PanelContainer = $DialogUI/PanelContainer
@onready var rich_text_label: RichTextLabel = $DialogUI/PanelContainer/RichTextLabel
@onready var dialog_progress_button: Button = $DialogUI/DialogProgress
@onready var wizard_portrait: Sprite2D = $WizardPortrait
@onready var slime_portrait: Sprite2D = $Slime
@onready var necromancer_portrait: Sprite2D = $Necromancer
@onready var dragon_portrait: Sprite2D = $Dragon

var _character_name_label: Label
var _developer_sprite: Sprite2D
var _is_typing: bool = false
var _current_text: String = ""
var _typing_speed: float = 0.02
var _typing_timer: Timer
var _dialogue_duration: float = 0.0
var _blip_counter: int = 0

signal dialogue_finished()

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	_setup_portrait_ui()
	_setup_typing_timer()
	dialog_progress_button.pressed.connect(_on_next_pressed)
	dialog_ui.visible = false

func _setup_portrait_ui() -> void:
	_character_name_label = dialog_ui.get_node_or_null("Label") as Label
	if _character_name_label:
		_character_name_label.visible = false
	_developer_sprite = dialog_ui.get_node_or_null("Sprite2D") as Sprite2D

func _setup_typing_timer() -> void:
	_typing_timer = Timer.new()
	_typing_timer.one_shot = false
	_typing_timer.wait_time = _typing_speed
	_typing_timer.timeout.connect(_on_typing_tick)
	add_child(_typing_timer)

func show_dialogue(text: String, character_name: String = "", _portrait: Texture2D = null, duration: float = 0.0, portrait_frame: int = -1) -> void:
	dialog_ui.visible = true
	dialog_ui.mouse_filter = Control.MOUSE_FILTER_STOP
	if panel_container:
		panel_container.mouse_filter = Control.MOUSE_FILTER_PASS
	if dialog_progress_button:
		dialog_progress_button.visible = true
		dialog_progress_button.mouse_filter = Control.MOUSE_FILTER_STOP
		dialog_progress_button.focus_mode = Control.FOCUS_NONE
		dialog_progress_button.disabled = false
	_dialogue_duration = duration

	if _character_name_label:
		_character_name_label.visible = character_name != ""
		_character_name_label.text = character_name

	_hide_all_portraits()

	var cname := character_name.to_lower()
	match cname:
		"wizard":
			if wizard_portrait:
				wizard_portrait.modulate = Color.WHITE
				wizard_portrait.visible = true
		"slime fcfs", "slime":
			if slime_portrait:
				slime_portrait.modulate = Color.WHITE
				slime_portrait.visible = true
		"moss sentinel", "sentinel":
			if slime_portrait:
				slime_portrait.modulate = Color(0.45, 0.95, 0.65, 1.0)
				slime_portrait.visible = true
		"necromancer", "priority wisp":
			if necromancer_portrait:
				necromancer_portrait.modulate = Color.WHITE
				necromancer_portrait.visible = true
		"spectral phantom", "phantom":
			if necromancer_portrait:
				necromancer_portrait.modulate = Color(0.45, 0.90, 1.0, 0.85)
				necromancer_portrait.visible = true
		"dragon", "clockwork hydra", "clockwork dragon":
			if dragon_portrait:
				dragon_portrait.modulate = Color.WHITE
				dragon_portrait.visible = true

	if portrait_frame >= 0:
		_set_active_portrait_frame(character_name, portrait_frame)

	_current_text = text
	rich_text_label.text = ""
	_is_typing = true
	_blip_counter = 0

	if _typing_timer.is_stopped():
		_typing_timer.start()

	if duration > 0.0:
		await get_tree().create_timer(duration).timeout
		if is_inside_tree() and dialog_ui.visible:
			hide_dialogue()

func hide_dialogue() -> void:
	dialog_ui.visible = false
	_hide_all_portraits()
	if _character_name_label:
		_character_name_label.visible = false
	_is_typing = false
	if not _typing_timer.is_stopped():
		_typing_timer.stop()
	rich_text_label.text = ""
	dialogue_finished.emit()

func _hide_all_portraits() -> void:
	if _developer_sprite:
		_developer_sprite.visible = false
	if wizard_portrait:
		wizard_portrait.visible = false
	if slime_portrait:
		slime_portrait.visible = false
	if necromancer_portrait:
		necromancer_portrait.visible = false
	if dragon_portrait:
		dragon_portrait.visible = false

func _set_active_portrait_frame(character_name: String, portrait_frame: int) -> void:
	var target_portrait: Sprite2D = null
	match character_name.to_lower():
		"wizard":
			target_portrait = wizard_portrait
		"slime fcfs", "slime", "moss sentinel", "sentinel":
			target_portrait = slime_portrait
		"necromancer", "priority wisp", "spectral phantom", "phantom":
			target_portrait = necromancer_portrait
		"dragon", "clockwork hydra", "clockwork dragon":
			target_portrait = dragon_portrait

	if target_portrait == null:
		return

	if target_portrait.hframes > 0:
		target_portrait.frame = clampi(portrait_frame, 0, target_portrait.hframes - 1)

func force_hide() -> void:
	if Engine.is_editor_hint():
		return
	if dialog_ui:
		dialog_ui.visible = false
	_hide_all_portraits()
	if _character_name_label:
		_character_name_label.visible = false
	_is_typing = false
	if _typing_timer and not _typing_timer.is_stopped():
		_typing_timer.stop()
	rich_text_label.text = ""

func _on_typing_tick() -> void:
	if not _is_typing:
		_typing_timer.stop()
		return

	var current_length: int = rich_text_label.text.length()
	if current_length >= _current_text.length():
		_is_typing = false
		_typing_timer.stop()
		return

	rich_text_label.text += _current_text[current_length]
	_blip_counter += 1
	if _blip_counter % 3 == 1:
		var audio := get_node_or_null("/root/AudioManager")
		if audio and audio.has_method("play_ui"):
			audio.call("play_ui", "dialog_blip")

func finish_typing() -> void:
	_is_typing = false
	rich_text_label.text = _current_text
	if not _typing_timer.is_stopped():
		_typing_timer.stop()

func _on_next_pressed() -> void:
	if _is_typing:
		finish_typing()
		return
	hide_dialogue()

func _input(event: InputEvent) -> void:
	if not dialog_ui.visible:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_on_next_pressed()
			get_viewport().set_input_as_handled()
