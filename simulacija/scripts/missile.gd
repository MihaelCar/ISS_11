extends Node3D

# Prekidač: true = model d (sile i diferencijalne jednadžbe), false = model a (jednostavni)
var use_dynamics: bool = true

# ---------- Model a (tvoj stari) ----------
@export var speedA: float = 10.0
@export var turn_speedA: float = 20.0

# ---------- Model d (dinamika) ----------
const G := 9.81
const RHO0 := 1.225
const H_SCALE := 8500.0

@export var launch_speed: float = 200.0      # m/s, brzina nosača u trenutku ispaljivanja
@export var m_dry: float = 55.0              # kg
@export var m_prop: float = 30.0             # kg
@export var thrust: float = 20000.0          # N
@export var burn_time: float = 3.0           # s
@export var cd: float = 0.3
@export var s_ref: float = 0.001267           # m^2
@export var cn_alpha: float = 20.0
@export var max_alpha_deg: float = 20.0
@export var max_turn_rate_deg: float = 50.0  # stupnjeva/s
@export var max_load_g: float = 40.0
@export var max_flight_time: float = 60.0
@export var ground_height: float = 0.0       # ispod ove visine raketa se uništava
@export var time_scale: float = 0.05

var vel := Vector3.ZERO
var pitch := 0.0
var yaw := 0.0
var t := 0.0
var _initialized := false
var _dead := false


func _physics_process(delta: float) -> void:
	# Opcionalno: tipka za prebacivanje modela (dodaj akciju "toggle_missile_model" u Input Map)
	if InputMap.has_action("toggle_missile_model") and Input.is_action_just_pressed("toggle_missile_model"):
		use_dynamics = not use_dynamics
		_initialized = false
		
	var dt := delta * time_scale
	
	if use_dynamics:
		if not _initialized:
			_init_dynamics()
		_step_dynamics(dt)
	else:
		_step_simple(dt)


# ================= MODEL A =================
func _step_simple(delta: float) -> void:
	var pitch_input := Input.get_axis("missile_pitch_down", "missile_pitch_up")
	var yaw_input := Input.get_axis("missile_turn_right", "missile_turn_left")
	var turn_speed_rad := deg_to_rad(turn_speedA)

	rotate_object_local(Vector3.RIGHT, pitch_input * turn_speed_rad * delta)
	rotate_object_local(Vector3.UP, yaw_input * turn_speed_rad * delta)
	global_position += -global_basis.z.normalized() * speedA * delta


# ================= MODEL D =================
func _init_dynamics() -> void:
	# Početni smjer uzimamo iz transforma koji je postavio Launcher
	var e := global_basis.orthonormalized().get_euler()   # x = pitch, y = yaw
	pitch = e.x
	yaw = e.y
	vel = _forward() * launch_speed
	t = 0.0
	_dead = false
	_initialized = true


func _forward() -> Vector3:
	return -Basis.from_euler(Vector3(pitch, yaw, 0.0)).z


func _mass() -> float:
	return m_dry + m_prop * clampf(1.0 - t / burn_time, 0.0, 1.0)


func _accel(p: Vector3, v: Vector3) -> Vector3:
	var fwd := _forward()
	var spd := v.length()
	var v_hat := fwd if spd < 1.0 else v / spd
	var rho := RHO0 * exp(-maxf(p.y, 0.0) / H_SCALE)
	var q := 0.5 * rho * spd * spd
	var m := _mass()

	var f := Vector3.ZERO
	if t < burn_time:
		f += fwd * thrust                          # potisak
	f += -v_hat * q * cd * s_ref                   # otpor zraka

	# Normalna sila zbog napadnog kuta (ona zakreće vektor brzine)
	var cos_a := clampf(fwd.dot(v_hat), -1.0, 1.0)
	var alpha := minf(acos(cos_a), deg_to_rad(max_alpha_deg))
	var n_dir := fwd - v_hat * cos_a
	if n_dir.length() > 1e-4:
		var n_force := q * s_ref * cn_alpha * sin(alpha)
		n_force = minf(n_force, max_load_g * G * m)   # strukturno ograničenje
		f += n_dir.normalized() * n_force

	return f / m + Vector3(0.0, -G, 0.0)


func _step_dynamics(dt: float) -> void:
	if _dead:
		return

	# 1) Izravno upravljanje kutovima (I/K pitch, J/L yaw)
	var pr := Input.get_axis("missile_pitch_down", "missile_pitch_up")
	var yr := Input.get_axis("missile_turn_right", "missile_turn_left")
	var rate := deg_to_rad(max_turn_rate_deg)
	pitch = clampf(pitch + pr * rate * dt, -deg_to_rad(89.0), deg_to_rad(89.0))
	yaw += yr * rate * dt

	# 2) RK4 za poziciju i brzinu (kutovi konstantni unutar koraka)
	var p := global_position
	var k1v := _accel(p, vel)
	var k1p := vel
	var k2v := _accel(p + k1p * dt * 0.5, vel + k1v * dt * 0.5)
	var k2p := vel + k1v * dt * 0.5
	var k3v := _accel(p + k2p * dt * 0.5, vel + k2v * dt * 0.5)
	var k3p := vel + k2v * dt * 0.5
	var k4v := _accel(p + k3p * dt, vel + k3v * dt)
	var k4p := vel + k3v * dt
	vel += (k1v + 2.0 * k2v + 2.0 * k3v + k4v) * dt / 6.0
	global_position += (k1p + 2.0 * k2p + 2.0 * k3p + k4p) * dt / 6.0
	t += dt

	# 3) Primijeni orijentaciju na čvor (isti izlaz kao model a: pozicija + kutovi)
	global_basis = Basis.from_euler(Vector3(pitch, yaw, 0.0))

	# 4) Kraj leta
	if global_position.y < ground_height or t > max_flight_time:
		_dead = true
		queue_free()


# Isti sučelje stanja za oba modela (za HUD, logiranje itd.)
func get_state() -> Dictionary:
	return {"pos": global_position, "euler": global_basis.get_euler()}
