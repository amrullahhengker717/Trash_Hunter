extends Node2D

@onready var anim: AnimationPlayer = $Animasi
@onready var kaki_sprite: Sprite2D = $Kaki
@onready var torso_sprite: Sprite2D = $TorsoJoint/Torso
@onready var kepala_sprite: Sprite2D = $TorsoJoint/Kepala
@onready var bahu_kiri_sprite: Sprite2D = $TorsoJoint/BahuKiri
@onready var kepalan_kiri_sprite: Sprite2D = $TorsoJoint/BahuKiri/KepalanKiri
@onready var bahu_kanan_sprite: Sprite2D = $TorsoJoint/BahuKanan
@onready var kepalan_kanan_sprite: Sprite2D = $TorsoJoint/BahuKanan/KepalanKanan

var current_type: String = "plastik"

func _ready() -> void:
	play_action("idle")

func _init_sprite_nodes() -> void:
	if not kaki_sprite:
		kaki_sprite = get_node_or_null("Kaki")
	if not torso_sprite:
		torso_sprite = get_node_or_null("TorsoJoint/Torso")
	if not kepala_sprite:
		kepala_sprite = get_node_or_null("TorsoJoint/Kepala")
	if not bahu_kiri_sprite:
		bahu_kiri_sprite = get_node_or_null("TorsoJoint/BahuKiri")
	if not kepalan_kiri_sprite:
		kepalan_kiri_sprite = get_node_or_null("TorsoJoint/BahuKiri/KepalanKiri")
	if not bahu_kanan_sprite:
		bahu_kanan_sprite = get_node_or_null("TorsoJoint/BahuKanan")
	if not kepalan_kanan_sprite:
		kepalan_kanan_sprite = get_node_or_null("TorsoJoint/BahuKanan/KepalanKanan")
	if not anim:
		anim = get_node_or_null("Animasi")

func set_monster_type(tipe: String) -> void:
	_init_sprite_nodes()
	current_type = tipe.to_lower()
	if current_type not in ["plastik", "kardus", "kaleng"]:
		current_type = "plastik"
		
	var base_path = "res://aset/gambar/monster/%s/" % current_type
	
	if ResourceLoader.exists(base_path + "kaki.svg") and kaki_sprite:
		kaki_sprite.texture = load(base_path + "kaki.svg")
	if ResourceLoader.exists(base_path + "torso.svg") and torso_sprite:
		torso_sprite.texture = load(base_path + "torso.svg")
	if ResourceLoader.exists(base_path + "kepala.svg") and kepala_sprite:
		kepala_sprite.texture = load(base_path + "kepala.svg")
	if ResourceLoader.exists(base_path + "bahu_kiri.svg") and bahu_kiri_sprite:
		bahu_kiri_sprite.texture = load(base_path + "bahu_kiri.svg")
	if ResourceLoader.exists(base_path + "kepalan_kiri.svg") and kepalan_kiri_sprite:
		kepalan_kiri_sprite.texture = load(base_path + "kepalan_kiri.svg")
	if ResourceLoader.exists(base_path + "bahu_kanan.svg") and bahu_kanan_sprite:
		bahu_kanan_sprite.texture = load(base_path + "bahu_kanan.svg")
	if ResourceLoader.exists(base_path + "kepalan_kanan.svg") and kepalan_kanan_sprite:
		kepalan_kanan_sprite.texture = load(base_path + "kepalan_kanan.svg")

func reset_rig() -> void:
	_init_sprite_nodes()
	scale = Vector2(1.65, 1.65)
	rotation = 0.0
	position = Vector2.ZERO
	modulate = Color.WHITE
	visible = true
	var torso = get_node_or_null("TorsoJoint")
	if torso:
		torso.position = Vector2(0, -20)
		torso.rotation = 0.0
	play_action("idle")

func play_action(action_name: String) -> void:
	_init_sprite_nodes()
	if not anim:
		return
	if anim.has_animation(action_name):
		anim.play(action_name)
	elif action_name == "idle" and anim.has_animation("idle"):
		anim.play("idle")

