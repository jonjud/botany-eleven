extends Node
#GameManager Autoload

var to_keep : Dictionary =  {
	"max hp" : 100,
	"max stamina" : 100,
	"money" : 0,
}

var weapons : Array = []
var current_stage : int = 1
var weapon_index : int = 0

func current_weapon() -> WeaponData:
	if weapons.is_empty():
		return null
	return weapons[weapon_index] #return what is usin and hussin

func reset_all() -> void:
	to_keep = {
		"max hp": 100,
		"max stamina": 100,
		"money": 0,
	}
	weapons.clear()
	current_stage = 1
