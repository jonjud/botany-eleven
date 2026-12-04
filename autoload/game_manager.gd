extends Node
#GameManager Autoload

var to_keep : Dictionary =  {
	"max hp" : 100,
	"max stamina" : 100,
	"money" : 0,
}

var weapons : Array = []
var current_stage : int = 1





func reset_all() -> void:
	to_keep = {
		"max_hp": 100,
		"max_stamina": 100,
		"money": 0,
	}
	weapons.clear()
	current_stage = 1
