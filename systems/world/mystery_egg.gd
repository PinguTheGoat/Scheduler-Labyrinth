extends Area2D

@export var egg_id: String = "egg_01_obsidian"

@onready var shell: Sprite2D = $Shell
@onready var sparkles: CPUParticles2D = $Sparkles
@onready var prompt_label: Label = $PromptLabel

var _player_in_range: bool = false
var _hatching: bool = false
var _time: float = 0.0
var _wobble_timer: float = 0.0

func _ready() -> void:
	if SceneManager.is_egg_found(egg_id):
		queue_free()
		return
	var sprite_path := "res://systems/world/sprites/%s.png" % egg_id
	if shell and ResourceLoader.exists(sprite_path):
		shell.texture = load(sprite_path) as Texture2D

	var ed: MysteryEggData = SceneManager.get_egg_data(egg_id)
	if ed:
		if shell and shell.material is ShaderMaterial:
			var mat := (shell.material as ShaderMaterial).duplicate() as ShaderMaterial
			mat.set_shader_parameter("aura_color", ed.glow_color)
			shell.material = mat
		if sparkles:
			sparkles.color = ed.glow_color
	if prompt_label:
		prompt_label.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if _hatching:
		return
	_time += delta
	_wobble_timer += delta
	if shell:
		shell.position.y = -13.0 + sin(_time * 2.5) * 1.5
		if _wobble_timer > 2.4:
			shell.rotation = sin((_wobble_timer - 2.4) * 28.0) * 0.14
			if _wobble_timer > 2.85:
				_wobble_timer = 0.0
				shell.rotation = 0.0

func _on_body_entered(body: Node2D) -> void:
	if _hatching or not body.is_in_group("Player"):
		return
	_player_in_range = true
	if prompt_label:
		prompt_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	_player_in_range = false
	if prompt_label:
		prompt_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if _hatching or not _player_in_range:
		return
	if event.is_action_pressed("action"):
		_hatch_and_collect()
		get_viewport().set_input_as_handled()

func _hatch_and_collect() -> void:
	_hatching = true
	if prompt_label:
		prompt_label.visible = false
	AudioManager.play_sfx("stage_clear")
	if sparkles:
		sparkles.amount = 24
		sparkles.explosiveness = 0.9
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.5, 1.5), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 0.0, 0.42)
	SceneManager.discover_egg(egg_id)
	await tw.finished
	queue_free()
