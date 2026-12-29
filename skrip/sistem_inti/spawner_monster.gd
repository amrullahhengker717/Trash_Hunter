extends Node2D

class_name SpawnerMonster

# Sistem Respawn Monster Terkontrol untuk Open-World Superhero Game
# Mengatur populasi monster di kota, mencegah penumpukan, dan memastikan
# monster muncul pada koordinat jalan yang aman dengan jeda waktu terkontrol.

@export var max_active_monsters: int = 4
@export var min_respawn_time: float = 12.0
@export var max_respawn_time: float = 20.0
@export var min_distance_from_player: float = 300.0

const MONSTER_SCENE = preload("res://adegan/kota/monster_sampah.tscn")

const TEX_PLASTIK = preload("res://aset/gambar/monster/monster_plastik.svg")
const TEX_KARDUS = preload("res://aset/gambar/monster/monster_kardus.svg")
const TEX_KALENG = preload("res://aset/gambar/monster/monster_kaleng.svg")

# Titik spawn koordinat terverifikasi (jalan & plaza aman)
var spawn_points: Array[Vector2] = [
	Vector2(1200, 395),  # Jalan Utama Utara (Barat)
	Vector2(1950, 395),  # Jalan Utama Utara (Timur)
	Vector2(1200, 815),  # Simpang Tengah Koridor Pertokoan
	Vector2(1950, 1145), # Area Selatan Dekat Bank Sampah
	Vector2(650, 395),   # Koridor Taman Sakura Barat
	Vector2(650, 1150)   # Kawasan Permukiman Barat Daya
]

# Variasi jenis monster dengan atribut & drop sampah masing-masing
var archetypes: Array[Dictionary] = [
	{
		"name": "Monster Botol",
		"max_hp": MonsterSampah.HP_MONSTER_DASAR,
		"speed": 90.0,
		"attack_damage": 12,
		"texture": TEX_PLASTIK,
		"drop_name": "Botol Plastik Bekas",
		"drop_cat": "anorganik",
		"drop_tex": "res://aset/gambar/sampah/sampah_botol.svg"
	},
	{
		"name": "Monster Kardus",
		"max_hp": 130,
		"speed": 80.0,
		"attack_damage": 10,
		"texture": TEX_KARDUS,
		"drop_name": "Kardus Bersih",
		"drop_cat": "anorganik",
		"drop_tex": "res://aset/gambar/sampah/sampah_kardus.svg"
	},
	{
		"name": "Monster Kaleng",
		"max_hp": 150,
		"speed": 85.0,
		"attack_damage": 15,
		"texture": TEX_KALENG,
		"drop_name": "Kaleng Bersih",
		"drop_cat": "anorganik",
		"drop_tex": "res://aset/gambar/sampah/sampah_kaleng.svg"
	},
	{
		"name":"Monster Apel", "max_hp":95, "speed":108.0, "attack_damage":9,
		"texture":TEX_PLASTIK, "drop_name":"Sisa Apel", "drop_cat":"organik",
		"drop_tex":"res://aset/gambar/sampah/sampah_apel.svg"
	}
]

var active_monsters: Array[Node2D] = []
var respawn_queue: Array[float] = []
var archetype_index: int = 0
var player_ref: CharacterBody2D = null

func _ready() -> void:
	add_to_group("spawner_monster")
	
	# Daftarkan monster awal yang sudah ada di scene saat start
	call_deferred("_register_existing_monsters")

func _register_existing_monsters() -> void:
	var existing = get_tree().get_nodes_in_group("monster")
	for m in existing:
		if m is Node2D and not active_monsters.has(m):
			active_monsters.append(m)
			m.tree_exited.connect(_on_monster_exited.bind(m))
			
	print("🛡️ [SpawnerMonster] Terdaftar %d monster awal di kota." % active_monsters.size())

func _on_monster_exited(monster: Node2D) -> void:
	if active_monsters.has(monster):
		active_monsters.erase(monster)
		
	# Jadwalkan timer respawn terkontrol
	var delay = randf_range(min_respawn_time, max_respawn_time)
	respawn_queue.append(delay)
	print("⏱️ [SpawnerMonster] Monster kalah. Menjadwalkan respawn dalam %.1f detik..." % delay)

func _process(delta: float) -> void:
	# Bersihkan referensi tidak valid
	for i in range(active_monsters.size() - 1, -1, -1):
		if not is_instance_valid(active_monsters[i]):
			active_monsters.remove_at(i)
			
	# Update antrian timer respawn
	for i in range(respawn_queue.size() - 1, -1, -1):
		respawn_queue[i] -= delta
		if respawn_queue[i] <= 0.0:
			respawn_queue.remove_at(i)
			if active_monsters.size() < max_active_monsters:
				spawn_monster()

func get_active_count() -> int:
	var count = 0
	for m in active_monsters:
		if is_instance_valid(m) and not m.get("is_dead"):
			count += 1
	return count

func spawn_monster() -> Node2D:
	if not player_ref or not is_instance_valid(player_ref):
		player_ref = get_tree().get_first_node_in_group("pemain") as CharacterBody2D
		
	var target_pos = select_best_spawn_point()
	if target_pos == Vector2.ZERO:
		# Tidak ada posisi aman sekarang, coba lagi nanti
		respawn_queue.append(5.0)
		return null
		
	var arch = archetypes[archetype_index % archetypes.size()]
	archetype_index += 1
	
	var monster = MONSTER_SCENE.instantiate() as CharacterBody2D
	monster.monster_name = arch["name"]
	monster.max_hp = arch["max_hp"]
	monster.hp = arch["max_hp"]
	monster.speed = arch["speed"]
	monster.attack_damage = arch["attack_damage"]
	monster.custom_texture = arch["texture"]
	monster.drop_item_name = arch["drop_name"]
	monster.drop_item_category = arch["drop_cat"]
	monster.drop_item_texture = arch["drop_tex"]
	monster.global_position = target_pos
	
	var parent_node = get_parent()
	if not parent_node:
		parent_node = self
	parent_node.add_child(monster)
	
	active_monsters.append(monster)
	monster.tree_exited.connect(_on_monster_exited.bind(monster))
	
	print("👾 [SpawnerMonster] Respawn: %s di posisi %s (Aktif: %d/%d)" % [
		arch["name"],
		target_pos,
		active_monsters.size(),
		max_active_monsters
	])
	
	return monster

func select_best_spawn_point() -> Vector2:
	var player_pos = player_ref.global_position if (player_ref and is_instance_valid(player_ref)) else Vector2(1200, 800)
	
	var candidates: Array[Vector2] = []
	for pt in spawn_points:
		# Pastikan tidak ada monster lain yang sedang berdiri di dekat titik ini
		var point_occupied = false
		for m in active_monsters:
			if is_instance_valid(m) and m.global_position.distance_to(pt) < 180.0:
				point_occupied = true
				break
		if point_occupied:
			continue
			
		# Pastikan tidak spawn tepat di depan mata pemain
		if pt.distance_to(player_pos) >= min_distance_from_player:
			candidates.append(pt)
			
	if not candidates.is_empty():
		return candidates[randi() % candidates.size()]
		
	# Fallback: pilih titik terjauh dari pemain
	var best_pt = Vector2.ZERO
	var max_dist = -1.0
	for pt in spawn_points:
		var d = pt.distance_to(player_pos)
		if d > max_dist:
			max_dist = d
			best_pt = pt
	return best_pt
