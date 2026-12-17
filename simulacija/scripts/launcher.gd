extends Node3D

# Scena projektila koju ćemo stvarati.
@export var missile_scene: PackedScene

# Referenca na mjesto s kojeg se projektil pojavljuje.
@onready var missile_spawn: Marker3D = $MissileSpawn


func _process(_delta: float) -> void:
	# Provjeravamo je li pritisnuta tipka za lansiranje.
	if Input.is_action_just_pressed("ui_RocketFire"):
		launch_missile()


func launch_missile() -> void:
	# Provjeravamo je li scena projektila dodijeljena.
	if missile_scene == null:
		push_warning("Scena projektila nije dodijeljena!")
		return

	# Stvaramo novu instancu projektila.
	var missile := missile_scene.instantiate() as Node3D

	# Dodajemo projektil u glavni svijet.
	get_tree().current_scene.add_child(missile)

	# Postavljamo ga na položaj i orijentaciju markera.
	missile.global_transform = missile_spawn.global_transform
