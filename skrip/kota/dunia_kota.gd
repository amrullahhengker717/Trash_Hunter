extends Node2D

@onready var kamera: Camera2D = $KameraUtama
@onready var pemain: Node2D = $Pemain
@onready var arena_pemilahan: CanvasLayer = $ArenaPemilahan

const NORMAL_ZOOM: Vector2 = Vector2(0.85, 0.85)
const OVERVIEW_ZOOM: Vector2 = Vector2(0.38, 0.38)
var is_overview_mode: bool = false

func _ready() -> void:
	# Set limit kamera sesuai bentang kota baru yang luas (2784x1450 px)
	if kamera:
		kamera.limit_left = 0
		kamera.limit_top = 0
		kamera.limit_right = 2784
		kamera.limit_bottom = 1450
		kamera.zoom = NORMAL_ZOOM

func _unhandled_input(event: InputEvent) -> void:
	# Tombol M untuk toggle kamera skala penuh (Overview Map Mode)
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		toggle_map_overview()

func toggle_map_overview() -> void:
	is_overview_mode = not is_overview_mode
	if kamera:
		var tween = create_tween().set_parallel(true)
		if is_overview_mode:
			tween.tween_property(kamera, "zoom", OVERVIEW_ZOOM, 0.35)
			tween.tween_property(kamera, "global_position", Vector2(1392, 725), 0.35)
		else:
			tween.tween_property(kamera, "zoom", NORMAL_ZOOM, 0.35)
			if pemain and is_instance_valid(pemain):
				tween.tween_property(kamera, "global_position", pemain.global_position, 0.35)

func _process(_delta: float) -> void:
	if is_overview_mode:
		return
		
	if pemain and is_instance_valid(pemain) and kamera:
		# Kamera mengikuti posisi pemain secara halus
		kamera.global_position = pemain.global_position
