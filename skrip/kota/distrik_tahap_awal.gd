extends Node2D

@onready var kamera: Camera2D = $KameraDistrik
@onready var pemain: CharacterBody2D = $Pemain
@onready var arena_pemilahan: CanvasLayer = $ArenaPemilahan

const NORMAL_ZOOM: Vector2 = Vector2(0.85, 0.85)
const OVERVIEW_ZOOM: Vector2 = Vector2(0.40, 0.40)
var is_overview_mode: bool = false

var lokasi: Array[Label] = []
var gerak_peta: Tween

func _ready() -> void:
	var bingkai := Polygon2D.new()
	bingkai.polygon = PackedVector2Array([Vector2(-3000,-3000),Vector2(6000,-3000),Vector2(6000,5000),Vector2(-3000,5000)])
	bingkai.color = Color("102336")
	bingkai.z_index = -6
	add_child(bingkai)
	# Papan nama mengikuti fasad, tanpa menutupi jalur pejalan kaki.
	for tujuan in [
		["SD NEGERI BAHARI", 552, 118, 254, "fff1cd", "623431"],
		["TOKO OLAHRAGA", 438, 808, 196, "803c31", "fff2c6"],
		["BANK SAMPAH", 872, 808, 202, "14574f", "fff2c6"],
		["SASANA TINJU", 1574, 622, 175, "263f49", "ffdb97"],
		["PILAH", 1200, 1206, 116, "214e52", "fff3d2"]
	]:
		var label := Label.new()
		label.text = tujuan[0]
		label.add_theme_font_override("font",preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf"))
		label.z_index = -2
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.position = Vector2(tujuan[1]-tujuan[3]*0.5,tujuan[2])
		label.size = Vector2(tujuan[3],40)
		var gaya := StyleBoxFlat.new()
		gaya.bg_color = Color(tujuan[4])
		gaya.set_corner_radius_all(3)
		gaya.border_width_bottom = 3
		gaya.border_color = gaya.bg_color.darkened(.28)
		label.add_theme_stylebox_override("normal",gaya)
		label.add_theme_font_size_override("font_size",26)
		label.add_theme_color_override("font_color",Color(tujuan[5]))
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
			label.add_theme_font_size_override("font_size",28 if is_overview_mode else 26)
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
