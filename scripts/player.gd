
extends CharacterBody2D

var speed: float = 200.0
var accel: float = 800.0
var frict: float = 1200.0

var hp: int
var stamina: int

#gunrunner
var fire_rate : float
var firing_cooldown : float = 0.0

#Animatoon
const DIRS = ["right", "down_right", "down", "down_left",
	"left", "up_left", "up", "up_right"]
@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
var spare_idx_for_shooting : int
var is_shooting : bool = false
@onready var sight_cone : Polygon2D = $Polygon2D

func _ready() -> void:
	add_to_group("player")
	hp = GameManager.to_keep["max hp"]
	stamina = GameManager.to_keep["max stamina"]
	sprite.animation_finished.connect(_on_animation_finished)


func handle_movement(delta: float) -> void:
	var dir = Input.get_vector(
		"move_left","move_right",
		"move_up",  "move_down")
	#turning using mouse , section of hell and agony
	#aim dir will return as unit vector
	var aim_dir : Vector2 = (get_global_mouse_position() - global_position).normalized()
	#Okay gotta explain to myself before i forgor ts
	#idx = index in an DIRS array , posmod() is returnung the positive mod which will be able to use
	#in the array of finding in positive integer ( mod 8 cause we have 8 dir , so we have to have 0-7 to tell if which dir gotta turn)
	#TAU = 360 , divide by 8 =45
	#So we gotta find which we are turning using numebr 0-7 from DIRS starting from right (1,0) and turning clockwise hehe
	var idx = posmod(roundi(aim_dir.angle() / (TAU / 8.0)),8)
	spare_idx_for_shooting = idx
	
	#state variable is using for switch name of present state
	var state : String
	if dir != Vector2.ZERO :
		state = "walk"
		velocity = velocity.move_toward(
			speed * dir,
			accel * delta)
	else:
		state = "idle"
		velocity = velocity.move_toward(
			dir,
			frict * delta)
	if not is_shooting:
		sprite.play(state + "_" + DIRS[idx])
	sight_cone.rotation = aim_dir.angle()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			is_shooting = true
			sprite.play("fire_"+DIRS[spare_idx_for_shooting])
			print("Shoot Weapon")

func _on_animation_finished() -> void:
	is_shooting = false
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
