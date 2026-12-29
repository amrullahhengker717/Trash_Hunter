extends Node

# Achievement & Lifetime Superhero Statistics Manager
# Memantau progres pemain dan memberikan pencapaian serta bonus poin

signal achievement_unlocked(id: String, title: String, desc: String, bonus: int)

var unlocked_achievements: Dictionary = {}

const ACHIEVEMENTS: Dictionary = {
	"bank": {"title":"Nasabah Hijau", "desc":"Setor 3 sampah terpilah di bank.", "bonus":150},
	"level": {"title":"Bintang Distrik", "desc":"Capai level 3 dengan bertarung dan memilah.", "bonus":200},
	"first_ko": {
		"title": "Pukulan Pertama Superhero",
		"desc": "Kalahkan monster sampah pertamamu di kota!",
		"bonus": 100
	},
	"first_sort": {
		"title": "Pemilah Bijak",
		"desc": "Pilah sampah pertamamu ke kategori yang benar!",
		"bonus": 100
	},
	"gym_member": {
		"title": "Murid Dojo Superhero",
		"desc": "Lakukan upgrade kemampuan tinju pertamamu di Gym!",
		"bonus": 150
	},
	"stamina_boost": {
		"title": "Fisik Tangguh",
		"desc": "Tingkatkan Stamina sehingga Max HP mencapai 165!",
		"bonus": 150
	},
	"veteran_patrol": {
		"title": "Penjaga Kota Setia",
		"desc": "Kalahkan 3 monster sampah dalam patroli kota!",
		"bonus": 250
	},
	"eco_champion": {
		"title": "Pahlawan Lingkungan",
		"desc": "Pilah 5 sampah dengan tepat tanpa kesalahan!",
		"bonus": 300
	}
}

func _ready() -> void:
	if GameManager:
		unlocked_achievements = GameManager.prestasi
		GameManager.stats_updated.connect(periksa_pencapaian)
		GameManager.trash_sorted.connect(_on_trash_sorted)

func _on_trash_sorted(success: bool, _msg: String, _score_delta: int) -> void:
	if success:
		periksa_pencapaian()

func periksa_pencapaian() -> void:
	if not GameManager:
		return
		
	unlocked_achievements = GameManager.prestasi
	# 1. Pukulan pertama
	if GameManager.total_lifetime_monsters >= 1:
		buka_pencapaian("first_ko")
		
	# 2. Pilah sampah pertama
	if GameManager.total_lifetime_perfect_sorts >= 1:
		buka_pencapaian("first_sort")
		
	# 3. Upgrade gym
	var total_upgrades = (GameManager.jab_level - 1) + (GameManager.hook_level - 1) + (GameManager.uppercut_level - 1) + (GameManager.stamina_level - 1)
	if total_upgrades >= 1:
		buka_pencapaian("gym_member")
		
	# 4. Stamina boost
	if GameManager.max_hp >= 165:
		buka_pencapaian("stamina_boost")
		
	# 5. Veteran patrol
	if GameManager.total_lifetime_monsters >= 3:
		buka_pencapaian("veteran_patrol")
		
	# 6. Eco champion
	if GameManager.rekor >= 5:
		buka_pencapaian("eco_champion")

	if GameManager.setoran >= 3:
		buka_pencapaian("bank")
	if GameManager.level() >= 3:
		buka_pencapaian("level")

func buka_pencapaian(id: String) -> void:
	if unlocked_achievements.has(id):
		return
		
	if not ACHIEVEMENTS.has(id):
		return
		
	unlocked_achievements[id] = true
	var ach = ACHIEVEMENTS[id]
	var title = ach["title"]
	var desc = ach["desc"]
	var bonus = ach["bonus"]
	
	GameManager.add_score(bonus)
	achievement_unlocked.emit(id, title, desc, bonus)
	print("🏆 [ACHIEVEMENT UNLOCKED] %s: %s (+%d Poin)" % [title, desc, bonus])
