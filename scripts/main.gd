extends Node2D

var enemies_left : int = 0	

func _ready() -> void:
	GameManager.weapons.clear()
	GameManager.weapons.append(preload("res://resource/weapon/banana_blasters.tres"))
	SignalBus.player_died.connect(_on_player_died)
	enemies_left = get_tree().get_nodes_in_group("enemy").size()
	SignalBus.enemy_died.connect(_on_enemy_died)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEvent:
		if event.is_action_pressed("restart"):
			get_tree().reload_current_scene()

func _on_player_died() -> void:
	await get_tree().create_timer(0.6).timeout
	get_tree().reload_current_scene()

func _on_enemy_died() -> void:
	enemies_left -= 1
	if enemies_left <= 0:
		SignalBus.room_cleared.emit()
		print("ROOM CLEAR")
