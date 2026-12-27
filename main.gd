extends Node2D

const GRID_WIDTH: int = 18
const GRID_HEIGHT: int = 24
const CELL_SIZE: int = 36
const VIEW_W: float = 720.0
const VIEW_H: float = 1280.0

var offset_x: float = 0.0
var offset_y: float = 0.0
var safe_top: float = 0.0

enum State { SPLASH, MENU, SETTINGS, SHOP, DONATE, PLAYING, GAME_OVER, VICTORY }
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
		"btn_bg": Color(0.09, 0.16, 0.12, 0.90),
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
		"btn_bg": Color(0.06, 0.14, 0.26, 0.90),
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

# ---------- ДОНАТ-ПАКИ (сбалансированы под цены магазина) ----------
const SHOP_PACKS: Array[Dictionary] = [
	{"id": "pack_300",   "coins": 300,   "price": "$1.25",  "tag": "СТАРТ"},
	{"id": "pack_800",   "coins": 800,   "price": "$2.99",  "tag": "ВЫГОДНО"},
	{"id": "pack_2200",  "coins": 2200,  "price": "$6.99",  "tag": "ХИТ"},
	{"id": "pack_5500",  "coins": 5500,  "price": "$14.99", "tag": "МЕГА"},
	{"id": "pack_10000", "coins": 10000, "price": "$24.99", "tag": "КОРОЛЬ"},
]

# ---------- КАТАЛОГ МАГАЗИНА (цены x3 для долгого интереса) ----------
const SHOP_CATEGORIES: Array[String] = ["snake", "food", "bonus", "trail", "map2d", "map3d"]
const SHOP_CAT_LABELS: Array[String] = ["ЗМЕИ", "ЕДА", "БОНУС", "СЛЕДЫ", "2D", "3D"]

const SHOP_ITEMS: Dictionary = {
	"snake": [
		{"id": "default", "name": "КЛАССИК", "desc": "Без бонусов • HP: 0", "price": 0, "hp": 0},
		{"id": "fire", "name": "ОГНЕННАЯ", "desc": "Пламя и рожки • +1 бонус • HP: 1", "price": 450, "hp": 1, "head": Color("ffe066"), "body": Color("ff5722"), "outline": Color("7f1d1d")},
		{"id": "ice", "name": "ЛЕДЯНАЯ", "desc": "Кристаллы • -35% ускор. • HP: 1", "price": 660, "hp": 1, "head": Color("e0f7fa"), "body": Color("00bcd4"), "outline": Color("004d61")},
		{"id": "toxic", "name": "ТОКСИК", "desc": "Пузыри • комбо +1.2с • HP: 1", "price": 900, "hp": 1, "head": Color("d4ff00"), "body": Color("76ff03"), "outline": Color("1b5e20")},
		{"id": "amethyst", "name": "АМЕТИСТ", "desc": "Шипы • бонус чаще • HP: 2", "price": 1200, "hp": 2, "head": Color("f3e5f5"), "body": Color("ab47bc"), "outline": Color("4a148c")},
		{"id": "sakura", "name": "САКУРА", "desc": "Цветы • +1 к еде • HP: 2", "price": 1500, "hp": 2, "head": Color("ffdde1"), "body": Color("ff6b9d"), "outline": Color("880e4f")},
		{"id": "cyber", "name": "КИБЕР-ХРОМ", "desc": "Неон • бонус +2.5с • HP: 2", "price": 1900, "hp": 2, "head": Color("80ffea"), "body": Color("ff2e93"), "outline": Color("311b92")},
		{"id": "dragon", "name": "ДРАКОН", "desc": "Крылья • +2 бонус • HP: 2", "price": 2400, "hp": 2, "head": Color("ff8a65"), "body": Color("c62828"), "outline": Color("4a0000")},
		{"id": "galaxy", "name": "ГАЛАКТИКА", "desc": "Звёзды • комбо +2с • HP: 3", "price": 3200, "hp": 3, "head": Color("b388ff"), "body": Color("311b92"), "outline": Color("12005e")},
		{"id": "gold", "name": "ЗОЛОТАЯ", "desc": "Корона • x1.5 очки • HP: 3", "price": 4500, "hp": 3, "head": Color("fff59d"), "body": Color("d4af37"), "outline": Color("5c4308")},
	],
	"food": [
		{"id": "default", "name": "ЯБЛОКО (ШАР)", "price": 0, "bonus_pts": 0},
		{"id": "berry", "name": "ЯГОДА  (+1)", "price": 200, "color": Color("c56cf0"), "bonus_pts": 1},
		{"id": "cherry", "name": "ВИШНЯ  (+1)", "price": 320, "color": Color("ff2e63"), "bonus_pts": 1},
		{"id": "melon", "name": "АРБУЗ  (+2)", "price": 480, "color": Color("ff5252"), "bonus_pts": 2},
		{"id": "gem", "name": "КРИСТАЛЛ  (+2)", "price": 660, "color": Color("00e5ff"), "bonus_pts": 2},
		{"id": "bolt", "name": "МОЛНИЯ  (+3)", "price": 900, "color": Color("ffe600"), "bonus_pts": 3},
		{"id": "star", "name": "ЗВЕЗДА  (+4)", "price": 1250, "color": Color("ff9f1a"), "bonus_pts": 4},
		{"id": "pizza", "name": "ПИЦЦА  (+5)", "price": 1550, "color": Color("ffb300"), "bonus_pts": 5},
		{"id": "heart", "name": "СЕРДЦЕ  (+6)", "price": 1900, "color": Color("ff3b8d"), "bonus_pts": 6},
		{"id": "rainbow", "name": "РАДУГА  (+8)", "price": 2500, "color": Color("00e5ff"), "bonus_pts": 8},
	],
	"bonus": [
		{"id": "default", "name": "СФЕРА", "price": 0, "bonus_pts": 0},
		{"id": "diamond", "name": "АЛМАЗ  (+3)", "price": 500, "color": Color("7efff5"), "bonus_pts": 3},
		{"id": "coin", "name": "МОНЕТА  (+4)", "price": 720, "color": Color("ffca28"), "bonus_pts": 4},
		{"id": "crown", "name": "КОРОНА  (+6)", "price": 1100, "color": Color("ffd700"), "bonus_pts": 6},
		{"id": "trophy", "name": "КУБОК  (+8)", "price": 1600, "color": Color("ffe082"), "bonus_pts": 8},
		{"id": "meteor", "name": "МЕТЕОРИТ  (+10)", "price": 2200, "color": Color("ff6e40"), "bonus_pts": 10},
	],
	"trail": [
		{"id": "default", "name": "НЕТ", "desc": "Без следа за хвостом", "price": 0},
		{"id": "fire", "name": "ОГОНЬ", "desc": "Живые языки пламени", "price": 420, "color": Color("ff6d00")},
		{"id": "ice", "name": "ЛЁД", "desc": "Кристаллы и снежинки", "price": 580, "color": Color("80deea")},
		{"id": "smoke", "name": "ПАР / ДЫМ", "desc": "Клубы мягкого пара", "price": 720, "color": Color("cfd8dc")},
		{"id": "electric", "name": "МОЛНИИ", "desc": "Электрические разряды", "price": 950, "color": Color("40c4ff")},
		{"id": "petals", "name": "ЛЕПЕСТКИ", "desc": "Лепестки сакуры", "price": 1150, "color": Color("ff80ab")},
		{"id": "stardust", "name": "ЗВЁЗДЫ", "desc": "Мерцающие звёздочки", "price": 1400, "color": Color("ffe57f")},
	],
	"map2d": [
		{"id": "default", "name": "СТАНДАРТ", "desc": "Классическая сетка", "price": 0},
		{"id": "neon_grid", "name": "НЕОН-СЕТКА", "desc": "Пульс • комбо +10%", "price": 500, "bg": Color("061714"), "grid": Color("1f4f42"), "border": Color("00ffaa")},
		{"id": "desert", "name": "ПУСТЫНЯ", "desc": "Барханы • +1 бонус", "price": 750, "bg": Color("2e2214"), "grid": Color("42311d"), "border": Color("c29b61")},
		{"id": "arctic", "name": "АРКТИКА", "desc": "Снег • -20% ускор.", "price": 1000, "bg": Color("0d1f2d"), "grid": Color("1f3f57"), "border": Color("a8e6ff")},
		{"id": "blood_moon", "name": "КРОВАВАЯ ЛУНА", "desc": "Луна • x1.2 к еде", "price": 1350, "bg": Color("1c080c"), "grid": Color("381018"), "border": Color("ff3b5c")},
		{"id": "emerald", "name": "ИЗУМРУД", "desc": "Плитки • бонус чаще", "price": 1800, "bg": Color("071c15"), "grid": Color("113d2e"), "border": Color("2ecc71")},
	],
	"map3d": [
		{"id": "default", "name": "КОСМОС", "desc": "Звёздный горизонт", "price": 0},
		{"id": "cyber", "name": "КИБЕРПАНК", "desc": "Город • бонус +1.5с", "price": 700, "sky": Color("1a0626"), "horizon": Color("ff2e93"), "floor": Color("12041c")},
		{"id": "lava", "name": "ЛАВА", "desc": "Вулканы • +1 к еде", "price": 980, "sky": Color("240904"), "horizon": Color("ff5722"), "floor": Color("1a0704")},
		{"id": "ocean", "name": "ОКЕАН", "desc": "Пузырьки • плавнее", "price": 1300, "sky": Color("031926"), "horizon": Color("00e5ff"), "floor": Color("04131c")},
		{"id": "toxic_city", "name": "ТОКСИК-СИТИ", "desc": "Заводы • комбо +0.8с", "price": 1650, "sky": Color("0f1c05"), "horizon": Color("aeea00"), "floor": Color("0a1403")},
		{"id": "sunset", "name": "ЗАКАТ", "desc": "Горы • x1.25 в 3D", "price": 2200, "sky": Color("2e112d"), "horizon": Color("ff9e00"), "floor": Color("1a0b1e")},
	]
}

var owned_items: Dictionary = {
	"snake": ["default"],
	"food": ["default"],
	"bonus": ["default"],
	"trail": ["default"],
	"map2d": ["default"],
	"map3d": ["default"],
}
var equipped_items: Dictionary = {
	"snake": "default",
	"food": "default",
	"bonus": "default",
	"trail": "default",
	"map2d": "default",
	"map3d": "default",
}
var shop_cat_index: int = 0
var shop_scroll: float = 0.0
var shop_scroll_vel: float = 0.0
var shop_dragging: bool = false
var shop_drag_moved: float = 0.0
var shop_drag_last_y: float = 0.0

var last_daily_date: String = ""
var daily_streak: int = 0
var daily_msg_timer: float = 0.0
var daily_msg_text: String = ""

var demo_snake: Array[Vector2] = []
var demo_target: Vector2 = Vector2(520, 320)
var demo_dir: Vector2 = Vector2.RIGHT

var coins: int = 0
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
const COMBO_WINDOW: float = 3.8

var score: int = 0
var paused: bool = false
var move_timer: float = 0.0
var move_delay: float = 0.145
var anim_time: float = 0.0
var touch_start: Vector2 = Vector2.ZERO
var active_dir_btn: String = ""
var mouse_was_down: bool = false

var last_press_time: float = -10.0
var last_tap_time: float = -10.0
var last_tap_pos: Vector2 = Vector2.ZERO
const DOUBLE_TAP_WINDOW: float = 0.30

var mode_fx_flash: float = 0.0
var mode_fx_wave: float = 0.0
var mode_fx_zoom: float = 0.0
var shake_timer: float = 0.0
var shake_strength: float = 0.0

var mouth_open: float = 0.0
var swallow_waves: Array[float] = []

var hp: int = 0
var max_hp: int = 0
var ghost_timer: float = 0.0

var particles: Array[Dictionary] = []
var particles_3d: Array[Dictionary] = []
var floating_texts: Array[Dictionary] = []
var stars_3d: Array[Vector2] = []
var audio_player: AudioStreamPlayer

var btn_splash_play: Rect2 = Rect2(180, 760, 360, 90)
var btn_main_start: Rect2 = Rect2(150, 470, 420, 92)
var btn_main_shop: Rect2 = Rect2(150, 592, 420, 78)
var btn_main_settings: Rect2 = Rect2(150, 698, 420, 78)
var wallet_rect: Rect2 = Rect2(VIEW_W - 245, 34, 210, 56)
var btn_wallet_plus: Rect2 = Rect2(VIEW_W - 83, 42, 40, 40)

var btn_settings_back: Rect2 = Rect2(45, 34, 150, 54)
var btn_ctrl_buttons: Rect2 = Rect2(95, 250, 255, 62)
var btn_ctrl_swipes: Rect2 = Rect2(370, 250, 255, 62)
var btn_theme: Rect2 = Rect2(95, 385, 255, 62)
var btn_crt: Rect2 = Rect2(370, 385, 255, 62)
var btn_mode_classic: Rect2 = Rect2(95, 620, 255, 62)
var btn_mode_obstacles: Rect2 = Rect2(370, 620, 255, 62)
var btn_map: Rect2 = Rect2(180, 700, 360, 56)
var btn_walls: Rect2 = Rect2(95, 785, 530, 60)
var btn_sound: Rect2 = Rect2(95, 865, 255, 60)
var btn_vibrate: Rect2 = Rect2(370, 865, 255, 60)
var btn_settings_done: Rect2 = Rect2(180, 975, 360, 78)

var btn_shop_back: Rect2 = Rect2(45, 34, 150, 54)
var btn_donate_back: Rect2 = Rect2(45, 34, 150, 54)

var btn_to_menu: Rect2 = Rect2(45, 30, 150, 52)
var btn_toggle_3d: Rect2 = Rect2(295, 30, 130, 52)
var btn_pause: Rect2 = Rect2(545, 30, 130, 52)

var btn_up: Rect2 = Rect2(290, 1020, 140, 78)
var btn_down: Rect2 = Rect2(290, 1180, 140, 78)
var btn_left: Rect2 = Rect2(130, 1100, 140, 78)
var btn_right: Rect2 = Rect2(450, 1100, 140, 78)

var btn_resume: Rect2 = Rect2(180, 450, 360, 70)
var btn_pause_restart: Rect2 = Rect2(180, 534, 360, 68)
var btn_overlay_sound: Rect2 = Rect2(180, 616, 170, 62)
var btn_overlay_vib: Rect2 = Rect2(370, 616, 170, 62)
var btn_overlay_menu: Rect2 = Rect2(180, 692, 360, 70)

var btn_restart: Rect2 = Rect2(180, 600, 360, 82)
var btn_gameover_menu: Rect2 = Rect2(180, 705, 360, 74)

func theme() -> Dictionary:
	return THEMES[clamp(theme_index, 0, THEMES.size() - 1)]

func get_item_data(cat: String, item_id: String) -> Dictionary:
	var list: Array = SHOP_ITEMS[cat]
	for item in list:
		if String(item["id"]) == item_id:
			return item
	return list[0]

func active_snake_id() -> String:
	return String(equipped_items["snake"])

func active_trail_id() -> String:
	return String(equipped_items["trail"])

func active_map2d_id() -> String:
	return String(equipped_items["map2d"])

func active_map3d_id() -> String:
	return String(equipped_items["map3d"])

func active_snake_hp() -> int:
	return int(get_item_data("snake", active_snake_id()).get("hp", 0))

func active_snake_colors() -> Dictionary:
	var t: Dictionary = theme()
	var item: Dictionary = get_item_data("snake", active_snake_id())
	if String(item["id"]) == "default":
		return {"head": t["head"], "body": t["body"], "outline": t["outline"]}
	return {"head": item["head"], "body": item["body"], "outline": item["outline"]}

func active_food_color() -> Color:
	var fid: String = String(equipped_items["food"])
	if fid == "rainbow":
		return Color.from_hsv(fmod(anim_time * 0.65, 1.0), 0.9, 1.0)
	var item: Dictionary = get_item_data("food", fid)
	if String(item["id"]) == "default":
		return theme()["food"]
	return item["color"]

func active_food_bonus_pts() -> int:
	return int(get_item_data("food", String(equipped_items["food"])).get("bonus_pts", 0))

func active_bonus_color() -> Color:
	var item: Dictionary = get_item_data("bonus", String(equipped_items["bonus"]))
	if String(item["id"]) == "default":
		return theme()["bonus"]
	return item["color"]

func active_bonus_extra_pts() -> int:
	return int(get_item_data("bonus", String(equipped_items["bonus"])).get("bonus_pts", 0))

func active_2d_colors() -> Dictionary:
	var t: Dictionary = theme()
	var item: Dictionary = get_item_data("map2d", active_map2d_id())
	return {
		"bg": item.get("bg", t["bg"]),
		"grid": item.get("grid", t["grid"]),
		"border": item.get("border", t["border"]),
	}

func active_3d_colors() -> Dictionary:
	var t: Dictionary = theme()
	var item: Dictionary = get_item_data("map3d", active_map3d_id())
	var g: Color = t["grid"]
	var b: Color = t["border"]
	var h: Color = t["head"]
	return {
		"sky": item.get("sky", g.darkened(0.65)),
		"horizon": item.get("horizon", h.darkened(0.2)),
		"floor": item.get("floor", g.darkened(0.38)),
		"border": b,
	}

func trigger_shake(duration: float, strength: float) -> void:
	shake_timer = max(shake_timer, duration)
	shake_strength = max(shake_strength, strength)

func apply_safe_area() -> void:
	if OS.has_feature("mobile"):
		var win_size: Vector2i = DisplayServer.window_get_size()
		var sa: Rect2i = DisplayServer.get_display_safe_area()
		if win_size.y > 0 and sa.position.y > 0:
			safe_top = clamp((float(sa.position.y) / float(win_size.y)) * VIEW_H, 0.0, 48.0)
	btn_settings_back.position.y = 34.0 + safe_top
	btn_shop_back.position.y = 34.0 + safe_top
	btn_donate_back.position.y = 34.0 + safe_top
	btn_to_menu.position.y = 30.0 + safe_top
	btn_toggle_3d.position.y = 30.0 + safe_top
	btn_pause.position.y = 30.0 + safe_top
	wallet_rect.position.y = 34.0 + safe_top
	btn_wallet_plus.position.y = 42.0 + safe_top
	offset_y = 176.0 + safe_top * 0.6

func init_demo_snake() -> void:
	demo_snake.clear()
	for i in range(14):
		demo_snake.append(Vector2(200.0 - i * 16.0, 320.0))
	demo_target = Vector2(randf_range(80.0, VIEW_W - 80.0), randf_range(120.0, 960.0))

func update_demo_snake(delta: float) -> void:
	if demo_snake.is_empty():
		init_demo_snake()
		return
	var head: Vector2 = demo_snake[0]
	var to_t: Vector2 = (demo_target - head).normalized()
	demo_dir = demo_dir.lerp(to_t, clamp(delta * 4.5, 0.0, 1.0)).normalized()
	var new_h: Vector2 = head + demo_dir * (190.0 * delta)
	if new_h.distance_to(demo_target) < 28.0:
		demo_target = Vector2(randf_range(80.0, VIEW_W - 80.0), randf_range(120.0, 960.0))
	demo_snake[0] = new_h
	for i in range(1, demo_snake.size()):
		var prev: Vector2 = demo_snake[i - 1]
		var cur: Vector2 = demo_snake[i]
		var diff: Vector2 = cur - prev
		if diff.length() > 16.0:
			demo_snake[i] = prev + diff.normalized() * 16.0

func check_daily_reward() -> void:
	var today: String = Time.get_date_string_from_system()
	if last_daily_date == today:
		return
	daily_streak = 1 if last_daily_date == "" else min(7, daily_streak + 1)
	last_daily_date = today
	var reward: int = 25 if daily_streak < 7 else 150
	coins += reward
	daily_msg_text = "ЕЖЕДНЕВНЫЙ БОНУС: +%d (ДЕНЬ %d)" % [reward, daily_streak]
	daily_msg_timer = 4.0
	save_settings()

func _ready() -> void:
	offset_x = (VIEW_W - GRID_WIDTH * CELL_SIZE) / 2.0
	offset_y = 176.0
	Engine.max_fps = 120
	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	apply_safe_area()
	init_demo_snake()
	stars_3d.clear()
	for _i in range(42):
		stars_3d.append(Vector2(randf_range(24.0, VIEW_W - 24.0), randf_range(170.0, 355.0)))
	load_settings()
	check_daily_reward()
	setup_audio()
	apply_speed_level()
	set_process(true)
	set_process_input(true)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if state == State.PLAYING and not paused:
			paused = true
			active_dir_btn = ""
			queue_redraw()

func setup_audio() -> void:
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)

func play_tone(freq_start: float, freq_end: float, duration: float, volume_db: float = -8.0) -> void:
	if not sound_enabled:
		return
	var sample_rate: int = 22050
	var samples: int = max(1, int(sample_rate * duration))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = sample_rate
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples)
	var phase: float = 0.0
	for i in range(samples):
		var ratio: float = float(i) / float(samples)
		var freq: float = lerp(freq_start, freq_end, ratio)
		phase += TAU * freq / float(sample_rate)
		var env: float = (1.0 - ratio) * (1.0 - ratio)
		var wave: float = sin(phase)
		var v: int = int(clamp(wave * env * 110.0, -127.0, 127.0))
		data[i] = v if v >= 0 else 256 + v
	stream.data = data
	if audio_player == null:
		setup_audio()
	audio_player.stream = stream
	audio_player.volume_db = volume_db
	audio_player.play()

func play_beep(freq: float, duration: float, volume_db: float = -8.0) -> void:
	play_tone(freq, freq * 0.92, duration, volume_db)

func vibrate(ms: int) -> void:
	if vibrate_enabled:
		Input.vibrate_handheld(ms)

func spawn_floating_text(pos: Vector2, text: String, color: Color, size: int = 28) -> void:
	floating_texts.append({
		"pos": pos,
		"text": text,
		"color": color,
		"size": size,
		"life": 0.85,
		"max_life": 0.85
	})

func toggle_3d_mode() -> void:
	is_3d_mode = not is_3d_mode
	mode_fx_flash = 1.0
	mode_fx_wave = 1.0
	mode_fx_zoom = 1.0
	var head_col: Color = active_snake_colors()["head"]
	spawn_floating_text(
		Vector2(VIEW_W * 0.5, offset_y + GRID_HEIGHT * CELL_SIZE * 0.45),
		"3D РЕЖИМ" if is_3d_mode else "2D РЕЖИМ",
		head_col,
		36
	)
	save_settings()
	play_tone(420.0 if not is_3d_mode else 620.0, 960.0 if is_3d_mode else 340.0, 0.12, -7.0)
	vibrate(38)

func load_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load("user://save.cfg") == OK:
		high_score = int(cfg.get_value("stats", "high_score", 0))
		coins = int(cfg.get_value("stats", "coins", 0))
		last_daily_date = String(cfg.get_value("daily", "last_date", ""))
		daily_streak = int(cfg.get_value("daily", "streak", 0))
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
		for cat in SHOP_CATEGORIES:
			var saved_owned = cfg.get_value("shop", "owned_" + cat, ["default"])
			if saved_owned is Array:
				owned_items[cat] = saved_owned
			equipped_items[cat] = String(cfg.get_value("shop", "eq_" + cat, "default"))
	coins = 99999 # <-- ВРЕМЕННО ДЛЯ ТЕСТА МАГАЗИНА (перед релизом удали эту строку)

func save_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("stats", "high_score", high_score)
	cfg.set_value("stats", "coins", coins)
	cfg.set_value("daily", "last_date", last_daily_date)
	cfg.set_value("daily", "streak", daily_streak)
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
	for cat in SHOP_CATEGORIES:
		cfg.set_value("shop", "owned_" + cat, owned_items[cat])
		cfg.set_value("shop", "eq_" + cat, equipped_items[cat])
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
	mode_fx_flash = 0.0
	mode_fx_wave = 0.0
	mode_fx_zoom = 0.0
	shake_timer = 0.0
	mouth_open = 0.0
	swallow_waves.clear()
	max_hp = active_snake_hp()
	hp = max_hp
	ghost_timer = 0.0
	apply_speed_level()
	generate_obstacles()
	particles.clear()
	particles_3d.clear()
	floating_texts.clear()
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
	var free_cells: Array[Vector2i] = []
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var pos: Vector2i = Vector2i(x, y)
			if not is_cell_occupied(pos, false):
				free_cells.append(pos)
	if free_cells.is_empty():
		trigger_victory()
		return
	food = free_cells[randi() % free_cells.size()]

func bonus_duration_current() -> float:
	var d: float = BONUS_DURATION
	if active_snake_id() == "cyber": d += 2.5
	if is_3d_mode and active_map3d_id() == "cyber": d += 1.5
	return d

func bonus_interval_current() -> int:
	var n: int = 6
	if active_snake_id() == "amethyst": n -= 1
	if not is_3d_mode and active_map2d_id() == "emerald": n -= 1
	return max(3, n)

func spawn_bonus_food() -> void:
	var free_cells: Array[Vector2i] = []
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var pos: Vector2i = Vector2i(x, y)
			if pos != food and not is_cell_occupied(pos, true):
				free_cells.append(pos)
	if free_cells.is_empty():
		return
	bonus_food = free_cells[randi() % free_cells.size()]
	bonus_active = true
	bonus_timer = bonus_duration_current()
	play_tone(640.0, 1120.0, 0.14, -7.0)

func spawn_particles_px(center: Vector2, color: Color, count: int = 12) -> void:
	for i in range(count):
		var angle: float = (TAU / float(count)) * i + randf_range(-0.2, 0.2)
		var spd: float = randf_range(80.0, 230.0)
		particles.append({
			"pos": center,
			"vel": Vector2(cos(angle), sin(angle)) * spd,
			"life": 0.48,
			"max_life": 0.48,
			"color": color,
			"type": "dot",
			"size": randf_range(4.0, 7.0),
			"angle": angle
		})

func spawn_particles(cell: Vector2i, color: Color, count: int = 12) -> void:
	spawn_particles_px(cell_to_px(cell), color, count)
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
			"max_life": 0.52,
			"color": color,
			"type": "dot",
			"size": 6.5,
			"angle": ang
		})

func spawn_trail_particle(tail_cell: Vector2i) -> void:
	var tid: String = active_trail_id()
	if tid == "default":
		return
	var item: Dictionary = get_item_data("trail", tid)
	var col: Color = item.get("color", Color.WHITE)
	var sz: float = 11.0 if tid == "smoke" else 9.0
	if tid == "fire": sz = 12.0
	if not is_3d_mode:
		var vel: Vector2 = Vector2(randf_range(-20, 20), randf_range(-55, -20)) if (tid == "fire" or tid == "smoke") else Vector2(randf_range(-28, 28), randf_range(-28, 28))
		particles.append({
			"pos": cell_to_px(tail_cell) + Vector2(randf_range(-6, 6), randf_range(-6, 6)),
			"vel": vel,
			"life": 0.65 if tid == "smoke" else 0.52,
			"max_life": 0.65 if tid == "smoke" else 0.52,
			"color": col,
			"type": tid,
			"size": sz,
			"angle": randf_range(0.0, TAU)
		})
	else:
		particles_3d.append({
			"gx": float(tail_cell.x) + 0.5 + randf_range(-0.2, 0.2),
			"gy": float(tail_cell.y) + 0.5 + randf_range(-0.2, 0.2),
			"h": 12.0,
			"vgx": randf_range(-0.6, 0.6),
			"vgy": randf_range(-0.6, 0.6),
			"vh": randf_range(35.0, 75.0),
			"life": 0.55,
			"max_life": 0.55,
			"color": col,
			"type": tid,
			"size": sz,
			"angle": randf_range(0.0, TAU)
		})

func draw_custom_particle(p: Dictionary, override_pos: Vector2 = Vector2(-999, -999), scale_mult: float = 1.0) -> void:
	var max_l: float = float(p.get("max_life", 0.5))
	var alpha: float = clamp(float(p["life"]) / max_l, 0.0, 1.0)
	var pos: Vector2 = p["pos"] if override_pos.x < -900.0 else override_pos
	var col: Color = p["color"]
	var ptype: String = String(p.get("type", "dot"))
	var sz: float = float(p.get("size", 8.0)) * scale_mult
	var ang: float = float(p.get("angle", 0.0)) + anim_time * 3.0

	match ptype:
		"fire":
			var h: float = sz * (1.2 + alpha * 1.4)
			var w: float = sz * (0.65 * alpha + 0.25)
			var c_out := Color(1.0, 0.3, 0.05, alpha * 0.92)
			var c_in := Color(1.0, 0.9, 0.2, alpha)
			draw_colored_polygon(PackedVector2Array([pos + Vector2(-w, 0), pos + Vector2(0, -h), pos + Vector2(w, 0), pos + Vector2(0, w * 0.5)]), c_out)
			draw_colored_polygon(PackedVector2Array([pos + Vector2(-w * 0.5, 0), pos + Vector2(0, -h * 0.6), pos + Vector2(w * 0.5, 0)]), c_in)
		"ice":
			var c_ice := Color(col.r, col.g, col.b, alpha)
			for k in range(3):
				var a: float = ang + k * (PI / 3.0)
				var d: Vector2 = Vector2(cos(a), sin(a)) * sz * (0.8 + alpha * 0.4)
				draw_line(pos - d, pos + d, c_ice, 2.2 * scale_mult)
		"smoke":
			var r_sm: float = sz * (1.85 - alpha * 0.8)
			draw_circle(pos, r_sm, Color(col.r, col.g, col.b, alpha * 0.30))
			draw_circle(pos + Vector2(-r_sm * 0.25, -r_sm * 0.2), r_sm * 0.72, Color(1, 1, 1, alpha * 0.22))
		"electric":
			var c_el := Color(0.5, 0.95, 1.0, alpha)
			var p1: Vector2 = pos + Vector2(-sz, -sz * 0.5)
			var p2: Vector2 = pos + Vector2(0, sz * 0.25)
			var p3: Vector2 = pos + Vector2(sz * 0.4, -sz * 0.4)
			var p4: Vector2 = pos + Vector2(sz, sz * 0.5)
			draw_polyline(PackedVector2Array([p1, p2, p3, p4]), c_el, 2.4 * scale_mult)
		"petals":
			var d1: Vector2 = Vector2(cos(ang), sin(ang)) * sz
			var d2: Vector2 = Vector2(-sin(ang), cos(ang)) * (sz * 0.52)
			draw_colored_polygon(PackedVector2Array([pos + d1, pos + d2, pos - d1, pos - d2]), Color(col.r, col.g, col.b, alpha))
		"stardust":
			var rr: float = sz * (0.7 + 0.5 * alpha)
			var ri: float = rr * 0.28
			var pts := PackedVector2Array()
			for k in range(8):
				var a: float = ang + k * (PI / 4.0)
				pts.append(pos + Vector2(cos(a), sin(a)) * (rr if k % 2 == 0 else ri))
			draw_colored_polygon(pts, Color(col.r, col.g, col.b, alpha))
		_:
			draw_circle(pos, sz * alpha, Color(col.r, col.g, col.b, alpha))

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

func is_food_in_front() -> bool:
	if snake.is_empty():
		return false
	var head: Vector2i = snake[0]
	var check1: Vector2i = head + direction
	var check2: Vector2i = head + direction * 2
	if wrap_walls:
		check1 = Vector2i((check1.x + GRID_WIDTH) % GRID_WIDTH, (check1.y + GRID_HEIGHT) % GRID_HEIGHT)
		check2 = Vector2i((check2.x + GRID_WIDTH) % GRID_WIDTH, (check2.y + GRID_HEIGHT) % GRID_HEIGHT)
	if check1 == food or check2 == food:
		return true
	if bonus_active and (check1 == bonus_food or check2 == bonus_food):
		return true
	return false

func swallow_bulge_for_segment(idx: int) -> float:
	var bonus: float = 0.0
	for w in swallow_waves:
		var d: float = abs(float(idx) - w)
		if d < 1.35:
			var wave: float = cos((d / 1.35) * PI * 0.5)
			bonus = max(bonus, wave * 0.34)
	return bonus

func _process(delta: float) -> void:
	anim_time += delta
	mode_fx_flash = max(0.0, mode_fx_flash - delta * 2.8)
	mode_fx_wave = max(0.0, mode_fx_wave - delta * 2.1)
	mode_fx_zoom = max(0.0, mode_fx_zoom - delta * 3.4)
	shake_timer = max(0.0, shake_timer - delta)
	daily_msg_timer = max(0.0, daily_msg_timer - delta)

	if state == State.SPLASH:
		update_demo_snake(delta)

	if not paused and ghost_timer > 0.0:
		ghost_timer = max(0.0, ghost_timer - delta)

	var target_mouth: float = 1.0 if (state == State.PLAYING and not paused and is_food_in_front()) else 0.0
	mouth_open = lerp(mouth_open, target_mouth, clamp(delta * 14.0, 0.0, 1.0))

	if not paused:
		for i in range(swallow_waves.size() - 1, -1, -1):
			swallow_waves[i] += delta * 11.5
			if swallow_waves[i] > float(snake.size()) + 1.5:
				swallow_waves.remove_at(i)

	if state == State.SHOP and not shop_dragging and abs(shop_scroll_vel) > 1.0:
		shop_scroll = clamp(shop_scroll + shop_scroll_vel * delta, 0.0, shop_max_scroll())
		shop_scroll_vel = lerpf(shop_scroll_vel, 0.0, clamp(delta * 7.0, 0.0, 1.0))

	if not OS.has_feature("mobile"):
		var mouse_down: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if mouse_down and not mouse_was_down:
			if state == State.SHOP:
				shop_dragging = true
				shop_drag_moved = 0.0
				shop_scroll_vel = 0.0
				shop_drag_last_y = get_local_mouse_position().y
			else:
				handle_press(get_local_mouse_position())
		elif mouse_down and state == State.SHOP and shop_dragging:
			var my: float = get_local_mouse_position().y
			var dy: float = my - shop_drag_last_y
			shop_drag_last_y = my
			shop_drag_moved += abs(dy)
			scroll_shop(dy)
			if delta > 0.0:
				shop_scroll_vel = -dy / delta * 0.45
		elif not mouse_down:
			if state == State.SHOP and shop_dragging:
				shop_dragging = false
				if shop_drag_moved < 16.0:
					handle_shop_press(get_local_mouse_position())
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
		particles_3d[i]["vh"] = float(particles_3d[i]["vh"]) - 160.0 * delta
		particles_3d[i]["h"] = max(2.0, float(particles_3d[i]["h"]) + float(particles_3d[i]["vh"]) * delta)
		particles_3d[i]["life"] = float(particles_3d[i]["life"]) - delta
		if float(particles_3d[i]["life"]) <= 0.0:
			particles_3d.remove_at(i)

	for i in range(floating_texts.size() - 1, -1, -1):
		var ft_pos: Vector2 = floating_texts[i]["pos"]
		floating_texts[i]["pos"] = ft_pos + Vector2(0.0, -52.0 * delta)
		floating_texts[i]["life"] = float(floating_texts[i]["life"]) - delta
		if float(floating_texts[i]["life"]) <= 0.0:
			floating_texts.remove_at(i)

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
	if combo_count >= 8: return 3
	if combo_count >= 4: return 2
	return 1

func move_snake() -> void:
	prev_snake = snake.duplicate()
	direction = next_direction
	var new_head: Vector2i = snake[0] + direction
	var sid: String = active_snake_id()
	var m2id: String = active_map2d_id()
	var m3id: String = active_map3d_id()

	if wrap_walls:
		if new_head.x < 0: new_head.x = GRID_WIDTH - 1
		elif new_head.x >= GRID_WIDTH: new_head.x = 0
		if new_head.y < 0: new_head.y = GRID_HEIGHT - 1
		elif new_head.y >= GRID_HEIGHT: new_head.y = 0
	else:
		if new_head.x < 0 or new_head.x >= GRID_WIDTH or new_head.y < 0 or new_head.y >= GRID_HEIGHT:
			trigger_game_over()
			return

	var will_eat: bool = (new_head == food) or (bonus_active and new_head == bonus_food)
	var collision_body: Array[Vector2i] = snake.duplicate()
	if not will_eat and collision_body.size() > 0:
		collision_body.pop_back()

	if obstacles.has(new_head):
		trigger_game_over()
		return

	if collision_body.has(new_head) and ghost_timer <= 0.0:
		if hp > 0:
			hp -= 1
			ghost_timer = 0.85
			var penalty: int = max(5, int(score * 0.2))
			score = max(0, score - penalty)
			var fx_p: Vector2 = project_3d(new_head.x + 0.5, new_head.y + 0.5, 28.0) if is_3d_mode else cell_to_px(new_head)
			spawn_floating_text(fx_p, "-1 HP!  -%d" % penalty, Color("ff6b6b"), 30)
			spawn_particles(new_head, Color("ff6b6b"), 16)
			trigger_shake(0.18, 9.0)
			play_tone(320.0, 140.0, 0.16, -6.0)
			vibrate(120)
		else:
			trigger_game_over()
			return

	if snake.size() > 0:
		spawn_trail_particle(snake[snake.size() - 1])

	snake.insert(0, new_head)
	var ate_something: bool = false
	var food_col: Color = active_food_color()
	var bonus_col: Color = active_bonus_color()
	var base_gain: int = 1 + int((speed_level - 1) / 2.0)
	var snake_food_bonus: int = (1 if sid == "sakura" else 0) + (1 if (is_3d_mode and m3id == "lava") else 0)
	var snake_bonus_extra: int = (1 if sid == "fire" else 0) + (2 if sid == "dragon" else 0) + (1 if (not is_3d_mode and m2id == "desert") else 0)
	var score_mult: float = 1.0
	if sid == "gold": score_mult *= 1.5
	if not is_3d_mode and m2id == "blood_moon": score_mult *= 1.2
	if is_3d_mode and m3id == "sunset": score_mult *= 1.25

	if new_head == food:
		ate_something = true
		food_eaten_count += 1
		combo_count += 1
		combo_timer = COMBO_WINDOW
		if sid == "toxic": combo_timer += 1.2
		if sid == "galaxy": combo_timer += 2.0
		if not is_3d_mode and m2id == "neon_grid": combo_timer += 0.4
		if is_3d_mode and m3id == "toxic_city": combo_timer += 0.8
		swallow_waves.append(0.0)
		var mult: int = current_combo_mult()
		var pts: int = int(ceil((base_gain + active_food_bonus_pts() + snake_food_bonus) * mult * score_mult))
		score += pts
		coins += pts
		var fx_pos: Vector2 = project_3d(food.x + 0.5, food.y + 0.5, 22.0) if is_3d_mode else cell_to_px(food)
		var lbl: String = "+%d" % pts if mult <= 1 else "+%d x%d!" % [pts, mult]
		spawn_floating_text(fx_pos, lbl, bonus_col if mult > 1 else food_col.lightened(0.25), 26 if mult <= 1 else 30)
		spawn_particles(food, food_col, 14)
		play_tone(520.0 + combo_count * 25.0, 880.0 + combo_count * 25.0, 0.09, -7.0)
		vibrate(35)
		var accel: float = 0.002
		if sid == "ice": accel *= 0.65
		if not is_3d_mode and m2id == "arctic": accel *= 0.8
		if is_3d_mode and m3id == "ocean": accel *= 0.8
		move_delay = max(0.06, move_delay - accel)
		spawn_food()
		var interval: int = bonus_interval_current()
		if food_eaten_count % interval == 0 and not bonus_active:
			spawn_bonus_food()

	if bonus_active and new_head == bonus_food:
		ate_something = true
		swallow_waves.append(0.0)
		var urgency: int = 2 if bonus_timer <= 2.2 else 1
		var mult_b: int = current_combo_mult()
		var pts_b: int = int(ceil((base_gain * 3 + active_bonus_extra_pts() + snake_bonus_extra) * mult_b * urgency * score_mult))
		bonus_active = false
		bonus_timer = 0.0
		score += pts_b
		coins += pts_b
		var fx_pos_b: Vector2 = project_3d(bonus_food.x + 0.5, bonus_food.y + 0.5, 26.0) if is_3d_mode else cell_to_px(bonus_food)
		spawn_floating_text(fx_pos_b, "BONUS +%d!" % pts_b, bonus_col, 32)
		spawn_particles(bonus_food, bonus_col, 24)
		trigger_shake(0.14, 6.0)
		play_tone(780.0, 1420.0, 0.16, -5.0)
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
	trigger_shake(0.28, 12.0)
	if score > high_score:
		high_score = score
	save_settings()
	play_tone(260.0, 95.0, 0.32, -6.0)
	vibrate(200)

func trigger_victory() -> void:
	state = State.VICTORY
	bonus_active = false
	combo_count = 0
	active_dir_btn = ""
	coins += 100
	if score > high_score:
		high_score = score
	save_settings()
	spawn_particles(Vector2i(GRID_WIDTH / 2, GRID_HEIGHT / 2.0), Color("ffd700"), 36)
	play_tone(620.0, 1320.0, 0.32, -5.0)
	vibrate(140)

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
	return Rect2(start_x + (lvl - 1) * (w + gap), 500, w, 62)

func shop_tab_rect(idx: int) -> Rect2:
	var w: float = 104.0
	var gap: float = 7.0
	var total_w: float = 6.0 * w + 5.0 * gap
	var start_x: float = (VIEW_W - total_w) * 0.5
	return Rect2(start_x + idx * (w + gap), 175.0 + safe_top * 0.4, w, 54)

func shop_max_scroll() -> float:
	var cat: String = SHOP_CATEGORIES[shop_cat_index]
	var count: int = SHOP_ITEMS[cat].size()
	var content_h: float = count * 108.0 + 30.0
	var visible_h: float = VIEW_H - 270.0
	return max(0.0, content_h - visible_h)

func scroll_shop(dy: float) -> void:
	shop_scroll = clamp(shop_scroll - dy, 0.0, shop_max_scroll())

func shop_item_rect(idx: int) -> Rect2:
	return Rect2(44, 260.0 + safe_top * 0.4 + idx * 108 - shop_scroll, VIEW_W - 88, 92)

func donate_pack_rect(idx: int) -> Rect2:
	return Rect2(60, 230.0 + safe_top + idx * 130, VIEW_W - 120, 108)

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
	var is_double: bool = (anim_time - last_tap_time) <= DOUBLE_TAP_WINDOW and pos.distance_to(last_tap_pos) <= 95.0
	if is_double:
		last_tap_time = -10.0
		toggle_3d_mode()
		return true
	last_tap_time = anim_time
	last_tap_pos = pos
	return false

func handle_shop_press(pos: Vector2) -> void:
	if btn_shop_back.has_point(pos):
		state = State.MENU
		play_beep(460.0, 0.04, -10.0)
		vibrate(18)
		return
	for i in range(SHOP_CATEGORIES.size()):
		if shop_tab_rect(i).has_point(pos):
			shop_cat_index = i
			shop_scroll = 0.0
			shop_scroll_vel = 0.0
			play_beep(560.0, 0.04, -10.0)
			vibrate(15)
			return
	if pos.y < 245.0:
		return
	var cat: String = SHOP_CATEGORIES[shop_cat_index]
	var items: Array = SHOP_ITEMS[cat]
	for i in range(items.size()):
		if shop_item_rect(i).has_point(pos):
			var item: Dictionary = items[i]
			var id: String = String(item["id"])
			var price: int = int(item["price"])
			var owned: Array = owned_items[cat]
			if owned.has(id):
				equipped_items[cat] = id
				save_settings()
				play_tone(640.0, 820.0, 0.06, -9.0)
				vibrate(20)
			elif coins >= price:
				coins -= price
				owned.append(id)
				owned_items[cat] = owned
				equipped_items[cat] = id
				save_settings()
				spawn_particles_px(pos, Color("ffd700"), 18)
				play_tone(780.0, 1280.0, 0.14, -6.0)
				vibrate(45)
			else:
				play_tone(240.0, 180.0, 0.09, -9.0)
				vibrate(55)
			return

func handle_donate_press(pos: Vector2) -> void:
	if btn_donate_back.has_point(pos):
		state = State.MENU
		play_beep(460.0, 0.04, -10.0)
		vibrate(18)
		return
	for i in range(SHOP_PACKS.size()):
		if donate_pack_rect(i).has_point(pos):
			var pack: Dictionary = SHOP_PACKS[i]
			var gain: int = int(pack["coins"])
			# Тестовое начисление (для релиза подключить GooglePlayBilling / InAppStore)
			coins += gain
			save_settings()
			spawn_particles_px(pos, Color("2ecc71"), 22)
			play_tone(720.0, 1360.0, 0.18, -5.0)
			vibrate(55)
			return

func handle_press(pos: Vector2) -> void:
	if anim_time - last_press_time < 0.08:
		return
	last_press_time = anim_time

	match state:
		State.SPLASH:
			if btn_splash_play.has_point(pos):
				state = State.MENU
				play_tone(480.0, 680.0, 0.06, -10.0)
				vibrate(18)
		State.MENU:
			if btn_wallet_plus.has_point(pos) or wallet_rect.has_point(pos):
				state = State.DONATE
				play_tone(620.0, 920.0, 0.07, -9.0)
				vibrate(20)
			elif btn_main_start.has_point(pos):
				play_tone(540.0, 820.0, 0.08, -9.0)
				vibrate(25)
				start_game()
			elif btn_main_shop.has_point(pos):
				state = State.SHOP
				shop_scroll = 0.0
				shop_scroll_vel = 0.0
				play_tone(560.0, 740.0, 0.06, -9.0)
				vibrate(20)
			elif btn_main_settings.has_point(pos):
				state = State.SETTINGS
				play_beep(540.0, 0.05, -10.0)
				vibrate(18)
		State.SETTINGS:
			if btn_settings_back.has_point(pos) or btn_settings_done.has_point(pos):
				state = State.MENU
				play_beep(460.0, 0.04, -10.0)
				vibrate(18)
				return
			if btn_ctrl_buttons.has_point(pos): control_mode = "buttons"
			elif btn_ctrl_swipes.has_point(pos): control_mode = "swipes"
			elif btn_theme.has_point(pos): theme_index = (theme_index + 1) % THEMES.size()
			elif btn_crt.has_point(pos): crt_enabled = not crt_enabled
			elif btn_mode_classic.has_point(pos): game_mode = "classic"
			elif btn_mode_obstacles.has_point(pos): game_mode = "obstacles"
			elif btn_map.has_point(pos): map_index = (map_index + 1) % 4
			elif btn_walls.has_point(pos): wrap_walls = not wrap_walls
			elif btn_sound.has_point(pos): sound_enabled = not sound_enabled
			elif btn_vibrate.has_point(pos): vibrate_enabled = not vibrate_enabled
			else:
				for lvl in range(1, 6):
					if speed_btn_rect(lvl).has_point(pos):
						speed_level = lvl
						apply_speed_level()
			save_settings()
			play_beep(520.0, 0.04, -10.0)
			vibrate(14)
		State.SHOP:
			handle_shop_press(pos)
		State.DONATE:
			handle_donate_press(pos)
		State.PLAYING:
			if btn_pause.has_point(pos):
				paused = not paused
				active_dir_btn = ""
				vibrate(18)
				return
			if btn_toggle_3d.has_point(pos):
				toggle_3d_mode()
				return
			if btn_to_menu.has_point(pos):
				state = State.MENU
				paused = false
				active_dir_btn = ""
				vibrate(18)
				return
			if paused:
				if btn_resume.has_point(pos):
					paused = false
					vibrate(18)
				elif btn_pause_restart.has_point(pos):
					start_game()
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
					vibrate(10)
					return
			check_double_tap(pos)
		State.GAME_OVER, State.VICTORY:
			if btn_restart.has_point(pos):
				start_game()
			elif btn_gameover_menu.has_point(pos):
				state = State.MENU

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_up"): try_set_dir(Vector2i.UP)
	elif event.is_action_pressed("ui_down"): try_set_dir(Vector2i.DOWN)
	elif event.is_action_pressed("ui_left"): try_set_dir(Vector2i.LEFT)
	elif event.is_action_pressed("ui_right"): try_set_dir(Vector2i.RIGHT)
	elif event.is_action_pressed("ui_cancel") and state == State.PLAYING:
		paused = not paused
	elif event.is_action_pressed("ui_accept"):
		if state == State.SPLASH: state = State.MENU
		elif state == State.MENU or state == State.GAME_OVER or state == State.VICTORY: start_game()

	if state == State.SHOP and event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll_shop(48.0)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll_shop(-48.0)

	if not OS.has_feature("mobile") and event is InputEventMouseMotion and active_dir_btn != "" and state == State.PLAYING and control_mode == "buttons":
		var d: String = check_dir_button(get_local_mouse_position())
		if d != "" and d != active_dir_btn:
			active_dir_btn = d
			apply_dir_name(d)

	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if state == State.SHOP:
			if st.pressed:
				shop_dragging = true
				shop_drag_moved = 0.0
				shop_scroll_vel = 0.0
				shop_drag_last_y = st.position.y
			else:
				shop_dragging = false
				if shop_drag_moved < 18.0:
					handle_shop_press(st.position)
			return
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
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		if state == State.SHOP and shop_dragging:
			var dy: float = sd.position.y - shop_drag_last_y
			shop_drag_last_y = sd.position.y
			shop_drag_moved += abs(dy)
			scroll_shop(dy)
			shop_scroll_vel = -dy * 18.0
			return
		if state == State.PLAYING and not paused and control_mode == "buttons":
			var d: String = check_dir_button(sd.position)
			if d != "" and d != active_dir_btn:
				active_dir_btn = d
				apply_dir_name(d)

# ---------- СОВРЕМЕННЫЙ UI (StyleBoxFlat) ----------
func draw_modern_box(rect: Rect2, fill: Color, border: Color, radius: int = 18, border_w: int = 2, shadow_alpha: float = 0.28) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	if shadow_alpha > 0.0:
		sb.shadow_color = Color(0, 0, 0, shadow_alpha)
		sb.shadow_size = 8
		sb.shadow_offset = Vector2(0, 4)
	draw_style_box(sb, rect)

func draw_button(rect: Rect2, label: String, active: bool = false, font_size: int = 24) -> void:
	var t: Dictionary = theme()
	var fill: Color = t["btn_active"] if active else Color(0.11, 0.14, 0.16, 0.88)
	var border: Color = t["head"] if active else Color(1, 1, 1, 0.15)
	var text_col: Color = Color.WHITE if active else t["text"]
	draw_modern_box(rect, fill, border, 18, 2 if active else 1, 0.30)
	draw_centered_text(label, rect.position.y + rect.size.y * 0.63, font_size, text_col, rect.position.x + rect.size.x * 0.5)

func draw_centered_text(text: String, y: float, size: int, color: Color, center_x: float = VIEW_W * 0.5) -> void:
	var font: Font = ThemeDB.fallback_font
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size).x
	draw_string(font, Vector2(center_x - w * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func draw_soft_glow(center: Vector2, radius: float, color: Color) -> void:
	var c1: Color = color
	c1.a = 0.14
	draw_circle(center, radius * 1.8, c1)
	var c2: Color = color
	c2.a = 0.26
	draw_circle(center, radius * 1.3, c2)

func draw_2d_map_decor(board_w: float, board_h: float, _m2: Dictionary) -> void:
	var m2id: String = active_map2d_id()
	match m2id:
		"neon_grid":
			var pulse: float = 0.35 + 0.35 * sin(anim_time * 3.5)
			var c: Color = Color(0.0, 1.0, 0.72, pulse)
			draw_line(Vector2(offset_x, offset_y), Vector2(offset_x + 48, offset_y), c, 6.0)
			draw_line(Vector2(offset_x, offset_y), Vector2(offset_x, offset_y + 48), c, 6.0)
			draw_line(Vector2(offset_x + board_w, offset_y), Vector2(offset_x + board_w - 48, offset_y), c, 6.0)
			draw_line(Vector2(offset_x + board_w, offset_y), Vector2(offset_x + board_w, offset_y + 48), c, 6.0)
			draw_line(Vector2(offset_x, offset_y + board_h), Vector2(offset_x + 48, offset_y + board_h), c, 6.0)
			draw_line(Vector2(offset_x, offset_y + board_h), Vector2(offset_x, offset_y + board_h - 48), c, 6.0)
			draw_line(Vector2(offset_x + board_w, offset_y + board_h), Vector2(offset_x + board_w - 48, offset_y + board_h), c, 6.0)
			draw_line(Vector2(offset_x + board_w, offset_y + board_h), Vector2(offset_x + board_w, offset_y + board_h - 48), c, 6.0)
		"desert":
			for i in range(6):
				var wy: float = offset_y + 70.0 + i * 135.0
				var shift: float = sin(anim_time * 0.8 + float(i)) * 18.0
				draw_line(Vector2(offset_x + 10, wy + shift), Vector2(offset_x + board_w - 10, wy - shift), Color(0.76, 0.61, 0.38, 0.2), 14.0)
		"arctic":
			for i in range(28):
				var sx: float = offset_x + fmod(float(i * 97) + anim_time * (18.0 + float(i % 5) * 6.0), board_w)
				var sy: float = offset_y + fmod(float(i * 61) + anim_time * (36.0 + float(i % 4) * 14.0), board_h)
				draw_circle(Vector2(sx, sy), 2.5 + float(i % 3), Color(0.85, 0.96, 1.0, 0.5))
		"blood_moon":
			var moon_c: Vector2 = Vector2(offset_x + board_w * 0.5, offset_y + board_h * 0.34)
			draw_circle(moon_c, 128.0, Color(0.95, 0.14, 0.22, 0.14))
			draw_circle(moon_c, 92.0, Color(0.95, 0.18, 0.25, 0.26))
			draw_circle(moon_c, 64.0, Color(1.0, 0.28, 0.32, 0.32))
		"emerald":
			for y in range(GRID_HEIGHT):
				for x in range(GRID_WIDTH):
					if (x + y) % 2 == 0:
						draw_rect(Rect2(offset_x + x * CELL_SIZE, offset_y + y * CELL_SIZE, CELL_SIZE, CELL_SIZE), Color(0.18, 0.8, 0.44, 0.08), true)
			for i in range(10):
				var fx: float = offset_x + 40.0 + fmod(float(i * 113) + sin(anim_time + float(i)) * 22.0, board_w - 80.0)
				var fy: float = offset_y + 40.0 + fmod(float(i * 89) + cos(anim_time * 0.9 + float(i)) * 22.0, board_h - 80.0)
				draw_circle(Vector2(fx, fy), 3.0 + 1.5 * sin(anim_time * 4.0 + float(i)), Color(0.35, 1.0, 0.6, 0.45))

func draw_3d_sky_decor(horizon_y: float, hz_col: Color) -> void:
	var m3id: String = active_map3d_id()
	match m3id:
		"cyber":
			var sun_c: Vector2 = Vector2(VIEW_W * 0.5, horizon_y - 12.0)
			draw_circle(sun_c, 74.0, Color(1.0, 0.18, 0.58, 0.55))
			for s in range(4):
				draw_line(sun_c + Vector2(-74, s * 14 - 4), sun_c + Vector2(74, s * 14 - 4), Color("1a0626"), 4.0)
			for i in range(11):
				var bx: float = float(i) * 68.0 - 10.0
				var bh: float = 42.0 + float((i * 37) % 68)
				draw_rect(Rect2(bx, horizon_y - bh, 52.0, bh), Color(0.08, 0.02, 0.14, 0.92), true)
				draw_rect(Rect2(bx, horizon_y - bh, 52.0, bh), Color(hz_col.r, hz_col.g, hz_col.b, 0.25), false, 1.5)
		"lava":
			for i in range(3):
				var vx: float = 110.0 + float(i) * 250.0
				draw_colored_polygon(PackedVector2Array([Vector2(vx - 120.0, horizon_y), Vector2(vx - 26.0, horizon_y - 88.0 - float(i % 2) * 22.0), Vector2(vx + 26.0, horizon_y - 88.0 - float(i % 2) * 22.0), Vector2(vx + 120.0, horizon_y)]), Color(0.16, 0.04, 0.02, 0.95))
				draw_line(Vector2(vx - 22.0, horizon_y - 86.0 - float(i % 2) * 22.0), Vector2(vx + 22.0, horizon_y - 86.0 - float(i % 2) * 22.0), Color("ff6d00"), 5.0)
			for i in range(18):
				var ix: float = fmod(float(i * 67) + sin(anim_time + float(i)) * 14.0, VIEW_W)
				var iy: float = horizon_y - fmod(anim_time * 32.0 + float(i * 23), 130.0)
				draw_circle(Vector2(ix, iy), 2.5, Color(1.0, 0.5, 0.1, 0.75))
		"ocean":
			for i in range(18):
				var ox: float = fmod(float(i * 59) + sin(anim_time * 1.4 + float(i)) * 16.0, VIEW_W)
				var oy: float = horizon_y - fmod(anim_time * 28.0 + float(i * 19), 140.0)
				draw_arc(Vector2(ox, oy), 5.0 + float(i % 4), 0.0, TAU, 10, Color(0.6, 0.95, 1.0, 0.45), 1.5)
		"toxic_city":
			for i in range(7):
				var tx: float = 35.0 + float(i) * 102.0
				draw_rect(Rect2(tx, horizon_y - 68.0, 26.0, 68.0), Color(0.06, 0.11, 0.02, 0.95), true)
				var puff_y: float = horizon_y - 78.0 - fmod(anim_time * 24.0 + float(i * 15), 56.0)
				draw_circle(Vector2(tx + 13.0, puff_y), 12.0 + sin(anim_time * 2.0 + float(i)) * 3.0, Color(0.68, 0.92, 0.0, 0.25))
		"sunset":
			var sc_sun: Vector2 = Vector2(VIEW_W * 0.5, horizon_y - 16.0)
			draw_circle(sc_sun, 86.0, Color(1.0, 0.62, 0.0, 0.3))
			draw_circle(sc_sun, 58.0, Color(1.0, 0.72, 0.12, 0.85))
			draw_colored_polygon(PackedVector2Array([Vector2(0, horizon_y), Vector2(180, horizon_y - 72), Vector2(360, horizon_y - 26), Vector2(540, horizon_y - 84), Vector2(VIEW_W, horizon_y)]), Color(0.14, 0.04, 0.16, 0.92))

func draw_snake_segment_decor(pos: Vector2, rad: float, sid: String, idx: int, is_head: bool) -> void:
	match sid:
		"fire":
			if is_head:
				var dv: Vector2 = Vector2(direction.x, direction.y)
				var perp: Vector2 = Vector2(-dv.y, dv.x)
				var h1: Vector2 = pos - dv * (rad * 0.25) + perp * (rad * 0.68)
				var h2: Vector2 = pos - dv * (rad * 0.25) - perp * (rad * 0.68)
				draw_colored_polygon(PackedVector2Array([h1, h1 - dv * rad * 1.15 + perp * rad * 0.3, h1 - dv * rad * 0.1]), Color("ff6f00"))
				draw_colored_polygon(PackedVector2Array([h2, h2 - dv * rad * 1.15 - perp * rad * 0.3, h2 - dv * rad * 0.1]), Color("ff6f00"))
			else:
				var flick: float = 0.85 + 0.38 * sin(anim_time * 14.0 + float(idx) * 1.3)
				draw_colored_polygon(PackedVector2Array([pos + Vector2(-rad * 0.5, 0.0), pos + Vector2(0.0, -rad * 1.35 * flick), pos + Vector2(rad * 0.5, 0.0)]), Color("ffeb3b") if idx % 2 == 0 else Color("ff9800"))
		"ice":
			if not is_head and idx % 2 == 1:
				draw_colored_polygon(PackedVector2Array([pos + Vector2(-rad * 0.3, -rad * 0.45), pos + Vector2(0.0, -rad * 1.35), pos + Vector2(rad * 0.3, -rad * 0.45)]), Color("e0f7fa"))
				draw_colored_polygon(PackedVector2Array([pos + Vector2(-rad * 0.3, rad * 0.45), pos + Vector2(0.0, rad * 1.35), pos + Vector2(rad * 0.3, rad * 0.45)]), Color("b2ebf2"))
			elif is_head:
				draw_colored_polygon(PackedVector2Array([pos + Vector2(0.0, -rad * 0.78), pos + Vector2(rad * 0.62, 0.0), pos + Vector2(0.0, rad * 0.78), pos + Vector2(-rad * 0.62, 0.0)]), Color(1, 1, 1, 0.5))
		"toxic":
			if not is_head:
				var bub: float = 0.28 + 0.12 * sin(anim_time * 7.0 + float(idx) * 1.7)
				draw_circle(pos + Vector2(rad * 0.24 * (1 if idx % 2 == 0 else -1), -rad * 0.2), rad * bub, Color("1b5e20"))
				draw_circle(pos + Vector2(-rad * 0.26, rad * 0.22), rad * 0.22, Color("eeff41"))
		"amethyst":
			if not is_head:
				draw_colored_polygon(PackedVector2Array([pos + Vector2(0.0, -rad * 0.8), pos + Vector2(rad * 0.6, 0.0), pos + Vector2(0.0, rad * 0.8), pos + Vector2(-rad * 0.6, 0.0)]), Color("e1bee7"))
			else:
				draw_circle(pos, rad * 0.4, Color("ea80fc"))
		"sakura":
			if not is_head and idx % 2 == 0:
				for k in range(5):
					var a: float = k * (TAU / 5.0) + anim_time * 0.9
					draw_circle(pos + Vector2(cos(a), sin(a)) * (rad * 0.42), rad * 0.28, Color("fff0f3"))
				draw_circle(pos, rad * 0.2, Color("ffd166"))
		"cyber":
			if not is_head:
				draw_rect(Rect2(pos.x - rad * 0.35, pos.y - rad * 0.35, rad * 0.7, rad * 0.7), Color("00f5d4"), true)
				draw_circle(pos, rad * 0.16, Color.WHITE)
		"dragon":
			if is_head:
				var dv: Vector2 = Vector2(direction.x, direction.y)
				var perp: Vector2 = Vector2(-dv.y, dv.x)
				var w1: Vector2 = pos + perp * (rad * 0.8)
				var w2: Vector2 = pos - perp * (rad * 0.8)
				draw_colored_polygon(PackedVector2Array([w1, w1 + perp * rad * 0.95 - dv * rad * 0.65, w1 - dv * rad * 0.5]), Color("ff7043"))
				draw_colored_polygon(PackedVector2Array([w2, w2 - perp * rad * 0.95 - dv * rad * 0.65, w2 - dv * rad * 0.5]), Color("ff7043"))
			else:
				draw_colored_polygon(PackedVector2Array([pos + Vector2(-rad * 0.35, 0), pos + Vector2(0, -rad * 0.95), pos + Vector2(rad * 0.35, 0)]), Color("ffd54f"))
		"galaxy":
			if not is_head:
				var s_ang: float = anim_time * 1.5 + float(idx) * 2.1
				draw_circle(pos + Vector2(cos(s_ang), sin(s_ang)) * (rad * 0.38), max(1.6, rad * 0.16), Color.WHITE)
				draw_circle(pos + Vector2(cos(s_ang + 2.5), sin(s_ang + 2.5)) * (rad * 0.28), max(1.2, rad * 0.12), Color("80d8ff"))
		"gold":
			if is_head:
				var c: Vector2 = pos + Vector2(0.0, -rad * 0.72)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-rad * 0.68, rad * 0.24), c + Vector2(-rad * 0.78, -rad * 0.48), c + Vector2(-rad * 0.28, -rad * 0.05), c + Vector2(0.0, -rad * 0.72), c + Vector2(rad * 0.28, -rad * 0.05), c + Vector2(rad * 0.78, -rad * 0.48), c + Vector2(rad * 0.68, rad * 0.24)]), Color("ffd700"))
				draw_circle(c + Vector2(0.0, -rad * 0.05), rad * 0.18, Color("ff1744"))
			else:
				draw_arc(pos, rad * 0.56, 0.2, PI - 0.2, 8, Color("fff59d"), max(1.8, rad * 0.14))

func draw_food_shape(center: Vector2, rad: float, food_id: String, color: Color) -> void:
	draw_soft_glow(center, rad, color)
	match food_id:
		"berry":
			var r_b: float = rad * 0.56
			draw_circle(center + Vector2(-rad * 0.36, rad * 0.22), r_b, color.darkened(0.1))
			draw_circle(center + Vector2(rad * 0.36, rad * 0.22), r_b, color.darkened(0.1))
			draw_circle(center + Vector2(0.0, -rad * 0.28), r_b * 1.05, color.lightened(0.08))
			draw_circle(center + Vector2(-rad * 0.18, -rad * 0.42), r_b * 0.28, Color(1, 1, 1, 0.7))
			var leaf_c: Vector2 = center + Vector2(0.0, -rad * 0.92)
			draw_colored_polygon(PackedVector2Array([leaf_c, leaf_c + Vector2(rad * 0.48, -rad * 0.28), leaf_c + Vector2(rad * 0.12, -rad * 0.46)]), Color("2ecc71"))
			draw_line(center + Vector2(0.0, -rad * 0.65), leaf_c, Color("1e8449"), max(1.5, rad * 0.12))
		"cherry":
			var rc: float = rad * 0.52
			var c1: Vector2 = center + Vector2(-rad * 0.42, rad * 0.34)
			var c2: Vector2 = center + Vector2(rad * 0.42, rad * 0.28)
			var top: Vector2 = center + Vector2(0.0, -rad * 0.95)
			draw_line(c1, top, Color("27ae60"), max(1.5, rad * 0.13))
			draw_line(c2, top, Color("27ae60"), max(1.5, rad * 0.13))
			draw_circle(c1, rc, color)
			draw_circle(c2, rc, color.lightened(0.08))
		"melon":
			draw_arc(center + Vector2(0.0, -rad * 0.2), rad * 0.95, 0.0, PI, 14, Color("2ecc71"), max(3.0, rad * 0.32))
			var pts_m: PackedVector2Array = PackedVector2Array()
			pts_m.append(center + Vector2(-rad * 0.85, -rad * 0.2))
			for i in range(11):
				var a: float = PI * (float(i) / 10.0)
				pts_m.append(center + Vector2(cos(a) * rad * 0.82, -rad * 0.2 + sin(a) * rad * 0.82))
			draw_colored_polygon(pts_m, color)
			draw_circle(center + Vector2(-rad * 0.28, rad * 0.15), max(1.4, rad * 0.12), Color.BLACK)
			draw_circle(center + Vector2(rad * 0.28, rad * 0.15), max(1.4, rad * 0.12), Color.BLACK)
			draw_circle(center + Vector2(0.0, rad * 0.36), max(1.4, rad * 0.12), Color.BLACK)
		"gem":
			var pts: PackedVector2Array = PackedVector2Array([center + Vector2(0.0, -rad * 1.25), center + Vector2(rad * 0.85, -rad * 0.25), center + Vector2(rad * 0.65, rad * 0.95), center + Vector2(0.0, rad * 1.2), center + Vector2(-rad * 0.65, rad * 0.95), center + Vector2(-rad * 0.85, -rad * 0.25)])
			draw_colored_polygon(pts, color)
			draw_polyline(pts, Color(1, 1, 1, 0.65), max(1.2, rad * 0.1))
		"bolt":
			draw_colored_polygon(PackedVector2Array([center + Vector2(rad * 0.18, -rad * 1.22), center + Vector2(-rad * 0.65, rad * 0.08), center + Vector2(-rad * 0.02, rad * 0.08), center + Vector2(-rad * 0.22, rad * 1.22), center + Vector2(rad * 0.68, -rad * 0.12), center + Vector2(rad * 0.02, -rad * 0.12)]), color)
		"star":
			var pts_s: PackedVector2Array = PackedVector2Array()
			for i in range(10):
				var ang: float = -PI * 0.5 + i * (PI / 5.0)
				pts_s.append(center + Vector2(cos(ang), sin(ang)) * (rad * (1.28 if i % 2 == 0 else 0.54)))
			draw_colored_polygon(pts_s, color)
		"pizza":
			draw_colored_polygon(PackedVector2Array([center + Vector2(0.0, rad * 1.1), center + Vector2(-rad * 0.95, -rad * 0.85), center + Vector2(rad * 0.95, -rad * 0.85)]), color)
			draw_line(center + Vector2(-rad * 0.95, -rad * 0.85), center + Vector2(rad * 0.95, -rad * 0.85), Color("d87d2e"), max(3.5, rad * 0.3))
			draw_circle(center + Vector2(-rad * 0.25, -rad * 0.2), max(1.8, rad * 0.18), Color("d32f2f"))
			draw_circle(center + Vector2(rad * 0.28, -rad * 0.32), max(1.8, rad * 0.18), Color("d32f2f"))
			draw_circle(center + Vector2(0.0, rad * 0.28), max(1.6, rad * 0.16), Color("d32f2f"))
		"heart":
			var rh: float = rad * 0.55
			draw_circle(center + Vector2(-rad * 0.4, -rad * 0.22), rh, color)
			draw_circle(center + Vector2(rad * 0.4, -rad * 0.22), rh, color)
			draw_colored_polygon(PackedVector2Array([center + Vector2(-rad * 0.92, -rad * 0.08), center + Vector2(rad * 0.92, -rad * 0.08), center + Vector2(0.0, rad * 1.08)]), color)
		"rainbow":
			var rc_col: Color = Color.from_hsv(fmod(anim_time * 0.65, 1.0), 0.9, 1.0)
			draw_circle(center, rad, rc_col)
			draw_arc(center, rad * 1.18, 0.0, TAU, 16, Color(1, 1, 1, 0.7), 2.0)
			draw_circle(center + Vector2(-rad * 0.28, -rad * 0.28), rad * 0.28, Color.WHITE)
		_:
			draw_circle(center, rad, color)
			draw_circle(center + Vector2(-rad * 0.28, -rad * 0.28), rad * 0.3, Color(1, 1, 1, 0.68))

func draw_bonus_shape(center: Vector2, rad: float, bonus_id: String, color: Color) -> void:
	draw_soft_glow(center, rad, color)
	match bonus_id:
		"diamond":
			draw_colored_polygon(PackedVector2Array([center + Vector2(0.0, -rad * 1.15), center + Vector2(rad * 1.05, 0.0), center + Vector2(0.0, rad * 1.15), center + Vector2(-rad * 1.05, 0.0)]), color)
			draw_colored_polygon(PackedVector2Array([center + Vector2(0.0, -rad * 0.7), center + Vector2(rad * 0.62, 0.0), center + Vector2(0.0, rad * 0.7), center + Vector2(-rad * 0.62, 0.0)]), Color(1, 1, 1, 0.55))
		"coin":
			draw_circle(center, rad * 0.95, color)
			draw_arc(center, rad * 0.72, 0.0, TAU, 20, color.darkened(0.32), max(2.0, rad * 0.14))
			draw_circle(center, rad * 0.28, Color(1, 1, 1, 0.55))
		"crown":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-rad * 0.95, rad * 0.6), center + Vector2(-rad * 1.05, -rad * 0.55), center + Vector2(-rad * 0.38, -rad * 0.05), center + Vector2(0.0, -rad * 0.95), center + Vector2(rad * 0.38, -rad * 0.05), center + Vector2(rad * 1.05, -rad * 0.55), center + Vector2(rad * 0.95, rad * 0.6)]), color)
			draw_circle(center + Vector2(0.0, rad * 0.12), rad * 0.24, Color("ff4757"))
		"trophy":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-rad * 0.72, -rad * 0.8), center + Vector2(rad * 0.72, -rad * 0.8), center + Vector2(rad * 0.42, rad * 0.15), center + Vector2(-rad * 0.42, rad * 0.15)]), color)
			draw_rect(Rect2(center.x - rad * 0.18, center.y + rad * 0.15, rad * 0.36, rad * 0.48), color.darkened(0.12), true)
			draw_rect(Rect2(center.x - rad * 0.58, center.y + rad * 0.6, rad * 1.16, rad * 0.28), color, true)
		"meteor":
			draw_line(center + Vector2(-rad * 0.9, -rad * 0.9), center, Color("ff9e00"), max(4.0, rad * 0.6))
			draw_circle(center, rad * 0.82, color)
			draw_circle(center + Vector2(rad * 0.15, rad * 0.15), rad * 0.42, Color("ffeb3b"))
		_:
			draw_circle(center, rad, color)
			draw_circle(center, rad * 0.34, Color.WHITE)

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
	var sc: Dictionary = active_snake_colors()
	var a3: Dictionary = active_3d_colors()
	var sid: String = active_snake_id()
	var grid_col: Color = t["grid"]
	var border_col: Color = a3["border"]
	var head_col: Color = sc["head"]
	var body_col: Color = sc["body"]
	var outline_col: Color = sc["outline"]
	var food_col: Color = active_food_color()
	var bonus_col: Color = active_bonus_color()
	var obs_col: Color = t["obs"]
	var obs_border_col: Color = t["obs_border"]
	var muted_col: Color = t["muted"]

	var horizon_y: float = offset_y + 155.0
	draw_rect(Rect2(0.0, offset_y - 4.0, VIEW_W, 159.0), a3["sky"], true)
	for i in range(stars_3d.size()):
		var sp: Vector2 = stars_3d[i]
		var twinkle: float = 0.25 + 0.55 * abs(sin(anim_time * 1.8 + float(i) * 0.9))
		draw_circle(sp, 1.6 if i % 3 != 0 else 2.6, Color(head_col.r, head_col.g, head_col.b, twinkle))
	var hz_col: Color = a3["horizon"]
	draw_3d_sky_decor(horizon_y, hz_col)
	draw_line(Vector2(0.0, horizon_y), Vector2(VIEW_W, horizon_y), Color(hz_col.r, hz_col.g, hz_col.b, 0.45), 6.0)
	draw_line(Vector2(0.0, horizon_y), Vector2(VIEW_W, horizon_y), hz_col, 1.8)

	var fl_tl: Vector2 = project_3d(0.0, 0.0, 0.0)
	var fl_tr: Vector2 = project_3d(GRID_WIDTH, 0.0, 0.0)
	var fl_br: Vector2 = project_3d(GRID_WIDTH, GRID_HEIGHT, 0.0)
	var fl_bl: Vector2 = project_3d(0.0, GRID_HEIGHT, 0.0)
	draw_colored_polygon(PackedVector2Array([fl_tl, fl_tr, fl_br, fl_bl]), a3["floor"])

	for x in range(GRID_WIDTH + 1):
		draw_line(project_3d(x, 0.0, 0.0), project_3d(x, GRID_HEIGHT, 0.0), grid_col.lightened(0.18), 1.1)
	for y in range(GRID_HEIGHT + 1):
		draw_line(project_3d(0.0, y, 0.0), project_3d(GRID_WIDTH, y, 0.0), grid_col.lightened(0.18), 1.1)

	var wall_h: float = 30.0
	var wt_tl: Vector2 = project_3d(0.0, 0.0, wall_h)
	var wt_tr: Vector2 = project_3d(GRID_WIDTH, 0.0, wall_h)
	var wt_bl: Vector2 = project_3d(0.0, GRID_HEIGHT, wall_h)
	var wt_br: Vector2 = project_3d(GRID_WIDTH, GRID_HEIGHT, wall_h)
	draw_colored_polygon(PackedVector2Array([fl_tl, fl_tr, wt_tr, wt_tl]), border_col.darkened(0.25))
	draw_colored_polygon(PackedVector2Array([fl_tl, fl_bl, wt_bl, wt_tl]), border_col.darkened(0.45))
	draw_colored_polygon(PackedVector2Array([fl_tr, fl_br, wt_br, wt_tr]), border_col.darkened(0.45))
	draw_line(wt_tl, wt_tr, hz_col, 2.5)
	draw_line(wt_tl, wt_bl, border_col.lightened(0.25), 2.2)
	draw_line(wt_tr, wt_br, border_col.lightened(0.25), 2.2)
	draw_polyline(PackedVector2Array([fl_tl, fl_tr, fl_br, fl_bl, fl_tl]), border_col.lightened(0.1), 3.0)

	var prog: float = clamp(move_timer / move_delay, 0.0, 1.0)
	if state == State.GAME_OVER or state == State.VICTORY or paused:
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

	for p3 in snake_gpos:
		draw_circle(project_3d(p3.x, p3.y, 0.0), 17.5 * persp_at(p3.y), Color(0, 0, 0, 0.34))

	for i in range(snake_gpos.size() - 1):
		var a: Vector2 = snake_gpos[i]
		var b: Vector2 = snake_gpos[i + 1]
		if a.distance_to(b) <= 1.6:
			var avg_p: float = persp_at((a.y + b.y) * 0.5)
			var bulge: float = 1.0 + max(swallow_bulge_for_segment(i), swallow_bulge_for_segment(i + 1)) * 0.65
			draw_line(project_3d(a.x, a.y, 7.0), project_3d(b.x, b.y, 7.0), outline_col, 31.0 * avg_p * bulge, true)
			draw_line(project_3d(a.x, a.y, 16.0), project_3d(b.x, b.y, 16.0), body_col, 26.0 * avg_p * bulge, true)

	var draw_list: Array[Dictionary] = []
	for obs in obstacles:
		draw_list.append({"y": float(obs.y) + 0.5, "type": "obs", "pos": obs})
	draw_list.append({"y": float(food.y) + 0.5, "type": "food", "pos": food})
	if bonus_active:
		draw_list.append({"y": float(bonus_food.y) + 0.5, "type": "bonus", "pos": bonus_food})
	for i in range(snake_gpos.size()):
		draw_list.append({"y": snake_gpos[i].y, "type": "snake", "gp": snake_gpos[i], "idx": i, "is_head": i == 0})
	for p in particles_3d:
		draw_list.append({"y": float(p["gy"]), "type": "part", "p": p})

	draw_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))

	var pulse: float = 1.0 + 0.14 * sin(anim_time * 6.0)
	var eq_food_id: String = String(equipped_items["food"])
	var eq_bonus_id: String = String(equipped_items["bonus"])
	var blinking: bool = fmod(anim_time, 3.6) > 3.45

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
				var rad: float = 15.0 * persp_at(f.y + 0.5) * pulse
				draw_circle(fc_base, rad * (0.95 - f_h * 0.01), Color(0, 0, 0, 0.36))
				draw_food_shape(fc_top, rad, eq_food_id, food_col)
			"bonus":
				var b: Vector2i = item["pos"]
				var b_h: float = 24.0 + 7.0 * sin(anim_time * 8.0)
				var bc_base: Vector2 = project_3d(b.x + 0.5, b.y + 0.5, 0.0)
				var bc_top: Vector2 = project_3d(b.x + 0.5, b.y + 0.5, b_h)
				var brad: float = 21.0 * persp_at(b.y + 0.5) * (1.0 + 0.16 * sin(anim_time * (16.0 if bonus_timer <= 2.2 else 9.0)))
				draw_circle(bc_base, brad * 0.9, Color(0, 0, 0, 0.4))
				if bonus_timer <= 2.2:
					draw_arc(bc_top, brad * 1.45, 0.0, TAU * (bonus_timer / 2.2), 20, Color("ff5252"), 3.0)
				draw_bonus_shape(bc_top, brad, eq_bonus_id, bonus_col)
			"snake":
				var gp: Vector2 = item["gp"]
				var idx: int = int(item["idx"])
				var is_head: bool = bool(item["is_head"])
				var sp: float = persp_at(gp.y)
				var bulge: float = 1.0 + swallow_bulge_for_segment(idx)
				if is_head:
					bulge += mouth_open * 0.12
					if ghost_timer > 0.0: bulge += 0.16
				var r: float = (18.5 if is_head else 16.0) * sp * bulge
				var head_lift: float = 17.5 + (14.0 if (is_head and ghost_timer > 0.0) else 0.0)
				var bot: Vector2 = project_3d(gp.x, gp.y, 7.0 + (12.0 if (is_head and ghost_timer > 0.0) else 0.0))
				var top: Vector2 = project_3d(gp.x, gp.y, head_lift if is_head else 15.5)
				draw_circle(bot, r, outline_col)
				if is_head: draw_soft_glow(top, r, head_col)
				var seg_col: Color = head_col if is_head else body_col
				if is_head and ghost_timer > 0.0 and int(anim_time * 16.0) % 2 == 0: seg_col = Color.WHITE
				draw_circle(top, r * 0.96, seg_col)
				draw_snake_segment_decor(top, r * 0.96, sid, idx, is_head)
				if is_head:
					var dv: Vector2 = Vector2(direction.x, direction.y)
					var perp: Vector2 = Vector2(-dv.y, dv.x)
					if mouth_open > 0.08:
						var m_tip: Vector2 = project_3d(gp.x + dv.x * 0.48, gp.y + dv.y * 0.48, head_lift)
						var m_l: Vector2 = project_3d(gp.x + dv.x * 0.12 + perp.x * (0.28 * mouth_open), gp.y + dv.y * 0.12 + perp.y * (0.28 * mouth_open), head_lift - 1.0)
						var m_r: Vector2 = project_3d(gp.x + dv.x * 0.12 - perp.x * (0.28 * mouth_open), gp.y + dv.y * 0.12 - perp.y * (0.28 * mouth_open), head_lift - 1.0)
						draw_colored_polygon(PackedVector2Array([m_tip, m_l, m_r]), Color(0.08, 0.02, 0.03, 0.92))
						draw_line(m_tip, m_l, food_col.darkened(0.1), 2.5 * sp)
						draw_line(m_tip, m_r, food_col.darkened(0.1), 2.5 * sp)
					elif int(anim_time * 1.6) % 3 == 0:
						draw_line(project_3d(gp.x + dv.x * 0.42, gp.y + dv.y * 0.42, head_lift - 1.0), project_3d(gp.x + dv.x * 0.85, gp.y + dv.y * 0.85, head_lift - 3.0), food_col, 3.0 * sp)
					var eye1: Vector2 = project_3d(gp.x + dv.x * 0.16 + perp.x * 0.2, gp.y + dv.y * 0.16 + perp.y * 0.2, head_lift + 4.5)
					var eye2: Vector2 = project_3d(gp.x + dv.x * 0.16 - perp.x * 0.2, gp.y + dv.y * 0.16 - perp.y * 0.2, head_lift + 4.5)
					if blinking:
						draw_line(eye1 + Vector2(-3, 0), eye1 + Vector2(3, 0), Color.BLACK, 2.0 * sp)
						draw_line(eye2 + Vector2(-3, 0), eye2 + Vector2(3, 0), Color.BLACK, 2.0 * sp)
					else:
						draw_circle(eye1, 4.0 * sp, Color.BLACK)
						draw_circle(eye2, 4.0 * sp, Color.BLACK)
						draw_circle(eye1 + Vector2(-1.0, -1.0), 1.4 * sp, Color.WHITE)
						draw_circle(eye2 + Vector2(-1.0, -1.0), 1.4 * sp, Color.WHITE)
			"part":
				var p: Dictionary = item["p"]
				var pc: Vector2 = project_3d(float(p["gx"]), float(p["gy"]), float(p["h"]))
				draw_custom_particle(p, pc, persp_at(float(p["gy"])))

	draw_centered_text("2x ТАП ПО ПОЛЮ — 2D / 3D", offset_y + GRID_HEIGHT * CELL_SIZE + 22.0, 17, muted_col)

func draw_smooth_snake() -> void:
	var t: Dictionary = theme()
	var sc: Dictionary = active_snake_colors()
	var sid: String = active_snake_id()
	var outline_col: Color = sc["outline"]
	var body_col: Color = sc["body"]
	var head_col: Color = sc["head"]
	var food_col: Color = active_food_color()
	var bg_col: Color = t["bg"]

	var prog: float = clamp(move_timer / move_delay, 0.0, 1.0)
	if state == State.GAME_OVER or state == State.VICTORY or paused:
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

	for p in pts:
		draw_circle(p + Vector2(3, 5), body_radius * 0.96, Color(0, 0, 0, 0.25))

	if pts.size() > 0:
		draw_soft_glow(pts[0], body_radius, head_col)

	for i in range(pts.size() - 1):
		if pts[i].distance_to(pts[i + 1]) <= CELL_SIZE * 1.6:
			var bulge: float = 1.0 + max(swallow_bulge_for_segment(i), swallow_bulge_for_segment(i + 1)) * 0.65
			draw_line(pts[i], pts[i + 1], outline_col, outline_radius * 2.0 * bulge, true)
	for i in range(pts.size()):
		var bulge_o: float = 1.0 + swallow_bulge_for_segment(i)
		if i == 0:
			bulge_o += mouth_open * 0.12
			if ghost_timer > 0.0: bulge_o += 0.16
		draw_circle(pts[i], outline_radius * bulge_o, outline_col)

	for i in range(pts.size() - 1):
		if pts[i].distance_to(pts[i + 1]) <= CELL_SIZE * 1.6:
			var bulge_b: float = 1.0 + max(swallow_bulge_for_segment(i), swallow_bulge_for_segment(i + 1)) * 0.65
			draw_line(pts[i], pts[i + 1], body_col, body_radius * 2.0 * bulge_b, true)
	for i in range(pts.size() - 1, -1, -1):
		var col: Color = head_col if i == 0 else body_col
		if i == 0 and ghost_timer > 0.0 and int(anim_time * 16.0) % 2 == 0: col = Color.WHITE
		var bulge_c: float = 1.0 + swallow_bulge_for_segment(i)
		if i == 0:
			bulge_c += mouth_open * 0.12
			if ghost_timer > 0.0: bulge_c += 0.16
		var rr: float = body_radius * (1.06 if i == 0 else 1.0) * bulge_c
		draw_circle(pts[i], rr, col)
		draw_snake_segment_decor(pts[i], rr, sid, i, i == 0)

	if pts.size() > 0:
		var head: Vector2 = pts[0]
		var dir_v: Vector2 = Vector2(direction.x, direction.y)
		var perp: Vector2 = Vector2(-dir_v.y, dir_v.x)

		if mouth_open > 0.08:
			var m_tip: Vector2 = head + dir_v * (body_radius * 1.18)
			var m_l: Vector2 = head + dir_v * (body_radius * 0.15) + perp * (body_radius * 0.78 * mouth_open)
			var m_r: Vector2 = head + dir_v * (body_radius * 0.15) - perp * (body_radius * 0.78 * mouth_open)
			draw_colored_polygon(PackedVector2Array([m_tip, m_l, m_r]), Color(0.08, 0.02, 0.03, 0.94))
			draw_line(m_tip, m_l, food_col.darkened(0.05), 3.0)
			draw_line(m_tip, m_r, food_col.darkened(0.05), 3.0)
		elif int(anim_time * 1.6) % 3 == 0:
			var base: Vector2 = head + dir_v * (body_radius * 0.9)
			var mid: Vector2 = base + dir_v * 11.0
			draw_line(base, mid, food_col, 3.0)
			draw_line(mid, mid + dir_v * 6.0 + perp * 4.5, food_col, 2.0)
			draw_line(mid, mid + dir_v * 6.0 - perp * 4.5, food_col, 2.0)

		var eye1: Vector2 = head + dir_v * 6.0 + perp * 7.0
		var eye2: Vector2 = head + dir_v * 6.0 - perp * 7.0
		if fmod(anim_time, 3.6) > 3.45:
			draw_line(eye1 - perp * 3.5, eye1 + perp * 3.5, bg_col, 2.6)
			draw_line(eye2 - perp * 3.5, eye2 + perp * 3.5, bg_col, 2.6)
		else:
			draw_circle(eye1, 4.5, bg_col)
			draw_circle(eye2, 4.5, bg_col)
			draw_circle(eye1 + dir_v * 1.2, 1.8, Color.WHITE)
			draw_circle(eye2 + dir_v * 1.2, 1.8, Color.WHITE)

func draw_shop_preview(cat: String, item: Dictionary, center: Vector2) -> void:
	var t: Dictionary = theme()
	var id: String = String(item["id"])
	match cat:
		"snake":
			var hc: Color = item.get("head", t["head"])
			var bc: Color = item.get("body", t["body"])
			var oc: Color = item.get("outline", t["outline"])
			var p1: Vector2 = center + Vector2(-22, 4)
			var p2: Vector2 = center + Vector2(-6, 4)
			var p3: Vector2 = center + Vector2(10, -4)
			var p4: Vector2 = center + Vector2(22, -4)
			draw_line(p1, p2, oc, 16.0, true)
			draw_line(p2, p3, oc, 16.0, true)
			draw_line(p3, p4, oc, 18.0, true)
			draw_line(p1, p2, bc, 11.5, true)
			draw_line(p2, p3, bc, 11.5, true)
			draw_snake_segment_decor(p2, 8.0, id, 1, false)
			draw_snake_segment_decor(p3, 8.0, id, 2, false)
			draw_circle(p4, 8.5, hc)
			draw_snake_segment_decor(p4, 8.5, id, 0, true)
			draw_circle(p4 + Vector2(2.5, -2.5), 1.8, Color.BLACK)
		"food":
			draw_food_shape(center, 16.0, id, item.get("color", t["food"]))
		"bonus":
			draw_bonus_shape(center, 18.0, id, item.get("color", t["bonus"]))
		"trail":
			var tc: Color = item.get("color", Color.GRAY)
			var fake_p: Dictionary = {"pos": center, "color": tc, "type": id, "size": 12.0, "life": 0.45, "max_life": 0.5, "angle": 0.3}
			if id == "default":
				draw_circle(center, 6.0, Color(0.5, 0.5, 0.5, 0.4))
			else:
				draw_custom_particle(fake_p, center + Vector2(-12, 4), 0.75)
				draw_custom_particle(fake_p, center + Vector2(6, -2), 1.0)
		"map2d":
			var pr: Rect2 = Rect2(center.x - 28, center.y - 24, 56, 48)
			draw_rect(pr, item.get("bg", t["bg"]), true)
			var gr: Color = item.get("grid", t["grid"])
			for i in range(1, 4):
				draw_line(Vector2(pr.position.x + i * 14, pr.position.y), Vector2(pr.position.x + i * 14, pr.end.y), gr, 1.2)
				draw_line(Vector2(pr.position.x, pr.position.y + i * 12), Vector2(pr.end.x, pr.position.y + i * 12), gr, 1.2)
			draw_rect(pr, item.get("border", t["border"]), false, 2.5)
		"map3d":
			var hz: Color = item.get("horizon", t["head"])
			var pr3: Rect2 = Rect2(center.x - 28, center.y - 24, 56, 48)
			var mid_y: float = pr3.position.y + 20
			draw_rect(Rect2(pr3.position.x, pr3.position.y, pr3.size.x, 20), item.get("sky", t["grid"].darkened(0.65)), true)
			draw_rect(Rect2(pr3.position.x, mid_y, pr3.size.x, 28), item.get("floor", t["grid"].darkened(0.38)), true)
			draw_line(Vector2(pr3.position.x, mid_y), Vector2(pr3.end.x, mid_y), hz, 2.5)
			draw_line(Vector2(center.x - 8, mid_y), Vector2(pr3.position.x, pr3.end.y), hz.darkened(0.3), 1.0)
			draw_line(Vector2(center.x + 8, mid_y), Vector2(pr3.end.x, pr3.end.y), hz.darkened(0.3), 1.0)
			draw_rect(pr3, hz.darkened(0.25), false, 2.0)

func draw_shop() -> void:
	var t: Dictionary = theme()
	var head_col: Color = t["head"]
	var text_col: Color = t["text"]
	var muted_col: Color = t["muted"]
	var bonus_col: Color = t["bonus"]

	var cat: String = SHOP_CATEGORIES[shop_cat_index]
	var items: Array = SHOP_ITEMS[cat]
	var owned: Array = owned_items[cat]
	var eq_id: String = String(equipped_items[cat])

	for i in range(items.size()):
		var item: Dictionary = items[i]
		var r: Rect2 = shop_item_rect(i)
		if r.end.y < 235.0 or r.position.y > VIEW_H:
			continue
		var id: String = String(item["id"])
		var price: int = int(item["price"])
		var is_owned: bool = owned.has(id)
		var is_eq: bool = (eq_id == id)

		var fill: Color = Color(0.12, 0.24, 0.18, 0.94) if is_eq else Color(0.09, 0.12, 0.14, 0.90)
		var border: Color = bonus_col if is_eq else Color(1, 1, 1, 0.12)
		draw_modern_box(r, fill, border, 20, 2 if is_eq else 1, 0.30)

		draw_shop_preview(cat, item, Vector2(r.position.x + 54, r.position.y + r.size.y * 0.5))

		var label: String = String(item["name"])
		if item.has("desc"):
			draw_string(ThemeDB.fallback_font, Vector2(r.position.x + 104, r.position.y + 42), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, text_col)
			draw_string(ThemeDB.fallback_font, Vector2(r.position.x + 104, r.position.y + 70), String(item["desc"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, muted_col)
		else:
			draw_string(ThemeDB.fallback_font, Vector2(r.position.x + 104, r.position.y + 56), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, text_col)

		var status_text: String = ""
		var status_col: Color = muted_col
		if is_eq:
			status_text = "ВЫБРАНО"
			status_col = head_col
		elif is_owned:
			status_text = "ВЫБРАТЬ"
			status_col = text_col
		else:
			status_text = "%d ОЧК." % price
			status_col = bonus_col if coins >= price else Color("ff6b6b")
		var sw: float = ThemeDB.fallback_font.get_string_size(status_text, HORIZONTAL_ALIGNMENT_RIGHT, -1, 22).x
		draw_string(ThemeDB.fallback_font, Vector2(r.end.x - sw - 24, r.position.y + 56), status_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, status_col)

	for p in particles:
		draw_custom_particle(p)

	draw_rect(Rect2(0, 0, VIEW_W, 246.0 + safe_top * 0.4), t["bg"], true)
	draw_button(btn_shop_back, "НАЗАД", false, 22)
	draw_centered_text("МАГАЗИН", 78 + safe_top, 42, head_col)
	draw_centered_text("ОЧКИ: %d" % coins, 140 + safe_top * 0.5, 24, bonus_col)
	for i in range(SHOP_CATEGORIES.size()):
		draw_button(shop_tab_rect(i), SHOP_CAT_LABELS[i], i == shop_cat_index, 18)

func draw_donate() -> void:
	var t: Dictionary = theme()
	var head_col: Color = t["head"]
	var bonus_col: Color = t["bonus"]

	draw_button(btn_donate_back, "НАЗАД", false, 22)
	draw_centered_text("ПОПОЛНИТЬ ОЧКИ", 84 + safe_top, 38, head_col)
	draw_centered_text("БАЛАНС: %d" % coins, 142 + safe_top, 26, bonus_col)

	for i in range(SHOP_PACKS.size()):
		var pack: Dictionary = SHOP_PACKS[i]
		var r: Rect2 = donate_pack_rect(i)
		draw_modern_box(r, Color(0.10, 0.14, 0.17, 0.94), Color(1, 1, 1, 0.16), 22, 2, 0.35)
		draw_circle(Vector2(r.position.x + 56, r.position.y + r.size.y * 0.5), 24.0, bonus_col)
		draw_circle(Vector2(r.position.x + 56, r.position.y + r.size.y * 0.5), 10.0, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(r.position.x + 102, r.position.y + 52), "%d ОЧКОВ" % int(pack["coins"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(r.position.x + 102, r.position.y + 82), String(pack["tag"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("2ecc71"))
		var p_btn: Rect2 = Rect2(r.end.x - 155, r.position.y + 24, 132, 60)
		draw_modern_box(p_btn, Color("2ecc71"), Color.WHITE, 16, 1, 0.25)
		draw_centered_text(String(pack["price"]), p_btn.position.y + 39, 24, Color.WHITE, p_btn.get_center().x)

	for p in particles:
		draw_custom_particle(p)

func _draw() -> void:
	var t: Dictionary = theme()
	var bg_col: Color = t["bg"]
	var grid_col: Color = t["grid"]
	var head_col: Color = t["head"]
	var body_col: Color = t["body"]
	var food_col: Color = active_food_color()
	var bonus_col: Color = active_bonus_color()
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

			draw_circle(demo_target, 12.0 + 3.0 * sin(anim_time * 6.0), Color(food_col.r, food_col.g, food_col.b, 0.45))
			for i in range(demo_snake.size() - 1, -1, -1):
				var dp: Vector2 = demo_snake[i]
				draw_circle(dp, 16.0 if i == 0 else 13.0, Color(head_col.r, head_col.g, head_col.b, 0.32) if i == 0 else Color(body_col.r, body_col.g, body_col.b, 0.22))

			draw_circle(Vector2(VIEW_W * 0.5, 490), 210, Color(body_col.r, body_col.g, body_col.b, 0.11 + 0.03 * sin(anim_time * 2.5)))
			draw_centered_text("Nokia Snake", 490, 84, head_col)
			draw_centered_text("By Ruslan", 550, 30, muted_col)
			draw_button(btn_splash_play, "ИГРАТЬ", true, 34)

		State.MENU:
			for x in range(0, int(VIEW_W), 48):
				draw_line(Vector2(x, 0), Vector2(x, VIEW_H), grid_col, 1.0)
			for y in range(0, int(VIEW_H), 48):
				draw_line(Vector2(0, y), Vector2(VIEW_W, y), grid_col, 1.0)

			# Современный кошелёк с кнопкой "+"
			draw_modern_box(wallet_rect, Color(0.11, 0.14, 0.16, 0.92), bonus_col, 28, 2, 0.3)
			draw_circle(Vector2(wallet_rect.position.x + 28, wallet_rect.position.y + 28), 13.0, bonus_col)
			draw_circle(Vector2(wallet_rect.position.x + 28, wallet_rect.position.y + 28), 5.0, Color.WHITE)
			draw_string(ThemeDB.fallback_font, Vector2(wallet_rect.position.x + 50, wallet_rect.position.y + 36), str(coins), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, bonus_col)
			draw_modern_box(btn_wallet_plus, Color("2ecc71"), Color.WHITE, 20, 1, 0.25)
			draw_centered_text("+", btn_wallet_plus.position.y + 31, 30, Color.WHITE, btn_wallet_plus.get_center().x)

			draw_centered_text("Nokia Snake", 270, 68, head_col)
			draw_centered_text("РЕКОРД: %d" % high_score, 350, 26, muted_col)
			draw_button(btn_main_start, "СТАРТ", true, 36)
			draw_button(btn_main_shop, "МАГАЗИН", false, 28)
			draw_button(btn_main_settings, "НАСТРОЙКИ", false, 28)

			if daily_msg_timer > 0.0:
				var da: float = clamp(daily_msg_timer, 0.0, 1.0)
				draw_centered_text(daily_msg_text, 850, 24, Color(bonus_col.r, bonus_col.g, bonus_col.b, da))

		State.SETTINGS:
			draw_button(btn_settings_back, "НАЗАД", false, 22)
			draw_centered_text("НАСТРОЙКИ", 120 + safe_top, 46, head_col)
			draw_centered_text("УПРАВЛЕНИЕ", 225, 24, text_col)
			draw_button(btn_ctrl_buttons, "КНОПКИ", control_mode == "buttons", 23)
			draw_button(btn_ctrl_swipes, "СВАЙПЫ", control_mode == "swipes", 23)
			draw_centered_text("СТИЛЬ И ЭКРАН", 360, 24, text_col)
			draw_button(btn_theme, "ТЕМА: %s" % theme_name, true, 22)
			draw_button(btn_crt, "CRT: ВКЛ" if crt_enabled else "CRT: ВЫКЛ", crt_enabled, 22)
			draw_centered_text("СКОРОСТЬ ЗМЕЙКИ", 480, 24, text_col)
			for lvl in range(1, 6):
				draw_button(speed_btn_rect(lvl), str(lvl), speed_level == lvl, 28)
			draw_centered_text("РЕЖИМ ИГРЫ", 598, 24, text_col)
			draw_button(btn_mode_classic, "КЛАССИКА", game_mode == "classic", 22)
			draw_button(btn_mode_obstacles, "ПРЕПЯТСТВИЯ", game_mode == "obstacles", 21)
			if game_mode == "obstacles":
				draw_button(btn_map, "КАРТА: %s" % map_name(), true, 21)
			draw_button(btn_walls, "СТЕНЫ: ПРОХОД (НЕТ)" if wrap_walls else "СТЕНЫ: СМЕРТЬ (ДА)", wrap_walls, 22)
			draw_button(btn_sound, "ЗВУК: ВКЛ" if sound_enabled else "ЗВУК: ВЫКЛ", sound_enabled, 22)
			draw_button(btn_vibrate, "ВИБРО: ВКЛ" if vibrate_enabled else "ВИБРО: ВЫКЛ", vibrate_enabled, 22)
			draw_button(btn_settings_done, "ГОТОВО", true, 30)

		State.SHOP:
			draw_shop()

		State.DONATE:
			draw_donate()

		State.PLAYING, State.GAME_OVER, State.VICTORY:
			draw_button(btn_to_menu, "МЕНЮ", false, 20)
			draw_button(btn_toggle_3d, "3D" if not is_3d_mode else "2D", is_3d_mode, 22)
			draw_button(btn_pause, "▶" if paused else "II", paused, 24)
			var mult: int = current_combo_mult()
			var hdr: String = "СЧЁТ: %d  ОЧКИ: %d" % [score, coins]
			if mult > 1:
				hdr += "  x%d" % mult
			draw_centered_text(hdr, 126 + safe_top * 0.5, 22, text_col)

			if max_hp > 0:
				var hp_str: String = "HP: " + "♥".repeat(hp) + "♡".repeat(max_hp - hp)
				draw_string(ThemeDB.fallback_font, Vector2(offset_x, offset_y - 10), hp_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("ff5252"))

			var board_w: float = GRID_WIDTH * CELL_SIZE
			var board_h: float = GRID_HEIGHT * CELL_SIZE
			if bonus_active:
				var ratio: float = clamp(bonus_timer / bonus_duration_current(), 0.0, 1.0)
				draw_rect(Rect2(offset_x + 150, offset_y - 22, board_w - 150, 12), grid_col, true)
				draw_rect(Rect2(offset_x + 150, offset_y - 22, (board_w - 150) * ratio, 12), bonus_col, true)
			else:
				var interval: int = bonus_interval_current()
				var left_to_bonus: int = interval - (food_eaten_count % interval)
				var b_txt: String = "БОНУС x3 ЧЕРЕЗ: %d" % left_to_bonus
				var bw: float = ThemeDB.fallback_font.get_string_size(b_txt, HORIZONTAL_ALIGNMENT_RIGHT, -1, 18).x
				draw_string(ThemeDB.fallback_font, Vector2(offset_x + board_w - bw, offset_y - 10), b_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, bonus_col)

			var board_center: Vector2 = Vector2(VIEW_W * 0.5, offset_y + board_h * 0.5)
			var z_scale: float = 1.0 + sin(mode_fx_zoom * PI) * 0.045
			var shake_off: Vector2 = Vector2.ZERO
			if shake_timer > 0.0:
				shake_off = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength)) * (shake_timer / 0.25)
			if mode_fx_zoom > 0.005 or shake_timer > 0.0:
				draw_set_transform((board_center - board_center * z_scale) + shake_off, 0.0, Vector2(z_scale, z_scale))

			if is_3d_mode:
				draw_3d_scene()
			else:
				var m2: Dictionary = active_2d_colors()
				draw_rect(Rect2(offset_x, offset_y, board_w, board_h), m2["bg"], true)
				draw_2d_map_decor(board_w, board_h, m2)
				draw_rect(Rect2(offset_x - 4, offset_y - 4, board_w + 8, board_h + 8), m2["border"], false, 4.0)

				for x in range(GRID_WIDTH + 1):
					draw_line(Vector2(offset_x + x * CELL_SIZE, offset_y), Vector2(offset_x + x * CELL_SIZE, offset_y + board_h), m2["grid"], 1.0)
				for y in range(GRID_HEIGHT + 1):
					draw_line(Vector2(offset_x, offset_y + y * CELL_SIZE), Vector2(offset_x + board_w, offset_y + y * CELL_SIZE), m2["grid"], 1.0)

				for obs in obstacles:
					var rect: Rect2 = Rect2(offset_x + obs.x * CELL_SIZE + 3, offset_y + obs.y * CELL_SIZE + 3, CELL_SIZE - 6, CELL_SIZE - 6)
					draw_modern_box(rect, obs_col, obs_border_col, 6, 2, 0.2)

				var pulse: float = 1.0 + 0.1 * sin(anim_time * 6.0)
				var food_c: Vector2 = cell_to_px(food)
				draw_circle(food_c + Vector2(2, 4), CELL_SIZE * 0.34, Color(0, 0, 0, 0.28))
				draw_food_shape(food_c, CELL_SIZE * 0.36 * pulse, String(equipped_items["food"]), food_col)

				if bonus_active:
					var bpulse: float = 1.0 + 0.16 * sin(anim_time * (16.0 if bonus_timer <= 2.2 else 9.0))
					var bonus_c: Vector2 = cell_to_px(bonus_food)
					draw_circle(bonus_c + Vector2(2, 5), CELL_SIZE * 0.48, Color(0, 0, 0, 0.3))
					if bonus_timer <= 2.2:
						draw_arc(bonus_c, CELL_SIZE * 0.72, 0.0, TAU * (bonus_timer / 2.2), 20, Color("ff5252"), 3.0)
					draw_bonus_shape(bonus_c, CELL_SIZE * 0.54 * bpulse, String(equipped_items["bonus"]), bonus_col)

				draw_smooth_snake()

				for p in particles:
					draw_custom_particle(p)

			if mode_fx_zoom > 0.005 or shake_timer > 0.0:
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			for ft in floating_texts:
				var f_alpha: float = clamp(float(ft["life"]) / float(ft["max_life"]), 0.0, 1.0)
				var f_col: Color = ft["color"]
				f_col.a = f_alpha
				var f_pos: Vector2 = ft["pos"]
				draw_centered_text(String(ft["text"]), f_pos.y, int(ft["size"]), f_col, f_pos.x)

			if mode_fx_wave > 0.01:
				var w_rad: float = (1.0 - mode_fx_wave) * 520.0 + 30.0
				draw_arc(board_center, w_rad, 0.0, TAU, 56, Color(head_col.r, head_col.g, head_col.b, mode_fx_wave * 0.55), 8.0 * mode_fx_wave + 2.0)
			if mode_fx_flash > 0.01:
				draw_rect(Rect2(0.0, 0.0, VIEW_W, VIEW_H), Color(head_col.r, head_col.g, head_col.b, mode_fx_flash * 0.14), true)

			if control_mode == "buttons":
				draw_button(btn_up, "▲", active_dir_btn == "up", 30)
				draw_button(btn_down, "▼", active_dir_btn == "down", 30)
				draw_button(btn_left, "◀", active_dir_btn == "left", 30)
				draw_button(btn_right, "▶", active_dir_btn == "right", 30)
			else:
				draw_centered_text("УПРАВЛЕНИЕ СВАЙПАМИ", 1140, 26, muted_col)

			if paused and state == State.PLAYING:
				draw_rect(Rect2(offset_x, offset_y, board_w, board_h), Color(0, 0, 0, 0.65), true)
				draw_centered_text("ПАУЗА", 395, 58, head_col)
				draw_button(btn_resume, "ПРОДОЛЖИТЬ", true, 26)
				draw_button(btn_pause_restart, "ЗАНОВО", false, 26)
				draw_button(btn_overlay_sound, "ЗВУК" if sound_enabled else "ТИХО", sound_enabled, 20)
				draw_button(btn_overlay_vib, "ВИБРО" if vibrate_enabled else "БЕЗ ВИБРО", vibrate_enabled, 20)
				draw_button(btn_overlay_menu, "В МЕНЮ", false, 26)

			if state == State.GAME_OVER:
				draw_rect(Rect2(offset_x, offset_y, board_w, board_h), Color(0, 0, 0, 0.70), true)
				draw_centered_text("ИГРА ОКОНЧЕНА", 440, 48, Color("ff6b6b"))
				draw_centered_text("Ваш счёт: %d" % score, 520, 34, text_col)
				draw_button(btn_restart, "ИГРАТЬ СНОВА", true, 30)
				draw_button(btn_gameover_menu, "В МЕНЮ", false, 28)

			if state == State.VICTORY:
				draw_rect(Rect2(offset_x, offset_y, board_w, board_h), Color(0, 0, 0, 0.70), true)
				draw_centered_text("ПОБЕДА!", 420, 60, bonus_col)
				draw_centered_text("Поле полностью заполнено! +100 очков", 500, 24, text_col)
				draw_button(btn_restart, "ИГРАТЬ СНОВА", true, 30)
				draw_button(btn_gameover_menu, "В МЕНЮ", false, 28)

	if crt_enabled:
		var scan_col: Color = Color(0, 0, 0, 0.14)
		for y in range(0, int(VIEW_H), 6):
			draw_line(Vector2(0, y), Vector2(VIEW_W, y), scan_col, 2.0)
