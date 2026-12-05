extends RefCounted
class_name Weapon

#ammo
signal ammo_changed

var data : WeaponData
var cooldown : float = 0.0
var ammo : int
var reserve : int
var reload_left : float = 0.0

func _init(p_data : WeaponData) -> void:
	data = p_data
	ammo = data.max_ammo
	reserve = data.reserve_ammo

func tick(delta : float) -> void:
	cooldown = max(cooldown - delta, 0.0)
	if reload_left > 0.0:
		reload_left -= delta
		if reload_left <= 0.0:
			_finish_reload()

func is_reloading() -> bool:
	return reload_left > 0.0

func can_fire() -> bool:
	return cooldown <= 0.0 and not is_reloading() and ammo >= data.ammo_per_firing

func on_fired() -> void:
	cooldown = 1.0 / data.fire_rate
	ammo -= data.ammo_per_firing
	ammo_changed.emit()

func start_reload() -> void:
	if is_reloading() or ammo >= data.max_ammo or reserve <= 0:
		return
	reload_left = data.reload_time

func _finish_reload() -> void:
	reload_left = 0.0
	var take : int = min(data.max_ammo - ammo, reserve)
	ammo += take
	reserve -= take
	ammo_changed.emit()
