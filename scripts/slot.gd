extends Control
class_name HotbarSlot

@onready var icon : TextureRect = $Icon
@onready var ammo_label : Label = $AmmoLabel

var weapon : Weapon = null

# กรอบเลือก: 0 = ซ่อน, 1 = เต็ม (tween ค่านี้)
var selected_t : float = 0.0:
	set(v):
		selected_t = v
		queue_redraw()

func set_weapon(w : Weapon) -> void:
	if weapon and weapon.ammo_changed.is_connected(_update_ammo):
		weapon.ammo_changed.disconnect(_update_ammo)
	weapon = w
	if w == null:
		icon.texture = null
		ammo_label.text = ""
		return
	icon.texture = w.data.weapon_sprite
	w.ammo_changed.connect(_update_ammo)
	_update_ammo()

func _update_ammo() -> void:
	ammo_label.text = "%d / %d" % [weapon.ammo, weapon.reserve]

func set_selected(on : bool) -> void:
	var t := create_tween()
	t.tween_property(self, "selected_t", 1.0 if on else 0.0, 0.12)

func _draw() -> void:
	# กรอบปกติ
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE, false, 2.0)
	# กรอบนอก (ขยายออกตาม selected_t)
	if selected_t > 0.0:
		var g := 4.0 * selected_t
		var r := Rect2(Vector2(-g, -g), size + Vector2(g, g) * 2.0)
		draw_rect(r, Color(1, 0.9, 0.2, selected_t), false, 2.0)
