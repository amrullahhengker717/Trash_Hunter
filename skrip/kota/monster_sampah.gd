extends CharacterBody2D

class_name MonsterSampah

@export var monster_name: String = "Monster Plastik"
@export var max_hp: int = HP_MONSTER_DASAR
@export var speed: float = 90.0
@export var attack_damage: int = 12
@export var custom_texture: Texture2D = null
@export var drop_item_name: String = "Botol Plastik Bekas"
@export var drop_item_category: String = "anorganik" # organik, anorganik, residu
@export var drop_item_texture: String = "res://aset/gambar/sampah/sampah_botol.svg"

@onready var visual_sprite: Sprite2D = $Visual
@onready var animasi_botol: AnimatedSprite2D = $AnimasiBotol
@onready var hp_bar: ProgressBar = $UI/HpBar
@onready var nama_label: Label = $UI/NamaLabel
@onready var prompt_tantang: Label = $UI.get_node_or_null("PromptTantangLabel")

var hp: int = HP_MONSTER_DASAR
var target_player: CharacterBody2D = null
var patrol_dir: float = 1.0
var patrol_timer: float = 2.0
var is_dead: bool = false
var is_in_combat: bool = false
var is_player_in_challenge_range: bool = false

# Ubah ke false untuk menampilkan setiap jenis monster sesuai aset aslinya.
const SEMUA_MONSTER_BOTOL = false
var rig_kota
var jenis := "plastik"
const NAMA_MONSTER_BOTOL = "Monster Botol"

const TEKSTUR_PLASTIK = preload("res://aset/gambar/monster/monster_plastik.svg")
const HP_MONSTER_DASAR: int = 110
const CHALLENGE_RANGE: float = 110.0

# Preload item sampah scene
const ITEM_SAMPAH_SCENE = preload("res://adegan/kota/item_sampah.tscn")

func _ready() -> void:
	add_to_group("monster")
	hp = max_hp
	if "Apel" in monster_name:
		jenis = "apel"
	elif "Kaleng" in monster_name:
		jenis = "kaleng"
	elif "Kardus" in monster_name:
		jenis = "kardus"
	else:
		monster_name = NAMA_MONSTER_BOTOL
	visual_sprite.hide()
	animasi_botol.visible = jenis == "plastik"
	if animasi_botol.visible:
		var langkah := preload("res://skrip/karakter/langkah.gd").new()
		add_child(langkah)
		langkah.pasang(animasi_botol,true)
	else:
		rig_kota = preload("res://adegan/monster/monster_artikulat_rig.tscn").instantiate()
		add_child(rig_kota)
		rig_kota.set_monster_type(jenis)
		rig_kota.scale = Vector2(0.54,0.54)
		rig_kota.siapkan_jalan()
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = hp
	if nama_label:
		nama_label.text = monster_name
	if prompt_tantang:
		prompt_tantang.visible = false
		prompt_tantang.text = "[E] Tantang %s" % monster_name

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not GameManager.is_game_active or is_in_combat:
		animasi_botol.play(&"diam")
		return

	var arena_tinju = get_tree().get_first_node_in_group("arena_tinju")
	if arena_tinju and (arena_tinju.get("is_active") or arena_tinju.get("is_in_combat") or arena_tinju.visible):
		animasi_botol.play(&"diam")
		return

	var arena_pemilahan = get_tree().get_first_node_in_group("arena_pemilahan")
	if arena_pemilahan and arena_pemilahan.visible:
		animasi_botol.play(&"diam")
		return

	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("is_dialog_open") and hud.is_dialog_open():
		animasi_botol.play(&"diam")
		return

	# Monster patroli tenang di area teritorial jalannya (tidak agresif menyerang otomatis)
	handle_patrol(delta)
	move_and_slide()
	if is_on_wall() or global_position.x < 70 or global_position.x > 2330:
		patrol_dir = 1 if global_position.x < 70 else (-1 if global_position.x > 2330 else -patrol_dir)
	global_position.y = clamp(global_position.y, 230.0, 1380.0)

	# Deteksi jarak ke pemain untuk prompt interaksi tantangan
	if not target_player or not is_instance_valid(target_player):
		target_player = get_tree().get_first_node_in_group("pemain") as CharacterBody2D

	if target_player and is_instance_valid(target_player):
		var dist = global_position.distance_to(target_player.global_position)
		var is_near = (dist <= CHALLENGE_RANGE)
		if is_near != is_player_in_challenge_range:
			is_player_in_challenge_range = is_near
			perbarui_status_prompt(is_near)

func handle_patrol(delta: float) -> void:
	patrol_timer -= delta
	if patrol_timer <= 0.0:
		patrol_dir *= -1.0
		patrol_timer = randf_range(2.0, 4.0)

	velocity = Vector2(patrol_dir * (speed * 0.45), 0.0)
	if jenis == "plastik":
		animasi_botol.play(&"jalan_kiri" if patrol_dir < 0.0 else &"jalan_kanan")
	else:
		rig_kota.scale.x = patrol_dir * 0.54
		rig_kota.langkah(get_position_delta().length())

func perbarui_status_prompt(active: bool) -> void:
	if is_dead or is_in_combat:
		if prompt_tantang:
			prompt_tantang.visible = false
		return
		
	if prompt_tantang:
		prompt_tantang.visible = active
		if active:
			prompt_tantang.text = "[E] Tantang %s" % monster_name
			
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("set_interact_target"):
		hud.set_interact_target(self if active else null)

func _unhandled_input(event: InputEvent) -> void:
	if is_dead or is_in_combat or not is_player_in_challenge_range:
		return
		
	var arena_tinju = get_tree().get_first_node_in_group("arena_tinju")
	if arena_tinju and (arena_tinju.get("is_active") or arena_tinju.get("is_in_combat") or arena_tinju.visible):
		return

	var arena_pemilahan = get_tree().get_first_node_in_group("arena_pemilahan")
	if arena_pemilahan and arena_pemilahan.visible:
		return
		
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("is_dialog_open") and hud.is_dialog_open():
		return

	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_E or event.keycode == KEY_ENTER):
		buka_dialog_konfirmasi()

func buka_dialog_konfirmasi() -> void:
	if is_dead or is_in_combat:
		return
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("buka_konfirmasi_tantangan"):
		hud.buka_konfirmasi_tantangan(self)

func konfirmasi_tantangan_diterima() -> void:
	buka_arena_tinju()

func konfirmasi_tantangan_dibatalkan() -> void:
	# Pemain memilih batal, eksplorasi dilanjutkan
	pass

func perform_attack() -> void:
	# Di luar arena tinju, monster tidak menyerang otomatis (Requirement B item 3)
	pass

func take_damage(_amount: int) -> void:
	# Serangan di map overworld diabaikan untuk pemicuan combat (Requirement B item 4)
	pass

func buka_arena_tinju() -> void:
	if is_dead or is_in_combat:
		return

	var arena = get_tree().get_first_node_in_group("arena_tinju")
	if arena and not arena.get("is_in_combat") and not arena.get("is_active"):
		is_in_combat = true
		if prompt_tantang:
			prompt_tantang.visible = false

		if not arena.pertarungan_selesai.is_connected(_on_duel_selesai):
			arena.pertarungan_selesai.connect(_on_duel_selesai, CONNECT_ONE_SHOT)

		var m_tex = custom_texture.resource_path if custom_texture else TEKSTUR_PLASTIK.resource_path

		arena.mulai_pertarungan({
			"name": monster_name,
			"max_hp": max_hp,
			"attack_damage": attack_damage,
			"texture": m_tex,
			"monster_ref": self
		})

func _on_duel_selesai(menang: bool, data: Dictionary) -> void:
	var target_ref = data.get("monster_ref", null)
	if target_ref != null and target_ref != self:
		return

	is_in_combat = false
	if menang:
		die()
	else:
		if is_player_in_challenge_range:
			perbarui_status_prompt(true)

func die() -> void:
	is_dead = true
	is_in_combat = false
	is_player_in_challenge_range = false
	if prompt_tantang:
		prompt_tantang.visible = false

	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("set_interact_target"):
		hud.set_interact_target(null)

	set_physics_process(false)

	# Munculkan jatuhan item sampah
	call_deferred("spawn_trash_drop")

	GameManager.on_monster_defeated()

	# Animasi hancur / lenyap
	var tween = create_tween()
	tween.set_parallel(true)
	var visual: Node2D = animasi_botol if jenis == "plastik" else rig_kota
	tween.tween_property(visual, "scale", Vector2.ZERO, 0.35)
	tween.tween_property(visual, "rotation", 1.5, 0.35)
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	await tween.finished
	queue_free()

func spawn_trash_drop() -> void:
	var item = ITEM_SAMPAH_SCENE.instantiate()
	item.item_name = drop_item_name
	item.item_category = drop_item_category
	item.item_texture_path = drop_item_texture
	var p = get_parent()
	if p:
		p.add_child(item)
		item.global_position = global_position
	else:
		item.global_position = global_position
		add_sibling(item)
