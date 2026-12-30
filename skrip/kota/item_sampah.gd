extends Area2D

class_name ItemSampah

@export var item_name: String = "Botol Plastik Bekas"
@export var item_category: String = "anorganik" # organik, anorganik, residu
@export var item_texture_path: String = "res://aset/gambar/sampah/sampah_botol.svg"

@onready var sprite: Sprite2D = $Visual
@onready var info_label: Label = $InfoLabel

var is_collected: bool = false
var start_y: float = 0.0

func _ready() -> void:
	add_to_group("item_sampah")
	start_y = position.y
	if ResourceLoader.exists(item_texture_path):
		sprite.texture = load(item_texture_path)
	if info_label:
		info_label.text = item_name if KendaliSentuh.aktif() else "[E] " + item_name
	
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if is_collected:
		return
	# Animasi melayang santai
	sprite.position.y = sin(Time.get_ticks_msec() * 0.005) * 5.0

func _on_body_entered(body: Node2D) -> void:
	if is_collected:
		return
	if body.is_in_group("pemain"):
		pickup()

func _unhandled_input(event: InputEvent) -> void:
	if is_collected:
		return
	# Jika pemain dekat dan tekan E atau Enter
	if event is InputEventKey and event.pressed and (event.keycode == KEY_E or event.keycode == KEY_ENTER):
		for body in get_overlapping_bodies():
			if body.is_in_group("pemain"):
				pickup()
				break

func pickup() -> void:
	if is_collected:
		return
	is_collected = true
	
	GameManager.collect_trash({
		"name": item_name,
		"kategori": item_category,
		"texture": item_texture_path
	})
	
	# Animasi ambil item (naik dan membesar lalu hilang)
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 40.0, 0.25)
	tween.tween_property(self, "scale", Vector2(1.4, 1.4), 0.25)
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	await tween.finished
	queue_free()
