extends Node2D

const GRID_WIDTH: int = 18
const GRID_HEIGHT: int = 24
const CELL_SIZE: int = 36
const VIEW_W: float = 720.0
const VIEW_H: float = 1280.0

var offset_x: float = 0.0
var offset_y: float = 0.0

enum State { SPLASH, MENU, PLAYING, GAME_OVER }
var state: State = State.SPLASH

const THEMES: Array[Dictionary] = [
	{
		"name": "НЕОН",
		"bg": Color("0a120d"),
		"grid": Color("132118"),
		"border": Color("2e5939"),
		"head": Color("9bff8a"),
		"body": Color("36c944"),
		"outline": Color("1b6e24"),
		"food": Color("ff4757"),
		"bonus": Color("ffd32a"),
		"obs": Color("5c6b73"),
		"obs_border": Color("95a5a6"),
		"text": Color("c5f7cb"),
		"muted": Color("6ca374"),
		"btn_bg": Color(0.09, 0.19, 0.12, 0.92),
		"btn_border": Color("4da662"),
		"btn_active": Color("2b6e39"),
	},
	{
		"name": "3310",
		"bg": Color("8fa82c"),
		"grid": Color("7f9625"),
		"border": Color("2c3810"),
		"head": Color("1b2409"),
		"body": Color("2d3b12"),
		"outline": Color("677a1d"),
		"food": Color("141c06"),
		"bonus": Color("0c1204"),
		"obs": Color("4c5e1f"),
		"obs_border": Color("1b2409"),
		"text": Color("1b2409"),
		"muted": Color("3c4d18"),
		"btn_bg": Color(0.49, 0.59, 0.16, 0.92),
		"btn_border": Color("232e0d"),
		"btn_active": Color("2d3b12"),
	},
	{
		"name": "СИНИЙ",
		"bg": Color("07111f"),
		"grid": Color("0e213b"),
		"border": Color("235789"),
		"head": Color("8ce8ff"),
		"body": Color("2196f3"),
		"outline": Color("0d47a1"),
		"food": Color("ff6b81"),
		"bonus": Color("ffe066"),
		"obs": Color("3d5a80"),
		"obs_border": Color("98c1d9"),
		"text": Color("cceeff"),
		"muted": Color("6ca0c4"),
		"btn_bg": Color(0.06, 0.15, 0.28, 0.92),
		"btn_border": Color("3a86ff"),
		"btn_active": Color("1d4ed8"),
	},
	{
		"name": "Ч/Б",
		"bg": Color("0c0c0c"),
		"grid": Color("1c1c1c"),
		"border": Color("666666"),
		"head": Color("ffffff"),
		"body": Color("bdbdbd"),
		"outline": Color("3a3a3a"),
		"food": Color("ff5252"),
		"bonus": Color("f5f5f5"),
		"obs": Color("424242"),
		"obs_border": Color("9e9e9e"),
		"text": Color("f0f0f0"),
		"muted": Color("9a9a9a"),
		"btn_bg": Color(0.14, 0.14, 0.14, 0.92),
		"btn_border": Color("888888"),
		"btn_active": Color("3d3d3d"),
	},
]

var control_mode: String = "buttons"
var game_mode: String = "classic"
var map_index: int = 0
var theme_index: int = 0
var speed_level: int = 3
var wrap_walls: bool = true
var crt_enabled: bool = true
var sound_enabled: bool = true
var vibrate_enabled: bool = true
var is_3d_mode: bool = false
var high_score: int = 0

var snake: Array[Vector2i] = []
var prev_snake: Array[Vector2i] = []
var obstacles: Array[Vector2i] = []
var direction: Vector2i = Vector2i.RIGHT
var next_direction: Vector2i = Vector2i.RIGHT
var food: Vector2i = Vector2i.ZERO

var food_eaten_count: int = 0
var bonus_active: bool = false
var bonus_food: Vector2i = Vector2i.ZERO
var bonus_timer: float = 0.0
const BONUS_DURATION: float = 7.0

var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_WINDOW: float = 4.2

var score: int = 0
var paused: bool = false
var move_timer: float = 0.0
var move_delay: float = 0.145
var anim_time: float = 0.0
var touch_start: Vector2 = Vector2.ZERO
var active_dir_btn: String = ""
var mouse_was_down: bool = false

# Для двойного нажатия (2D <-> 3D)
var last_tap_time: float = -10.0
var last_tap_pos: Vector2 = Vector2.ZERO
const DOUBLE_TAP_WINDOW: float = 0.34

var particles: Array[Dictionary] = []
var particles_3d: Array[Dictionary] = []
var stars_3d: Array[Vector2] = []
var audio_player: AudioStreamPlayer

var btn_splash_play: Rect2 = Rect2(180, 760, 360, 90)
var btn_ctrl_buttons: Rect2 = Rect2(95, 295, 255, 62)
var btn_ctrl_swipes: Rect2 = Rect2(370, 295, 255, 62)
var btn_theme: Rect2 = Rect2(95, 420, 255, 62)
var btn_crt: Rect2 = Rect2(370, 420, 255, 62)
var btn_mode_classic: Rect2 = Rect2(95, 645, 255, 62)
var btn_mode_obstacles: Rect2 = Rect2(370, 645, 255, 62)
var btn_map: Rect2 = Rect2(180, 720, 360, 56)
var btn_walls: Rect2 = Rect2(95, 795, 530, 58)
var btn_sound: Rect2 = Rect2(95, 868, 255, 58)
var btn_vibrate: Rect2 = Rect2(370, 868, 255, 58)
var btn_menu_start: Rect2 = Rect2(150, 955, 420, 86)

var btn_to_menu: Rect2 = Rect2(45, 34, 150, 58)
var btn_toggle_3d: Rect2 = Rect2(295, 34, 130, 58)
var btn_pause: Rect2 = Rect2(545, 34, 130, 58)

var btn_up: Rect2 = Rect2(290, 1005, 140, 80)
var btn_down: Rect2 = Rect2(290, 1170, 140, 80)
var btn_left: Rect2 = Rect2(130, 1088, 140, 80)
var btn_right: Rect2 = Rect2(450, 1088, 140, 80)

var btn_resume: Rect2 = Rect2(180, 470, 360, 74)
var btn_overlay_sound: Rect2 = Rect2(180, 560, 170, 66)
var btn_overlay_vib: Rect2 = Rect2(370, 560, 170, 66)
var btn_overlay_menu: Rect2 = Rect2(180, 645, 360, 74)
var btn_restart: Rect2 = Rect2(180, 600, 360, 82)
var btn_gameover_menu: Rect2 = Rect2(180, 705, 360, 74)

func theme() -> Dictionary:
	return THEMES[clamp(theme_index, 0, THEMES.size() - 1)]

func _ready() -> void:
	offset_x = (VIEW_W - GRID_WIDTH * CELL_SIZE) / 2.0
	offset_y = 148.0
	Engine.max_fps = 120
	if OS.has_feature("mobile"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	stars_3d.clear()
	for _i in range(42):
		stars_3d.append(Vector2(randf_range(24.0, VIEW_W - 24.0), randf_range(148.0, 330.0)))
	load_settings()
	setup_audio()
	apply_speed_level()
	set_process(true)
	set_process_input(true)
	queue_redraw()

func setup_audio() -> void:
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)

func play_beep(freq: float, duration: float, volume_db: float = -8.0) -> void:
	if not sound_enabled:
		return
	var sample_rate: int = 22050
	var samples: int = max(1, int(sample_rate * duration))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = sample_rate
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t: float = float(i) / float(sample_rate)
		var env: float = 1.0 - (float(i) / float(samples))
		var square: float = 1.0 if sin(TAU * freq * t) >= 0.0 else -1.0
		var v: int = int(clamp(square * env * 85.0, -127.0, 127.0))
		data[i] = v if v >= 0 else 256 + v
	stream.data = data
	audio_player.stream = stream
	audio_player.volume_db = volume_db
	audio_player.play()

func vibrate(ms: int) -> void:
	if vibrate_enabled:
		Input.vibrate_handheld(ms)

func toggle_3d_mode() -> void:
	is_3d_mode = not is_3d_mode
	save_settings()
	play_beep(920.0 if is_3d_mode else 460.0, 0.06, -9.0)
	vibrate(25)

func load_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load("user://save.cfg") == OK:
		high_score = int(cfg.get_value("stats", "high_score", 0))
		control_mode = String(cfg.get_value("settings", "control_mode", "buttons"))
		game_mode = String(cfg.get_value("settings", "game_mode", "classic"))
		map_index = clamp(int(cfg.get_value("settings", "map_index", 0)), 0, 3)
		theme_index = clamp(int(cfg.get_value("settings", "theme_index", 0)), 0, THEMES.size() - 1)
		speed_level = clamp(int(cfg.get_value("settings", "speed_level", 3)), 1, 5)
		wrap_walls = bool(cfg.get_value("settings", "wrap_walls", true))
		crt_enabled = bool(cfg.get_value("settings", "crt_enabled", true))
		sound_enabled = bool(cfg.get_value("settings", "sound_enabled", true))
		vibrate_enabled = bool(cfg.get_value("settings", "vibrate_enabled", true))
		is_3d_mode = bool(cfg.get_value("settings", "is_3d_mode", false))

func save_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("stats", "high_score", high_score)
	cfg.set_value("settings", "control_mode", control_mode)
	cfg.set_value("settings", "game_mode", game_mode)
	cfg.set_value("settings", "map_index", map_index)
	cfg.set_value("settings", "theme_index", theme_index)
	cfg.set_value("settings", "speed_level", speed_level)
	cfg.set_value("settings", "wrap_walls", wrap_walls)
	cfg.set_value("settings", "crt_enabled", crt_enabled)
	cfg.set_value("settings", "sound_enabled", sound_enabled)
	cfg.set_value("settings", "vibrate_enabled", vibrate_enabled)
	cfg.set_value("settings", "is_3d_mode", is_3d_mode)
	cfg.save("user://save.cfg")

func apply_speed_level() -> void:
	match speed_level:
		1: move_delay = 0.24
		2: move_delay = 0.19
		3: move_delay = 0.145
		4: move_delay = 0.11
		5: move_delay = 0.082

func map_name() -> String:
	match map_index:
		0: return "РАМКА"
		1: return "КОРИДОРЫ"
		2: return "КРЕСТ"
		_: return "ОСТРОВА"

func generate_obstacles() -> void:
	obstacles.clear()
	if game_mode != "obstacles":
		return
	var cells: Array[Vector2i] = []
	match map_index:
		0:
			for x in [4, 5, 12, 13]:
				cells.append(Vector2i(x, 4))
				cells.append(Vector2i(x, 19))
			for y in [5, 6, 17, 18]:
				cells.append(Vector2i(3, y))
				cells.append(Vector2i(14, y))
		1:
			for x in range(3, 7):
				cells.append(Vector2i(x, 6))
				cells.append(Vector2i(x + 8, 17))
			for x in range(11, 15):
				cells.append(Vector2i(x, 6))
				cells.append(Vector2i(x - 8, 17))
		2:
			for y in [4, 5, 6, 17, 18, 19]:
				cells.append(Vector2i(8, y))
				cells.append(Vector2i(9, y))
			for x in [3, 4, 13, 14]:
				cells.append(Vector2i(x, 12))
		_:
			cells = [
				Vector2i(4, 5), Vector2i(5, 5), Vector2i(12, 5), Vector2i(13, 5),
				Vector2i(4, 18), Vector2i(5, 18), Vector2i(12, 18), Vector2i(13, 18),
				Vector2i(8, 7), Vector2i(9, 7), Vector2i(8, 17), Vector2i(9, 17),
				Vector2i(2, 12), Vector2i(15, 12)
			]
	for pos in cells:
		if not snake.has(pos):
			obstacles.append(pos)

func start_game() -> void:
	snake = [Vector2i(8, 12), Vector2i(7, 12), Vector2i(6, 12), Vector2i(5, 12)]
	prev_snake = snake.duplicate()
	direction = Vector2i.RIGHT
	next_direction = Vector2i.RIGHT
	score = 0
	food_eaten_count = 0
	bonus_active = false
	bonus_timer = 0.0
	combo_count = 0
	combo_timer = 0.0
	paused = false
	active_dir_btn = ""
	move_timer = 0.0
	apply_speed_level()
	generate_obstacles()
	particles.clear()
	particles_3d.clear()
	spawn_food()
	state = State.PLAYING
	queue_redraw()

func is_cell_occupied(pos: Vector2i, ignore_bonus: bool = false) -> bool:
	if snake.has(pos) or obstacles.has(pos):
		return true
	if not ignore_bonus and bonus_active and bonus_food == pos:
		return true
	return false

func spawn_food() -> void:
	while true:
		var pos: Vector2i = Vector2i(randi() % GRID_WIDTH, randi() % GRID_HEIGHT)
		if not is_cell_occupied(pos, false):
			food = pos
			break

func spawn_bonus_food() -> void:
	for _attempt in range(120):
		var pos: Vector2i = Vector2i(randi() % GRID_WIDTH, randi() % GRID_HEIGHT)
		if pos != food and not is_cell_occupied(pos, true):
			bonus_food = pos
			bonus_active = true
			bonus_timer = BONUS_DURATION
			play_beep(980.0, 0.12, -7.0)
			return

func spawn_particles(cell: Vector2i, color: Color, count: int = 12) -> void:
	var center: Vector2 = cell_to_px(cell)
	for i in range(count):
		var angle: float = (TAU / float(count)) * i + randf_range(-0.2, 0.2)
		var spd: float = randf_range(80.0, 230.0)
		particles.append({
			"pos": center,
			"vel": Vector2(cos(angle), sin(angle)) * spd,
			"life": 0.42,
			"color": color
		})
	# 3D-частицы в координатах сетки
	for i in range(count):
		var ang: float = (TAU / float(count)) * i + randf_range(-0.25, 0.25)
		var spd3: float = randf_range(2.2, 5.2)
		particles_3d.append({
			"gx": float(cell.x) + 0.5,
			"gy": float(cell.y) + 0.5,
			"h": 18.0,
			"vgx": cos(ang) * spd3,
			"vgy": sin(ang) * spd3,
			"vh": randf_range(55.0, 125.0),
			"life": 0.52,
			"color": color
		})

func cell_to_px(cell: Vector2i) -> Vector2:
	return Vector2(
		offset_x + cell.x * CELL_SIZE + CELL_SIZE * 0.5,
		offset_y + cell.y * CELL_SIZE + CELL_SIZE * 0.5
	)

func persp_at(gy: float) -> float:
	return lerp(0.54, 1.04, clamp(gy / float(GRID_HEIGHT), 0.0, 1.0))

func project_3d(gx: float, gy: float, height_px: float = 0.0) -> Vector2:
	var t_y: float = clamp(gy / float(GRID_HEIGHT), 0.0, 1.0)
	var persp: float = lerp(0.54, 1.04, t_y)
	var center_x: float = VIEW_W * 0.5
	var norm_x: float = (gx - float(GRID_WIDTH) * 0.5) / (float(GRID_WIDTH) * 0.5)
	var half_w: float = (float(GRID_WIDTH) * CELL_SIZE * 0.5) * persp
	var px: float = center_x + norm_x * half_w
	var top_y: float = offset_y + 155.0
	var bot_y: float = offset_y + float(GRID_HEIGHT) * CELL_SIZE - 12.0
	var py: float = lerp(top_y, bot_y, pow(t_y, 1.18))
	return Vector2(px, py - height_px * persp)

func _process(delta: float) -> void:
	anim_time += delta

	var mouse_down: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if mouse_down and not mouse_was_down:
		handle_press(get_local_mouse_position())
	elif not mouse_down:
		active_dir_btn = ""
	mouse_was_down = mouse_down

	for i in range(particles.size() - 1, -1, -1):
		var p_pos: Vector2 = particles[i]["pos"]
		var p_vel: Vector2 = particles[i]["vel"]
		var p_life: float = float(particles[i]["life"])
		particles[i]["pos"] = p_pos + p_vel * delta
		particles[i]["life"] = p_life - delta
		if float(particles[i]["life"]) <= 0.0:
			particles.remove_at(i)

	for i in range(particles_3d.size() - 1, -1, -1):
		particles_3d[i]["gx"] = float(particles_3d[i]["gx"]) + float(particles_3d[i]["vgx"]) * delta
		particles_3d[i]["gy"] = float(particles_3d[i]["gy"]) + float(particles_3d[i]["vgy"]) * delta
		particles_3d[i]["vh"] = float(particles_3d[i]["vh"]) - 240.0 * delta
		particles_3d[i]["h"] = max(2.0, float(particles_3d[i]["h"]) + float(particles_3d[i]["vh"]) * delta)
		particles_3d[i]["life"] = float(particles_3d[i]["life"]) - delta
		if float(particles_3d[i]["life"]) <= 0.0:
			particles_3d.remove_at(i)

	if state == State.PLAYING and not paused:
		if bonus_active:
			bonus_timer -= delta
			if bonus_timer <= 0.0:
				bonus_active = false
				bonus_timer = 0.0

		if combo_count > 0:
			combo_timer -= delta
			if combo_timer <= 0.0:
				combo_count = 0

		move_timer += delta
		if move_timer >= move_delay:
			move_timer -= move_delay
			move_snake()

	queue_redraw()

func current_combo_mult() -> int:
	if combo_count >= 5: return 3
	if combo_count >= 2: return 2
	return 1

func move_snake() -> void:
	prev_snake = snake.duplicate()
	direction = next_direction
	var new_head: Vector2i = snake[0] + direction

	if wrap_walls:
		if new_head.x < 0: new_head.x = GRID_WIDTH - 1
		elif new_head.x >= GRID_WIDTH: new_head.x = 0
		if new_head.y < 0: new_head.y = GRID_HEIGHT - 1
		elif new_head.y >= GRID_HEIGHT: new_head.y = 0
	else:
		if new_head.x < 0 or new_head.x >= GRID_WIDTH or new_head.y < 0 or new_head.y >= GRID_HEIGHT:
			trigger_game_over()
			return

	if snake.has(new_head) or obstacles.has(new_head):
		trigger_game_over()
		return

	snake.insert(0, new_head)
	var ate_something: bool = false
	var t: Dictionary = theme()
	var food_col: Color = t["food"]
	var bonus_col: Color = t["bonus"]

	if new_head == food:
		ate_something = true
		food_eaten_count += 1
		combo_count += 1
		combo_timer = COMBO_WINDOW
		score += 10 * speed_level * current_combo_mult()
		spawn_particles(food, food_col, 14)
		play_beep(760.0 + speed_level * 40.0 + combo_count * 25.0, 0.07, -7.0)
		vibrate(35)
		move_delay = max(0.06, move_delay - 0.0025)
		spawn_food()
		if food_eaten_count % 5 == 0 and not bonus_active:
			spawn_bonus_food()

	if bonus_active and new_head == bonus_food:
		ate_something = true
		var urgency: int = 2 if bonus_timer <= 2.2 else 1
		bonus_active = false
		bonus_timer = 0.0
		score += 30 * speed_level * current_combo_mult() * urgency
		spawn_particles(bonus_food, bonus_col, 24)
		play_beep(1240.0, 0.14, -5.0)
		vibrate(75)

	if not ate_something:
		snake.pop_back()

	if score > high_score:
		high_score = score
		save_settings()

func trigger_game_over() -> void:
	state = State.GAME_OVER
	bonus_active = false
	combo_count = 0
	active_dir_btn = ""
	if score > high_score:
		high_score = score
	save_settings()
	play_beep(180.0, 0.25, -6.0)
	vibrate(200)

func try_set_dir(new_dir: Vector2i) -> void:
	if state != State.PLAYING or paused:
		return
	if new_dir == Vector2i.UP and direction != Vector2i.DOWN:
		next_direction = new_dir
	elif new_dir == Vector2i.DOWN and direction != Vector2i.UP:
		next_direction = new_dir
	elif new_dir == Vector2i.LEFT and direction != Vector2i.RIGHT:
		next_direction = new_dir
	elif new_dir == Vector2i.RIGHT and direction != Vector2i.LEFT:
		next_direction = new_dir

func speed_btn_rect(lvl: int) -> Rect2:
	var w: float = 88.0
	var gap: float = 15.0
	var total_w: float = 5.0 * w + 4.0 * gap
	var start_x: float = (VIEW_W - total_w) * 0.5
	return Rect2(start_x + (lvl - 1) * (w + gap), 530, w, 62)

func check_dir_button(pos: Vector2) -> String:
	if btn_up.has_point(pos): return "up"
	if btn_down.has_point(pos): return "down"
	if btn_left.has_point(pos): return "left"
	if btn_right.has_point(pos): return "right"
	return ""

func apply_dir_name(dir_name: String) -> void:
	match dir_name:
		"up": try_set_dir(Vector2i.UP)
		"down": try_set_dir(Vector2i.DOWN)
		"left": try_set_dir(Vector2i.LEFT)
		"right": try_set_dir(Vector2i.RIGHT)

func check_double_tap(pos: Vector2) -> bool:
	var board_rect: Rect2 = Rect2(offset_x, offset_y, GRID_WIDTH * CELL_SIZE, GRID_HEIGHT * CELL_SIZE)
	if not board_rect.has_point(pos):
		return false
	var is_double: bool = (anim_time - last_tap_time) <= DOUBLE_TAP_WINDOW and pos.distance_to(last_tap_pos) <= 90.0
	if is_double:
		last_tap_time = -10.0
		toggle_3d_mode()
		return true
	last_tap_time = anim_time
	last_tap_pos = pos
	return false

func handle_press(pos: Vector2) -> void:
	match state:
		State.SPLASH:
			if btn_splash_play.has_point(pos):
				state = State.MENU
				play_beep(520.0, 0.05, -10.0)
		State.MENU:
			if btn_ctrl_buttons.has_point(pos):
				control_mode = "buttons"
			elif btn_ctrl_swipes.has_point(pos):
				control_mode = "swipes"
			elif btn_theme.has_point(pos):
				theme_index = (theme_index + 1) % THEMES.size()
			elif btn_crt.has_point(pos):
				crt_enabled = not crt_enabled
			elif btn_mode_classic.has_point(pos):
				game_mode = "classic"
			elif btn_mode_obstacles.has_point(pos):
				game_mode = "obstacles"
			elif btn_map.has_point(pos):
				map_index = (map_index + 1) % 4
			elif btn_walls.has_point(pos):
				wrap_walls = not wrap_walls
			elif btn_sound.has_point(pos):
				sound_enabled = not sound_enabled
			elif btn_vibrate.has_point(pos):
				vibrate_enabled = not vibrate_enabled
			elif btn_menu_start.has_point(pos):
				play_beep(660.0, 0.07, -9.0)
				start_game()
				return
			else:
				for lvl in range(1, 6):
					if speed_btn_rect(lvl).has_point(pos):
						speed_level = lvl
						apply_speed_level()
			save_settings()
			play_beep(520.0, 0.04, -10.0)
		State.PLAYING:
			if btn_pause.has_point(pos):
				paused = not paused
				active_dir_btn = ""
				return
			if btn_toggle_3d.has_point(pos):
				toggle_3d_mode()
				return
			if btn_to_menu.has_point(pos):
				state = State.MENU
				paused = false
				active_dir_btn = ""
				return
			if paused:
				if btn_resume.has_point(pos): paused = false
				elif btn_overlay_sound.has_point(pos):
					sound_enabled = not sound_enabled
					save_settings()
				elif btn_overlay_vib.has_point(pos):
					vibrate_enabled = not vibrate_enabled
					save_settings()
				elif btn_overlay_menu.has_point(pos):
					state = State.MENU
					paused = false
				return
			if control_mode == "buttons":
				var d: String = check_dir_button(pos)
				if d != "":
					active_dir_btn = d
					apply_dir_name(d)
					return
			# Двойное нажатие по игровому полю переключает 2D <-> 3D
			check_double_tap(pos)
		State.GAME_OVER:
			if btn_restart.has_point(pos): start_game()
			elif btn_gameover_menu.has_point(pos): state = State.MENU

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_up"): try_set_dir(Vector2i.UP)
	elif event.is_action_pressed("ui_down"): try_set_dir(Vector2i.DOWN)
	elif event.is_action_pressed("ui_left"): try_set_dir(Vector2i.LEFT)
	elif event.is_action_pressed("ui_right"): try_set_dir(Vector2i.RIGHT)
	elif event.is_action_pressed("ui_cancel") and state == State.PLAYING:
		paused = not paused
	elif event.is_action_pressed("ui_accept"):
		if state == State.SPLASH: state = State.MENU
		elif state == State.MENU or state == State.GAME_OVER: start_game()

	if event is InputEventMouseMotion and active_dir_btn != "" and state == State.PLAYING and control_mode == "buttons":
		var d: String = check_dir_button(get_local_mouse_position())
		if d != "" and d != active_dir_btn:
			active_dir_btn = d
			apply_dir_name(d)

	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			touch_start = st.position
			handle_press(st.position)
		else:
			active_dir_btn = ""
			if state == State.PLAYING and not paused and control_mode == "swipes":
				var swipe: Vector2 = st.position - touch_start
				if swipe.length() > 30:
					if abs(swipe.x) > abs(swipe.y):
						try_set_dir(Vector2i.RIGHT if swipe.x > 0 else Vector2i.LEFT)
					else:
						try_set_dir(Vector2i.DOWN if swipe.y > 0 else Vector2i.UP)
	elif event is InputEventScreenDrag and state == State.PLAYING and not paused and control_mode == "buttons":
		var sd: InputEventScreenDrag = event
		var d: String = check_dir_button(sd.position)
		if d != "" and d != active_dir_btn:
			active_dir_btn = d
			apply_dir_name(d)

func draw_button(rect: Rect2, label: String, active: bool = false, font_size: int = 24) -> void:
	var t: Dictionary = theme()
	var fill: Color = t["btn_active"] if active else t["btn_bg"]
	var border: Color = t["btn_border"]
	var text_col: Color = t["text"]
	draw_rect(rect, fill, true)
	draw_rect(rect, border, false, 3.0)
	draw_centered_text(label, rect.position.y + rect.size.y * 0.64, font_size, text_col, rect.position.x + rect.size.x * 0.5)

func draw_centered_text(text: String, y: float, size: int, color: Color, center_x: float = VIEW_W * 0.5) -> void:
	var font: Font = ThemeDB.fallback_font
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size).x
	draw_string(font, Vector2(center_x - w * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func draw_3d_box(gx: float, gy: float, w: float, d: float, h: float, top_col: Color, side_col: Color, border_col: Color) -> void:
	var x0: float = gx
	var x1: float = gx + w
	var y0: float = gy
	var y1: float = gy + d

	var b_bl: Vector2 = project_3d(x0, y1, 0.0)
	var b_br: Vector2 = project_3d(x1, y1, 0.0)
	var b_tl: Vector2 = project_3d(x0, y0, 0.0)
	var b_tr: Vector2 = project_3d(x1, y0, 0.0)

	var t_bl: Vector2 = project_3d(x0, y1, h)
	var t_br: Vector2 = project_3d(x1, y1, h)
	var t_tl: Vector2 = project_3d(x0, y0, h)
	var t_tr: Vector2 = project_3d(x1, y0, h)

	var side_dark: Color = side_col.darkened(0.24)
	draw_colored_polygon(PackedVector2Array([b_bl, b_br, t_br, t_bl]), side_col)
	if gx + w * 0.5 > float(GRID_WIDTH) * 0.5:
		draw_colored_polygon(PackedVector2Array([b_tl, b_bl, t_bl, t_tl]), side_dark)
	else:
		draw_colored_polygon(PackedVector2Array([b_tr, b_br, t_br, t_tr]), side_dark)
	draw_colored_polygon(PackedVector2Array([t_tl, t_tr, t_br, t_bl]), top_col)
	draw_polyline(PackedVector2Array([t_tl, t_tr, t_br, t_bl, t_tl]), border_col, 1.8)

func draw_3d_scene() -> void:
	var t: Dictionary = theme()
	var grid_col: Color = t["grid"]
	var border_col: Color = t["border"]
	var head_col: Color = t["head"]
	var body_col: Color = t["body"]
	var outline_col: Color = t["outline"]
	var food_col: Color = t["food"]
	var bonus_col: Color = t["bonus"]
	var obs_col: Color = t["obs"]
	var obs_border_col: Color = t["obs_border"]
	var muted_col: Color = t["muted"]

	# Горизонт и звёзды над 3D-ареной
	var horizon_y: float = offset_y + 155.0
	draw_rect(Rect2(0.0, 140.0, VIEW_W, horizon_y - 140.0), grid_col.darkened(0.65), true)
	for i in range(stars_3d.size()):
		var sp: Vector2 = stars_3d[i]
		var twinkle: float = 0.25 + 0.55 * abs(sin(anim_time * 1.8 + float(i) * 0.9))
		draw_circle(sp, 1.6 if i % 3 != 0 else 2.6, Color(head_col.r, head_col.g, head_col.b, twinkle))
	# Неоновое свечение линии горизонта
	draw_line(Vector2(0.0, horizon_y), Vector2(VIEW_W, horizon_y), Color(border_col.r, border_col.g, border_col.b, 0.45), 6.0)
	draw_line(Vector2(0.0, horizon_y), Vector2(VIEW_W, horizon_y), head_col.darkened(0.2), 1.5)

	# Пол арены в перспективе
	var fl_tl: Vector2 = project_3d(0.0, 0.0, 0.0)
	var fl_tr: Vector2 = project_3d(GRID_WIDTH, 0.0, 0.0)
	var fl_br: Vector2 = project_3d(GRID_WIDTH, GRID_HEIGHT, 0.0)
	var fl_bl: Vector2 = project_3d(0.0, GRID_HEIGHT, 0.0)
	draw_colored_polygon(PackedVector2Array([fl_tl, fl_tr, fl_br, fl_bl]), grid_col.darkened(0.38))

	# Сетка пола
	for x in range(GRID_WIDTH + 1):
		draw_line(project_3d(x, 0.0, 0.0), project_3d(x, GRID_HEIGHT, 0.0), grid_col.lightened(0.15), 1.1)
	for y in range(GRID_HEIGHT + 1):
		draw_line(project_3d(0.0, y, 0.0), project_3d(GRID_WIDTH, y, 0.0), grid_col.lightened(0.15), 1.1)

	# 3D-бортики (задняя, левая и правая стены)
	var wall_h: float = 30.0
	var wt_tl: Vector2 = project_3d(0.0, 0.0, wall_h)
	var wt_tr: Vector2 = project_3d(GRID_WIDTH, 0.0, wall_h)
	var wt_bl: Vector2 = project_3d(0.0, GRID_HEIGHT, wall_h)
	var wt_br: Vector2 = project_3d(GRID_WIDTH, GRID_HEIGHT, wall_h)
	draw_colored_polygon(PackedVector2Array([fl_tl, fl_tr, wt_tr, wt_tl]), border_col.darkened(0.25))
	draw_colored_polygon(PackedVector2Array([fl_tl, fl_bl, wt_bl, wt_tl]), border_col.darkened(0.45))
	draw_colored_polygon(PackedVector2Array([fl_tr, fl_br, wt_br, wt_tr]), border_col.darkened(0.45))
	draw_line(wt_tl, wt_tr, head_col.darkened(0.25), 2.5)
	draw_line(wt_tl, wt_bl, border_col.lightened(0.25), 2.2)
	draw_line(wt_tr, wt_br, border_col.lightened(0.25), 2.2)
	draw_polyline(PackedVector2Array([fl_tl, fl_tr, fl_br, fl_bl, fl_tl]), border_col.lightened(0.1), 3.0)

	# Плавные позиции сегментов змейки
	var prog: float = clamp(move_timer / move_delay, 0.0, 1.0)
	if state == State.GAME_OVER or paused:
		prog = 1.0
	var snake_gpos: Array[Vector2] = []
	for i in range(snake.size()):
		var curr: Vector2i = snake[i]
		var prev: Vector2i = prev_snake[min(i, prev_snake.size() - 1)] if prev_snake.size() > 0 else curr
		var gx: float = float(curr.x)
		var gy: float = float(curr.y)
		if abs(curr.x - prev.x) <= 1 and abs(curr.y - prev.y) <= 1:
			gx = lerp(float(prev.x), float(curr.x), prog)
			gy = lerp(float(prev.y), float(curr.y), prog)
		snake_gpos.append(Vector2(gx + 0.5, gy + 0.5))

	# Сначала рисуем тени на полу
	for p3 in snake_gpos:
		var sh: Vector2 = project_3d(p3.x, p3.y, 0.0)
		var r_sh: float = 17.5 * persp_at(p3.y)
		draw_circle(sh, r_sh, Color(0, 0, 0, 0.34))

	# Соединительные цилиндры между соседними сегментами (чтобы змейка была гладкой)
	for i in range(snake_gpos.size() - 1):
		var a: Vector2 = snake_gpos[i]
		var b: Vector2 = snake_gpos[i + 1]
		if a.distance_to(b) <= 1.6:
			var avg_p: float = persp_at((a.y + b.y) * 0.5)
			var pa_top: Vector2 = project_3d(a.x, a.y, 16.0)
			var pb_top: Vector2 = project_3d(b.x, b.y, 16.0)
			var pa_bot: Vector2 = project_3d(a.x, a.y, 7.0)
			var pb_bot: Vector2 = project_3d(b.x, b.y, 7.0)
			draw_line(pa_bot, pb_bot, outline_col, 31.0 * avg_p, true)
			draw_line(pa_top, pb_top, body_col, 26.0 * avg_p, true)

	# Сортируем все объёмные объекты по глубине
	var draw_list: Array[Dictionary] = []
	for obs in obstacles:
		draw_list.append({"y": float(obs.y) + 0.5, "type": "obs", "pos": obs})
	draw_list.append({"y": float(food.y) + 0.5, "type": "food", "pos": food})
	if bonus_active:
		draw_list.append({"y": float(bonus_food.y) + 0.5, "type": "bonus", "pos": bonus_food})
	for i in range(snake_gpos.size()):
		draw_list.append({"y": snake_gpos[i].y, "type": "snake", "gp": snake_gpos[i], "is_head": i == 0})
	for p in particles_3d:
		draw_list.append({"y": float(p["gy"]), "type": "part", "p": p})

	draw_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))

	var pulse: float = 1.0 + 0.14 * sin(anim_time * 6.0)
	for item in draw_list:
		match String(item["type"]):
			"obs":
				var o: Vector2i = item["pos"]
				draw_3d_box(o.x + 0.06, o.y + 0.06, 0.88, 0.88, 36.0, obs_col.lightened(0.14), obs_col.darkened(0.28), obs_border_col)
			"food":
				var f: Vector2i = item["pos"]
				var f_h: float = 17.0 + 5.0 * sin(anim_time * 5.0)
				var fc_base: Vector2 = project_3d(f.x + 0.5, f.y + 0.5, 0.0)
				var fc_top: Vector2 = project_3d(f.x + 0.5, f.y + 0.5, f_h)
				var fp: float = persp_at(f.y + 0.5)
				var rad: float = 15.0 * fp * pulse
				draw_circle(fc_base, rad * (0.95 - f_h * 0.01), Color(0, 0, 0, 0.36))
				draw_circle(fc_top, rad * 1.45, Color(food_col.r, food_col.g, food_col.b, 0.24))
				draw_circle(fc_top, rad, food_col)
				draw_circle(fc_top + Vector2(-rad * 0.3, -rad * 0.3), rad * 0.32, Color(1, 1, 1, 0.72))
			"bonus":
				var b: Vector2i = item["pos"]
				var b_h: float = 24.0 + 7.0 * sin(anim_time * 8.0)
				var bc_base: Vector2 = project_3d(b.x + 0.5, b.y + 0.5, 0.0)
				var bc_top: Vector2 = project_3d(b.x + 0.5, b.y + 0.5, b_h)
				var bp: float = persp_at(b.y + 0.5)
				var brad: float = 21.0 * bp * (1.0 + 0.16 * sin(anim_time * 9.0))
				draw_circle(bc_base, brad * 0.9, Color(0, 0, 0, 0.4))
				draw_circle(bc_top, brad * 1.5, Color(bonus_col.r, bonus_col.g, bonus_col.b, 0.28))
				draw_circle(bc_top, brad, bonus_col)
				draw_circle(bc_top, brad * 0.36, Color.WHITE)
			"snake":
				var gp: Vector2 = item["gp"]
				var is_head: bool = bool(item["is_head"])
				var sp: float = persp_at(gp.y)
				var r: float = (18.5 if is_head else 16.0) * sp
				var bot: Vector2 = project_3d(gp.x, gp.y, 7.0)
				var top: Vector2 = project_3d(gp.x, gp.y, 17.5 if is_head else 15.5)
				# Объёмный нижний контур-сфера + верхняя сфера + блик
				draw_circle(bot, r, outline_col)
				draw_circle(top, r * 0.96, head_col if is_head else body_col)
				draw_circle(top + Vector2(-r * 0.28, -r * 0.3), r * 0.28, Color(1, 1, 1, 0.35 if is_head else 0.22))
				if is_head:
					var dv: Vector2 = Vector2(direction.x, direction.y)
					var perp: Vector2 = Vector2(-dv.y, dv.x)
					if int(anim_time * 1.6) % 3 == 0:
						var t_base: Vector2 = project_3d(gp.x + dv.x * 0.42, gp.y + dv.y * 0.42, 16.0)
						var t_tip: Vector2 = project_3d(gp.x + dv.x * 0.85, gp.y + dv.y * 0.85, 14.0)
						draw_line(t_base, t_tip, food_col, 3.0 * sp)
					var eye1: Vector2 = project_3d(gp.x + dv.x * 0.16 + perp.x * 0.2, gp.y + dv.y * 0.16 + perp.y * 0.2, 22.0)
					var eye2: Vector2 = project_3d(gp.x + dv.x * 0.16 - perp.x * 0.2, gp.y + dv.y * 0.16 - perp.y * 0.2, 22.0)
					draw_circle(eye1, 4.0 * sp, Color.BLACK)
					draw_circle(eye2, 4.0 * sp, Color.BLACK)
					draw_circle(eye1 + Vector2(-1.0, -1.0), 1.4 * sp, Color.WHITE)
					draw_circle(eye2 + Vector2(-1.0, -1.0), 1.4 * sp, Color.WHITE)
			"part":
				var p: Dictionary = item["p"]
				var alpha: float = clamp(float(p["life"]) / 0.52, 0.0, 1.0)
				var pc: Vector2 = project_3d(float(p["gx"]), float(p["gy"]), float(p["h"]))
				var pcol: Color = p["color"]
				draw_circle(pc, 6.5 * persp_at(float(p["gy"])) * alpha, Color(pcol.r, pcol.g, pcol.b, alpha))

	draw_centered_text("2x ТАП ПО ПОЛЮ — 2D / 3D", offset_y + GRID_HEIGHT * CELL_SIZE + 22.0, 17, muted_col)

func draw_smooth_snake() -> void:
	var t: Dictionary = theme()
	var outline_col: Color = t["outline"]
	var body_col: Color = t["body"]
	var head_col: Color = t["head"]
	var food_col: Color = t["food"]
	var bg_col: Color = t["bg"]

	var prog: float = clamp(move_timer / move_delay, 0.0, 1.0)
	if state == State.GAME_OVER or paused:
		prog = 1.0

	var pts: Array[Vector2] = []
	for i in range(snake.size()):
		var curr: Vector2i = snake[i]
		var prev: Vector2i = prev_snake[min(i, prev_snake.size() - 1)] if prev_snake.size() > 0 else curr
		if abs(curr.x - prev.x) > 1 or abs(curr.y - prev.y) > 1:
			pts.append(cell_to_px(curr))
		else:
			pts.append(cell_to_px(prev).lerp(cell_to_px(curr), prog))

	var body_radius: float = CELL_SIZE * 0.44
	var outline_radius: float = body_radius + 3.0

	for i in range(pts.size() - 1):
		if pts[i].distance_to(pts[i + 1]) <= CELL_SIZE * 1.6:
			draw_line(pts[i], pts[i + 1], outline_col, outline_radius * 2.0, true)
	for p in pts:
		draw_circle(p, outline_radius, outline_col)

	for i in range(pts.size() - 1):
		if pts[i].distance_to(pts[i + 1]) <= CELL_SIZE * 1.6:
			draw_line(pts[i], pts[i + 1], body_col, body_radius * 2.0, true)
	for i in range(pts.size() - 1, -1, -1):
		var col: Color = head_col if i == 0 else body_col
		draw_circle(pts[i], body_radius * (1.06 if i == 0 else 1.0), col)

	if pts.size() > 0:
		var head: Vector2 = pts[0]
		var dir_v: Vector2 = Vector2(direction.x, direction.y)
		var perp: Vector2 = Vector2(-dir_v.y, dir_v.x)
		if int(anim_time * 1.6) % 3 == 0:
			var base: Vector2 = head + dir_v * (body_radius * 0.9)
			var mid: Vector2 = base + dir_v * 11.0
			draw_line(base, mid, food_col, 3.0)
			draw_line(mid, mid + dir_v * 6.0 + perp * 4.5, food_col, 2.0)
			draw_line(mid, mid + dir_v * 6.0 - perp * 4.5, food_col, 2.0)
		var eye1: Vector2 = head + dir_v * 6.0 + perp * 7.0
		var eye2: Vector2 = head + dir_v * 6.0 - perp * 7.0
		draw_circle(eye1, 4.5, bg_col)
		draw_circle(eye2, 4.5, bg_col)
		draw_circle(eye1 + dir_v * 1.2, 1.8, Color.WHITE)
		draw_circle(eye2 + dir_v * 1.2, 1.8, Color.WHITE)

func _draw() -> void:
	var t: Dictionary = theme()
	var bg_col: Color = t["bg"]
	var grid_col: Color = t["grid"]
	var border_col: Color = t["border"]
	var head_col: Color = t["head"]
	var body_col: Color = t["body"]
	var food_col: Color = t["food"]
	var bonus_col: Color = t["bonus"]
	var obs_col: Color = t["obs"]
	var obs_border_col: Color = t["obs_border"]
	var text_col: Color = t["text"]
	var muted_col: Color = t["muted"]
	var theme_name: String = String(t["name"])

	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), bg_col)

	match state:
		State.SPLASH:
			for x in range(0, int(VIEW_W), 48):
				draw_line(Vector2(x, 0), Vector2(x, VIEW_H), grid_col, 1.0)
			for y in range(0, int(VIEW_H), 48):
				draw_line(Vector2(0, y), Vector2(VIEW_W, y), grid_col, 1.0)
			draw_circle(Vector2(VIEW_W * 0.5, 490), 210, Color(body_col.r, body_col.g, body_col.b, 0.11 + 0.03 * sin(anim_time * 2.5)))
			draw_centered_text("Nokia Snake", 490, 84, head_col)
			draw_centered_text("By Ruslan", 550, 30, muted_col)
			draw_button(btn_splash_play, "ИГРАТЬ", true, 34)

		State.MENU:
			draw_centered_text("НАСТРОЙКИ", 125, 52, head_col)
			draw_centered_text("РЕКОРД: %d" % high_score, 185, 26, muted_col)

			draw_centered_text("УПРАВЛЕНИЕ", 272, 24, text_col)
			draw_button(btn_ctrl_buttons, "КНОПКИ", control_mode == "buttons", 23)
			draw_button(btn_ctrl_swipes, "СВАЙПЫ", control_mode == "swipes", 23)

			draw_centered_text("СТИЛЬ И ЭКРАН", 398, 24, text_col)
			draw_button(btn_theme, "ТЕМА: %s" % theme_name, true, 22)
			draw_button(btn_crt, "CRT: ВКЛ" if crt_enabled else "CRT: ВЫКЛ", crt_enabled, 22)

			draw_centered_text("СКОРОСТЬ ЗМЕЙКИ", 508, 24, text_col)
			for lvl in range(1, 6):
				draw_button(speed_btn_rect(lvl), str(lvl), speed_level == lvl, 28)

			draw_centered_text("РЕЖИМ ИГРЫ", 624, 24, text_col)
			draw_button(btn_mode_classic, "КЛАССИКА", game_mode == "classic", 22)
			draw_button(btn_mode_obstacles, "ПРЕПЯТСТВИЯ", game_mode == "obstacles", 21)
			if game_mode == "obstacles":
				draw_button(btn_map, "КАРТА: %s" % map_name(), true, 21)

			draw_button(btn_walls, "СТЕНЫ: ПРОХОД (НЕТ)" if wrap_walls else "СТЕНЫ: СМЕРТЬ (ДА)", wrap_walls, 22)
			draw_button(btn_sound, "ЗВУК: ВКЛ" if sound_enabled else "ЗВУК: ВЫКЛ", sound_enabled, 21)
			draw_button(btn_vibrate, "ВИБРО: ВКЛ" if vibrate_enabled else "ВИБРО: ВЫКЛ", vibrate_enabled, 21)
			draw_button(btn_menu_start, "СТАРТ", true, 34)

		State.PLAYING, State.GAME_OVER:
			draw_button(btn_to_menu, "МЕНЮ", false, 22)
			draw_button(btn_toggle_3d, "3D" if not is_3d_mode else "2D", is_3d_mode, 24)
			draw_button(btn_pause, "▶" if paused else "II", paused, 26)
			var mult: int = current_combo_mult()
			var hdr: String = "СЧЁТ: %d  РЕКОРД: %d" % [score, high_score]
			if mult > 1:
				hdr += "  x%d" % mult
			draw_centered_text(hdr, 112, 24, text_col)

			var board_w: float = GRID_WIDTH * CELL_SIZE
			var board_h: float = GRID_HEIGHT * CELL_SIZE
			if bonus_active:
				var ratio: float = clamp(bonus_timer / BONUS_DURATION, 0.0, 1.0)
				draw_rect(Rect2(offset_x, offset_y - 22, board_w, 12), grid_col, true)
				draw_rect(Rect2(offset_x, offset_y - 22, board_w * ratio, 12), bonus_col, true)
			else:
				var left_to_bonus: int = 5 - (food_eaten_count % 5)
				draw_centered_text("БОНУС x3 ЧЕРЕЗ: %d" % left_to_bonus, offset_y - 10, 19, bonus_col)

			if is_3d_mode:
				draw_3d_scene()
			else:
				draw_rect(Rect2(offset_x - 4, offset_y - 4, board_w + 8, board_h + 8), border_col, false, 4.0)

				for x in range(GRID_WIDTH + 1):
					draw_line(Vector2(offset_x + x * CELL_SIZE, offset_y), Vector2(offset_x + x * CELL_SIZE, offset_y + board_h), grid_col, 1.0)
				for y in range(GRID_HEIGHT + 1):
					draw_line(Vector2(offset_x, offset_y + y * CELL_SIZE), Vector2(offset_x + board_w, offset_y + y * CELL_SIZE), grid_col, 1.0)

				for obs in obstacles:
					var rect: Rect2 = Rect2(offset_x + obs.x * CELL_SIZE + 3, offset_y + obs.y * CELL_SIZE + 3, CELL_SIZE - 6, CELL_SIZE - 6)
					draw_rect(rect, obs_col, true)
					draw_rect(rect, obs_border_col, false, 2.5)

				var pulse: float = 1.0 + 0.1 * sin(anim_time * 6.0)
				var food_c: Vector2 = cell_to_px(food)
				draw_circle(food_c, CELL_SIZE * 0.56 * pulse, Color(food_col.r, food_col.g, food_col.b, 0.25))
				draw_circle(food_c, CELL_SIZE * 0.36 * pulse, food_col)

				if bonus_active:
					var bpulse: float = 1.0 + 0.16 * sin(anim_time * 9.0)
					var bonus_c: Vector2 = cell_to_px(bonus_food)
					draw_circle(bonus_c, CELL_SIZE * 0.92 * bpulse, Color(bonus_col.r, bonus_col.g, bonus_col.b, 0.25))
					draw_circle(bonus_c, CELL_SIZE * 0.64 * bpulse, bonus_col)
					draw_circle(bonus_c, CELL_SIZE * 0.22, Color.WHITE)

				draw_smooth_snake()

				for p in particles:
					var alpha: float = clamp(float(p["life"]) / 0.42, 0.0, 1.0)
					var p_pos: Vector2 = p["pos"]
					var pcol: Color = p["color"]
					draw_circle(p_pos, 5.5 * alpha, Color(pcol.r, pcol.g, pcol.b, alpha))

			if control_mode == "buttons":
				draw_button(btn_up, "▲", active_dir_btn == "up", 30)
				draw_button(btn_down, "▼", active_dir_btn == "down", 30)
				draw_button(btn_left, "◀", active_dir_btn == "left", 30)
				draw_button(btn_right, "▶", active_dir_btn == "right", 30)
			else:
				draw_centered_text("УПРАВЛЕНИЕ СВАЙПАМИ", 1120, 26, muted_col)

			if paused and state == State.PLAYING:
				draw_rect(Rect2(offset_x, offset_y, board_w, board_h), Color(0, 0, 0, 0.62), true)
				draw_centered_text("ПАУЗА", 415, 58, head_col)
				draw_button(btn_resume, "ПРОДОЛЖИТЬ", true, 26)
				draw_button(btn_overlay_sound, "ЗВУК" if sound_enabled else "ТИХО", sound_enabled, 20)
				draw_button(btn_overlay_vib, "ВИБРО" if vibrate_enabled else "БЕЗ ВИБРО", vibrate_enabled, 20)
				draw_button(btn_overlay_menu, "В МЕНЮ", false, 26)

			if state == State.GAME_OVER:
				draw_rect(Rect2(offset_x, offset_y, board_w, board_h), Color(0, 0, 0, 0.68), true)
				draw_centered_text("ИГРА ОКОНЧЕНА", 440, 48, Color("ff6b6b"))
				draw_centered_text("Ваш счёт: %d" % score, 520, 34, text_col)
				draw_button(btn_restart, "ИГРАТЬ СНОВА", true, 30)
				draw_button(btn_gameover_menu, "В МЕНЮ", false, 28)

	if crt_enabled:
		var scan_col: Color = Color(0, 0, 0, 0.14)
		for y in range(0, int(VIEW_H), 6):
			draw_line(Vector2(0, y), Vector2(VIEW_W, y), scan_col, 2.0)
