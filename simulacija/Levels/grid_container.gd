extends Node

# Povuci igrača s mišem u ovo polje u Inspectoru
@export var mouse_player: CharacterBody3D

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mouse_player:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			mouse_player.look(event.relative)

	# ESC oslobađa miš, klik ga ponovno hvata
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif event is InputEventMouseButton and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
