extends RefCounted

const PLAYER_SCENE: PackedScene = preload("res://entities/player/player.tscn")

static func run(runner: SceneTree) -> void:
	var player := PLAYER_SCENE.instantiate() as Player
	runner.call("assert_true", player != null, "player.tscn instantiates")
	if player == null:
		return

	runner.root.add_child(player)
	await runner.process_frame

	var states_node := player.get_node_or_null("States")
	runner.call("assert_true", states_node != null, "Player has States node")
	if states_node:
		for sname in ["Idle", "Run", "Jump", "Fall", "Crouch", "Dash"]:
			runner.call("assert_true", states_node.get_node_or_null(sname) != null, "Player has state " + sname)

	var sprite := player.get_node_or_null("Sprite2D") as Sprite2D
	runner.call("assert_true", sprite != null and sprite.hframes == 16, "Player Sprite2D has hframes == 16")

	runner.call("assert_true", player.can_dash(), "Player can_dash initially true")
	player.start_dash_cooldown()
	runner.call("assert_true", not player.can_dash(), "Player can_dash false during cooldown")

	runner.call("assert_true", player.can_air_jump(), "Player can_air_jump initially true")
	player.consume_air_jump()
	runner.call("assert_true", not player.can_air_jump(), "Player can_air_jump false after consume")
	player.reset_air_jumps()
	runner.call("assert_true", player.can_air_jump(), "Player can_air_jump true after reset")

	player.queue_free()
	await runner.process_frame
