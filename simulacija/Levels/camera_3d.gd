extends Camera3D

@export var normal_fov: float = 75.0
@export var zoom_fov: float = 10.0
@export var zoom_speed: float = 12.0

var is_zooming: bool = false

func _ready() -> void:
	fov = normal_fov

func _process(delta: float) -> void:
	var target_fov := zoom_fov if is_zooming else normal_fov
	fov = lerp(fov, target_fov, 1.0 - exp(-zoom_speed * delta))
