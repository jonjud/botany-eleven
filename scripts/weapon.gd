extends Node2D


@export var weapon_data : WeaponData
@export var bullet_scene : PackedScene

var right_hand : Vector2
var enemy_pointo : Vector2

func _ready() -> void:
	visible = false

func _setup(p_right_hand : Vector2) -> void:
	right_hand = p_right_hand

func shoot() -> void:
	if weapon_data == null:
		return
	
	#create weapon
	global_position = get_parent().get_node("WeaponMarker").global_position
	look_at(get_global_mouse_position())
	$Sprite2D.flip_v = get_global_mouse_position().x < global_position.x
	$Sprite2D.texture = weapon_data.weapon_sprite
	visible = true
	
	#create bullets (Ineedmorebullets)
	var bullet : Bullet = bullet_scene.instantiate()
	bullet.global_position = $BulletMarker.global_position
	bullet.direction = (get_global_mouse_position() - $BulletMarker.global_position).normalized()
	bullet.damage = weapon_data.weapon_damage
	
	bullet.get_node("Sprite2D").texture = weapon_data.bullets_sprite
	
	get_tree().current_scene.add_child(bullet)
