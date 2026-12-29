extends Node2D

@onready var kamera: Camera2D = $KameraDistrik
@onready var pemain: CharacterBody2D = $Pemain
@onready var arena_pemilahan: CanvasLayer = $ArenaPemilahan

const NORMAL_ZOOM: Vector2 = Vector2(0.85, 0.85)
const OVERVIEW_ZOOM: Vector2 = Vector2(0.38, 0.38)
var is_overview_mode: bool = false

var lokasi: Array[Label] = []
var gerak_peta: Tween

func _ready() -> void:
	for tujuan in [["TOKO",Vector2(235,880)], ["BANK SAMPAH",Vector2(625,880)], ["GYM",Vector2(1460,850)], ["PILAH",Vector2(1200,1280)]]:
		var label := Label.new()
		label.text = tujuan[0]
		label.z_index = 8
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.position = tujuan[1] - Vector2(125,0)
		label.size.x = 250
		label.add_theme_font_size_override("font_size",23)
		label.add_theme_color_override("font_color",Color("ffdb72"))
		label.add_theme_color_override("font_outline_color",Color("112439"))
		label.add_theme_constant_override("outline_size",10)
		add_child(label)
		lokasi.append(label)

	if kamera:
		kamera.limit_left = 0
		kamera.limit_top = 0
		kamera.limit_right = 2400
		kamera.limit_bottom = 1600
		kamera.zoom = NORMAL_ZOOM
		
	var ach_mgr = get_node_or_null("AchievementManager")
	var ach_toast = get_node_or_null("AchievementToast")
	if ach_mgr and ach_toast:
		ach_mgr.achievement_unlocked.connect(func(_id, title, desc, bonus):
			ach_toast.tampilkan_toast(title, desc, bonus)
		)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		toggle_map_overview()

func toggle_map_overview() -> void:
	is_overview_mode = not is_overview_mode
	if kamera:
		if gerak_peta:
			gerak_peta.kill()
		var tween = create_tween().set_parallel(true)
		gerak_peta = tween
		for label in lokasi:
			label.add_theme_font_size_override("font_size",32 if is_overview_mode else 23)
		if is_overview_mode:
			tween.tween_property(kamera, "zoom", OVERVIEW_ZOOM, 0.35)
			tween.tween_property(kamera, "global_position", Vector2(1200, 800), 0.35)
		else:
			tween.tween_property(kamera, "zoom", NORMAL_ZOOM, 0.35)
			if pemain and is_instance_valid(pemain):
				tween.tween_property(kamera, "global_position", pemain.global_position, 0.35)

func _process(_delta: float) -> void:
	if is_overview_mode or (gerak_peta and gerak_peta.is_running()):
		return
		
	if pemain and is_instance_valid(pemain) and kamera:
		kamera.global_position = pemain.global_position
