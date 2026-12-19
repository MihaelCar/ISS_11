extends Node3D

# Scena projektila koju ćemo stvarati.
@export var missile_scene: PackedScene

# Referenca na mjesto s kojeg se projektil pojavljuje.
@onready var missile_spawn: Marker3D = $MissileSpawn

const reload_time: float = 5.0
var can_shoot: bool = true
@onready var reload_timer: Timer = $ReloadTimer
@onready var reload_bar: TextureProgressBar = $"../../../Control/ReloadBar"

func _ready() -> void:
	reload_bar.max_value = 1.0
	reload_bar.value = 1.0

func _process(_delta: float) -> void:
	# Provjeravamo je li pritisnuta tipka za lansiranje.
	if Input.is_action_just_pressed("ui_RocketFire") && can_shoot:
		launch_missile()
	
	if not reload_timer.is_stopped():
		var progress = 1.0 - (reload_timer.time_left / reload_timer.wait_time)
		print(progress)
		reload_bar.value = progress


func launch_missile() -> void:
	# Provjeravamo je li scena projektila dodijeljena.
	if missile_scene == null:
		push_warning("Scena projektila nije dodijeljena!")
		return

	can_shoot = false
	reload_timer.start(reload_time)

	# Stvaramo novu instancu projektila.
	var missile := missile_scene.instantiate() as Node3D

	# Dodajemo projektil u glavni svijet.
	get_tree().current_scene.add_child(missile)

	# Postavljamo ga na položaj i orijentaciju markera.
	missile.global_transform = missile_spawn.global_transform

func _on_reload_timer_timeout() -> void:
	can_shoot = true
	reload_bar.value = 1.0
	reload_timer.stop()
