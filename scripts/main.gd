extends Node2D


func _ready() -> void:
	GameManager.weapons.append(preload("res://resource/weapon/banana_blasters.tres"))
