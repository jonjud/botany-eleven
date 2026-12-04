extends Area2D
class_name Bullet

var speed : float = 700.0
var damage : int = 5
var direction : Vector2 = Vector2.ZERO

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body : Node2D) -> void:
	if body.is_in_group("player"):
		return
	
	if body.is_in_group("enemy"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
	
	queue_free()
