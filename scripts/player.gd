
extends CharacterBody2D

var speed: float = 200.0
var accel: float = 800.0
var frict: float = 1200.0

var hp: int
var stamina: int

#gunrunner
var fire_rate : float
var firing_cooldown : float = 0.0
@export var bullet_scene : PackedScene
const MAX_WEAPONS : int = 2
var nearby_pickup : WeaponPickup = null #set what is weapon pick up is nearby and can pick


#Animatoon
const DIRS = ["right", "down_right", "down", "down_left",
	"left", "up_left", "up", "up_right"]
@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
var spare_idx_for_shooting : int
var is_shooting : bool = false

func _ready() -> void:
	add_to_group("player")
	hp = GameManager.to_keep["max hp"]
	stamina = GameManager.to_keep["max stamina"]
	sprite.animation_finished.connect(_on_animation_finished)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reload"):
		var w : Weapon = GameManager.current_weapon()
		if w:
			w.start_reload()
	if event.is_action_pressed("interact") and nearby_pickup:
		pick_up(nearby_pickup)
	if event.is_action_pressed("weapon_1"):
		GameManager.switch_weapon(0)
	elif event.is_action_pressed("weapon_2"):
		GameManager.switch_weapon(1)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP \
		or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			GameManager.switch_weapon(1 - GameManager.weapon_index)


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
	
	var w : Weapon = GameManager.current_weapon()
	if w == null:
		return
	w.tick(delta)
	var holding := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if holding and w.can_fire():
		fire(w)
	elif holding and w.ammo < w.data.ammo_per_firing:
		w.start_reload()    # กระสุนหมดแล้วกด = รีโหลดอัตโนมัติ
	

func fire(w : Weapon) -> void:
	w.on_fired()
	is_shooting = true
	sprite.play("fire_" + DIRS[spare_idx_for_shooting])
	print(w.ammo, " / ", w.reserve)   # ไว้ดูค่าชั่วคราว จนกว่าจะมี HUD
	var base : Vector2 = (get_global_mouse_position() - global_position).normalized()
	for i in w.data.pellets:
		var offset := deg_to_rad(randf_range(-w.data.spread_degrees, w.data.spread_degrees) * 0.5)
		_spawn_bullet(w, base.rotated(offset))

func _spawn_bullet(w : Weapon, dir : Vector2) -> void:
	var b : Bullet = bullet_scene.instantiate()
	b.global_position = global_position + dir * 16.0
	b.direction = dir
	b.speed = w.data.bullets_speed
	b.lifetime = w.data.bullet_life_time
	b.pierce = w.data.is_penetrative
	b.get_node("Sprite2D").texture = w.data.bullets_sprite
	get_tree().current_scene.add_child(b)

func pick_up(p : WeaponPickup) -> void:
	var w : Weapon = p.weapon
	var pos : Vector2 = p.global_position
	p.queue_free()
	nearby_pickup = null
	if GameManager.weapons.size() < MAX_WEAPONS:
		GameManager.weapons.append(w)
		GameManager.weapon_index = GameManager.weapons.size() - 1
	else:
		var old : Weapon = GameManager.weapons[GameManager.weapon_index]
		GameManager.weapons[GameManager.weapon_index] = w
		drop_weapon(old, pos)
	GameManager.weapons_changed.emit()

func drop_weapon(w : Weapon, pos : Vector2) -> void:
	var d : WeaponPickup = preload("res://scenes/weapon_pickup.tscn").instantiate()
	d.setup(w)
	d.global_position = pos
	get_tree().current_scene.add_child(d)
