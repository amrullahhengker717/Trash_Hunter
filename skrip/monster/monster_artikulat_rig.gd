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
	if current_type not in ["plastik", "kardus", "kaleng", "apel"]:
		current_type = "plastik"
		
	var base_path = "res://aset/gambar/monster/%s/" % ("kardus" if current_type == "apel" else current_type)
	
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

	if current_type == "apel":
		kepala_sprite.texture = preload("res://aset/gambar/monster/apel/kepala.svg")
		torso_sprite.texture = preload("res://aset/gambar/monster/apel/torso.svg")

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

var ayun: Tween

func serang(arah: String, jurus: String, waktu: float, pulih: float) -> void:
	anim.pause()
	var tangan := kepalan_kiri_sprite if arah == "kiri" else kepalan_kanan_sprite
	var sisi := 1.0 if arah == "kiri" else -1.0
	var sasaran := Vector2(32*sisi,76)
	if jurus == "hook":
		sasaran = Vector2(65*sisi,60)
	elif jurus == "uppercut":
		sasaran = Vector2(40*sisi,22)
	ayun = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	ayun.tween_property(tangan,"position",sasaran,waktu)
	ayun.parallel().tween_property(tangan,"scale",Vector2.ONE*1.9,waktu)
	ayun.set_ease(Tween.EASE_OUT)
	ayun.tween_property(tangan,"position",Vector2(0,36),pulih)
	ayun.parallel().tween_property(tangan,"scale",Vector2.ONE,pulih)

func play_action(action_name: String) -> void:
	if ayun and ayun.is_running():
		ayun.kill()
		kepalan_kiri_sprite.scale = Vector2.ONE
		kepalan_kanan_sprite.scale = Vector2.ONE
	_init_sprite_nodes()
	if not anim:
		return
	if anim.has_animation(action_name):
		if action_name == "idle":
			for tangan in [kepalan_kiri_sprite,kepalan_kanan_sprite]:
				tangan.scale = Vector2.ONE
			bahu_kiri_sprite.position = Vector2(-50,-35)
			bahu_kanan_sprite.position = Vector2(50,-35)
			modulate = Color.WHITE
			rotation = 0
		anim.play(action_name, 0.045)
	elif action_name == "idle" and anim.has_animation("idle"):
		anim.play("idle")


var sepatu: Array[Sprite2D] = []
var fase := 0.0

func siapkan_jalan() -> void:
	kaki_sprite.hide()
	for i in 2:
		var kaki := Sprite2D.new()
		kaki.texture = kaki_sprite.texture
		kaki.hframes = 2
		kaki.frame = i
		kaki.z_index = -1
		add_child(kaki)
		sepatu.append(kaki)
	langkah(0)

func langkah(jarak: float) -> void:
	fase += jarak * TAU / 48.0
	for i in 2:
		var sisi := 2*i-1
		var angkat := maxf(0.0,sin(fase)*sisi)
		sepatu[i].position = Vector2(sisi*(30+cos(fase)*17),-25-angkat*17)
		sepatu[i].rotation = -0.2*angkat
	$TorsoJoint.rotation = sin(fase)*0.08
