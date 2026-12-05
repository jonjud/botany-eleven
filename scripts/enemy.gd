extends CharacterBody2D

@export var bullet_scene : PackedScene
@export var bullet_texture : Texture2D
@export var sight_range : float = 400.0 #If is in the 400 pixel around enemy , they will see us (If no wall was block their sight)
@export var fire_cooldown : float = 1.0
@export var reaction_time : float = 0.4 #Time till alert

var player : Node2D
var can_shoot : bool = true
var seen_time : float = 0.0

func _ready() -> void:
	add_to_group("enemy")
	player = get_tree().get_first_node_in_group("player")


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player): #Return true if it's valid like not got deleted from memory
		return
	var sees : bool = _can_see_player()
	if sees:
		seen_time += delta
		if seen_time >= reaction_time and can_shoot:
			_shoot()
	else:
		seen_time = 0.0

#cast ray to see if enemy can see player
func _can_see_player() -> bool:
	if global_position.distance_to(player.global_position) > sight_range:
		return false #positioned too far (further than sight)
	#Set query to see if that raycast hit was 1
	var query := PhysicsRayQueryParameters2D.create(
		global_position, player.global_position, 3, [get_rid()] #1+2 = 3 (count just player and wal , not itself)
	)
	#Fire a ray and see what it gets
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == player #if both true return true , if not return false

func _shoot() -> void:
	can_shoot = false
	var bullet : Bullet = bullet_scene.instantiate()
	bullet.global_position = global_position
	bullet.direction = (player.global_position - global_position).normalized()
	bullet.ignore_group = "enemy"
	bullet.target_group = "player"
	bullet.get_node("Sprite2D").texture = bullet_texture
	get_tree().current_scene.add_child(bullet)
	await get_tree().create_timer(fire_cooldown).timeout
	can_shoot = true

func take_damage(_amount: int) -> void:
	die()

func die() -> void:
	SignalBus.enemy_died.emit()
	queue_free()
