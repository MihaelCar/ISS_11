
extends Node3D

# Brzina kretanja rakete.
@export var speed: float = 10.0

# Brzina okretanja rakete u stupnjevima po sekundi.
@export var turn_speed: float = 20.0


func _physics_process(delta: float) -> void:
	# Čitamo naredbe za upravljanje po vertikalnoj osi.
	var pitch_input := Input.get_axis(
		"missile_pitch_down",
        "missile_pitch_up"
	)

	# Čitamo naredbe za upravljanje po horizontalnoj osi.
	var yaw_input := Input.get_axis(
		"missile_turn_right",
        "missile_turn_left"
	)

	# Pretvaramo brzinu okretanja iz stupnjeva u radijane.
	var turn_speed_rad := deg_to_rad(turn_speed)

	# Okrećemo raketu gore ili dolje oko njezine lokalne X osi.
	rotate_object_local(
		Vector3.RIGHT,
		pitch_input * turn_speed_rad * delta
	)

	# Okrećemo raketu lijevo ili desno oko njezine lokalne Y osi.
	rotate_object_local(
		Vector3.UP,
		yaw_input * turn_speed_rad * delta
	)

	# Pomičemo raketu prema naprijed, u smjeru njezine lokalne -Z osi.
	global_position += -global_basis.z.normalized() * speed * delta
