extends Node2D

@export var prop_type: String = "torch_warm" # torch_warm, torch_warm_angled, torch_warm_stand, lantern, torch_blue, torch_blue_angled, torch_blue_stand, crystal
@export var flip_h: bool = false

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var glow: Sprite2D = $Glow
@onready var embers: CPUParticles2D = $Embers

const ANIM_BASE := "res://levels/tilesets/pixel_platformer/anim/"

func _ready() -> void:
	_setup_prop()

func _setup_prop() -> void:
	if anim_sprite == null:
		return
	var prefix := "torch_warm_a"
	var count := 4
	var anchor := Vector2(0, -16)
	var glow_pos := Vector2(-2, -22)
	var glow_col := Color(1.0, 0.56, 0.20, 0.42)
	var glow_scale := 1.0
	var show_embers := true
	var fps := 8.0

	match prop_type:
		"torch_warm":
			prefix = "torch_warm_a"
			anchor = Vector2(0, -16)
			glow_pos = Vector2(-2, -22)
		"torch_warm_angled":
			prefix = "torch_warm_b"
			anchor = Vector2(0, -16)
			glow_pos = Vector2(1, -22)
			glow_scale = 0.95
		"torch_warm_stand":
			prefix = "torch_warm_c"
			anchor = Vector2(0, -16)
			glow_pos = Vector2(0, -18)
			glow_scale = 1.05
		"lantern":
			prefix = "lantern"
			anchor = Vector2(0, 24)
			glow_pos = Vector2(0, 30)
			glow_col = Color(1.0, 0.78, 0.36, 0.44)
			glow_scale = 1.1
			show_embers = false
			fps = 6.0
		"torch_blue":
			prefix = "torch_blue_a"
			anchor = Vector2(0, -16)
			glow_pos = Vector2(-2, -22)
			glow_col = Color(0.28, 0.78, 1.0, 0.42)
		"torch_blue_angled":
			prefix = "torch_blue_b"
			anchor = Vector2(0, -16)
			glow_pos = Vector2(1, -22)
			glow_col = Color(0.28, 0.78, 1.0, 0.40)
			glow_scale = 0.95
		"torch_blue_stand":
			prefix = "torch_blue_c"
			anchor = Vector2(0, -16)
			glow_pos = Vector2(0, -18)
			glow_col = Color(0.28, 0.78, 1.0, 0.44)
			glow_scale = 1.05
		"crystal":
			prefix = "crystal"
			count = 5
			anchor = Vector2(0, -4.5)
			glow_pos = Vector2(0, -5)
			glow_col = Color(0.28, 0.88, 1.0, 0.38)
			glow_scale = 0.65
			show_embers = false
			fps = 7.0

	var frames := SpriteFrames.new()
	frames.add_animation("play")
	frames.set_animation_loop("play", true)
	frames.set_animation_speed("play", fps)
	for i in range(1, count + 1):
		var tex := load("%s%s_0%d.png" % [ANIM_BASE, prefix, i]) as Texture2D
		if tex:
			frames.add_frame("play", tex)

	anim_sprite.sprite_frames = frames
	anim_sprite.position = anchor
	anim_sprite.flip_h = flip_h
	anim_sprite.play("play")

	if flip_h:
		glow_pos.x = -glow_pos.x

	if glow:
		glow.position = glow_pos
		glow.modulate = glow_col
		glow.scale = Vector2(glow_scale, glow_scale)
		var base_alpha := glow_col.a
		var tw := create_tween().set_loops()
		tw.set_parallel(false)
		tw.tween_property(glow, "scale", Vector2(glow_scale * 1.10, glow_scale * 1.10), 0.72).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(glow, "modulate:a", clampf(base_alpha * 1.15, 0.0, 0.85), 0.72).set_trans(Tween.TRANS_SINE)
		tw.tween_property(glow, "scale", Vector2(glow_scale * 0.92, glow_scale * 0.92), 0.72).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(glow, "modulate:a", clampf(base_alpha * 0.85, 0.0, 0.85), 0.72).set_trans(Tween.TRANS_SINE)

	if embers:
		embers.position = glow_pos
		embers.color = Color(glow_col.r, glow_col.g, glow_col.b, 0.82)
		embers.emitting = show_embers
		embers.visible = show_embers
