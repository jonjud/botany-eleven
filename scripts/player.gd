
extends CharacterBody2D

var speed: float = 200.0
var accel: float = 800.0

var hp: int
var stamina: int


func _ready() -> void:
	add_to_group("player")

	hp = GameManager.to_keep["max hp"]
	stamina = GameManager.to_keep["max stamina"]


func handle_movement(delta: float) -> void:
	var dir = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)

	velocity = velocity.move_toward(
		speed * dir,
		accel * delta
	)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			$weapon.shoot()

func take_damage(_amount: int) -> void:
	die()

func remove_hp(amount: int) -> void:
	die() #One-shot ded


func die() -> void:
	SignalBus.player_died.emit()
	queue_free()


func _physics_process(delta: float) -> void:
	handle_movement(delta)
	move_and_slide()
