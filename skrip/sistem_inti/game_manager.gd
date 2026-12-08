extends Node

# Global Game Manager (Autoload) - Trash Hunter
signal score_changed(new_score: int)
signal hp_changed(current_hp: int, max_hp: int)
signal trash_collected(item_data: Dictionary)
signal trash_sorted(success: bool, message: String, score_delta: int)
signal game_won()
signal game_over()
signal stats_updated()
signal milestone_reached(title: String, description: String, bonus_score: int)

const MAX_HP_BASE: int = 140
const MAX_HP: int = MAX_HP_BASE
var max_hp: int = MAX_HP_BASE
var player_hp: int = MAX_HP_BASE
var score: int = 0
var monsters_defeated: int = 0
var total_monsters: int = 3

# Lifetime statistics for achievements & superhero progression
var total_lifetime_monsters: int = 0
var total_lifetime_trash_sorted: int = 0
var total_lifetime_perfect_sorts: int = 0

# Upgrade Stats (Jab, Hook, Uppercut, Stamina/HP)
var jab_level: int = 1
var hook_level: int = 1
var uppercut_level: int = 1
var stamina_level: int = 1

# List of collected trash waiting to be sorted
# [{ "name": "Botol Plastik", "kategori": "anorganik", "texture": "res://aset/gambar/sampah/sampah_botol.svg" }, ...]
var trash_inventory: Array[Dictionary] = []
var total_trash_dropped: int = 0
var total_trash_sorted: int = 0

var is_game_active: bool = true
var victory_milestone_awarded: bool = false

func _ready() -> void:
	reset_game()

func reset_game() -> void:
	max_hp = get_max_hp()
	player_hp = max_hp
	score = 0
	monsters_defeated = 0
	total_monsters = 3
	trash_inventory.clear()
	total_trash_dropped = 0
	total_trash_sorted = 0
	is_game_active = true
	victory_milestone_awarded = false
	hp_changed.emit(player_hp, max_hp)
	score_changed.emit(score)
	stats_updated.emit()

func add_score(amount: int) -> void:
	score = max(0, score + amount)
	score_changed.emit(score)

func damage_player(amount: int) -> void:
	if not is_game_active:
		return
	player_hp = max(0, player_hp - amount)
	hp_changed.emit(player_hp, max_hp)
	if player_hp <= 0:
		is_game_active = false
		game_over.emit()

func heal_player(amount: int) -> void:
	player_hp = min(max_hp, player_hp + amount)
	hp_changed.emit(player_hp, max_hp)

func revive_player() -> void:
	max_hp = get_max_hp()
	player_hp = max_hp
	is_game_active = true
	hp_changed.emit(player_hp, max_hp)

func collect_trash(item_data: Dictionary) -> void:
	trash_inventory.append(item_data)
	total_trash_dropped += 1
	add_score(25) # Bonus ambil sampah
	trash_collected.emit(item_data)

func sort_trash(item_index: int, target_category: String) -> bool:
	if item_index < 0 or item_index >= trash_inventory.size():
		return false
	
	var item = trash_inventory[item_index]
	var correct_category = item.get("kategori", "").to_lower()
	var item_name = item.get("name", "Sampah")
	
	var is_correct = (correct_category == target_category.to_lower())
	var message = ""
	var score_delta = 0
	
	if is_correct:
		score_delta = 100
		add_score(score_delta)
		total_lifetime_perfect_sorts += 1
		message = "Tepat Sekali! %s masuk tong %s (+100 Poin)" % [item_name, target_category.capitalize()]
	else:
		score_delta = -20
		add_score(score_delta)
		message = "Kurang Tepat! %s seharusnya ke tong %s (-20 Poin)" % [item_name, correct_category.capitalize()]
	
	trash_inventory.remove_at(item_index)
	total_trash_sorted += 1
	total_lifetime_trash_sorted += 1
	trash_sorted.emit(is_correct, message, score_delta)
	
	check_win_condition()
	return is_correct

func on_monster_defeated() -> void:
	monsters_defeated += 1
	total_lifetime_monsters += 1
	add_score(150) # Bonus kalahkan monster
	stats_updated.emit()
	check_win_condition()

func check_win_condition() -> void:
	# Di open-world superhero game, game TIDAK pernah dimatikan permanen!
	# Target awal 3 monster dan 3 sampah memicu pencapaian milestone.
	if not victory_milestone_awarded and monsters_defeated >= total_monsters and trash_inventory.is_empty() and total_trash_sorted >= total_monsters:
		victory_milestone_awarded = true
		add_score(500) # Bonus milestone pelindung kota
		milestone_reached.emit(
			"Pelindung Kota Pemula",
			"Target distrik awal tercapai! Kota tetap aktif dan monster terus berpatroli!",
			500
		)
		game_won.emit()

# ==================== SUPERHERO UPGRADE SYSTEM ====================
func get_jab_damage() -> int:
	return 10 + (jab_level - 1) * 3

func get_jab_cooldown() -> float:
	return max(0.12, 0.25 - (jab_level - 1) * 0.02)

func get_hook_damage() -> int:
	return 18 + (hook_level - 1) * 5

func get_uppercut_damage() -> int:
	return 27 + (uppercut_level - 1) * 7

func get_max_hp() -> int:
	return MAX_HP_BASE + (stamina_level - 1) * 25

func get_upgrade_cost(stat_name: String) -> int:
	var lvl = get_stat_level(stat_name)
	return lvl * 100

func get_stat_level(stat_name: String) -> int:
	match stat_name.to_lower():
		"jab": return jab_level
		"hook": return hook_level
		"uppercut": return uppercut_level
		"stamina": return stamina_level
		_: return 1

func upgrade_stat(stat_name: String) -> bool:
	var cost = get_upgrade_cost(stat_name)
	if score < cost:
		return false
		
	match stat_name.to_lower():
		"jab":
			jab_level += 1
		"hook":
			hook_level += 1
		"uppercut":
			uppercut_level += 1
		"stamina":
			stamina_level += 1
			max_hp = get_max_hp()
			player_hp = min(max_hp, player_hp + 25)
			hp_changed.emit(player_hp, max_hp)
		_:
			return false
			
	score -= cost
	score_changed.emit(score)
	stats_updated.emit()
	return true

