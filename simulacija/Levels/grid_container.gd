extends Node

@onready var mouse_player = $SubViewportContainer2/SubViewport/PlayerRocket/CharacterBody3D
@onready var mouse_player_camera = $SubViewportContainer2/SubViewport/PlayerRocket/CharacterBody3D/Head/Camera3D

func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			mouse_player.rotate_camera(event.relative)

	# ESC oslobađa miš, klik ga ponovno hvata
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		mouse_player.active = false
	elif event is InputEventMouseButton and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		mouse_player.active = true
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		mouse_player_camera.is_zooming = event.pressed
