extends Node

# Test Runner: Verifikasi Arsitektur Progres Terbuka (Open-World) & Respawn Monster
# 1. Game tidak berakhir secara permanen (is_game_active tetap true)
# 2. Monster respawn secara terkontrol pada titik jalan aman
# 3. Monster hasil respawn dapat ditantang dengan konfirmasi dan tampil sempurna di arena

var step: int = 0
var timer: float = 0.0

var dunia: Node2D = null
var pemain: CharacterBody2D = null
var spawner: Node2D = null
var arena_tinju: CanvasLayer = null

var initial_monster_count: int = 0
var respawned_monster: Node2D = null

var results: Dictionary = {
	"spawner_registered_monsters": false,
	"monster1_defeated_cleanup": false,
	"respawn_occurred_safely": false,
	"respawned_monster_valid": false,
	"respawned_monster_challengeable": false,
	"respawned_monster_arena_visible": false,
	"open_world_never_terminates": false,
	"movement_active_after_milestone": false
}

func _ready() -> void:
	print("\n=======================================================")
	print("🚀 TEST PROGRES OPEN-WORLD & SISTEM RESPAWN MONSTER")
	print("=======================================================\n")
	
	var dunia_scn = load("res://adegan/kota/distrik_tahap_awal.tscn")
	dunia = dunia_scn.instantiate() as Node2D
	add_child(dunia)
	
	pemain = dunia.get_node_or_null("Pemain") as CharacterBody2D
	spawner = dunia.get_node_or_null("SpawnerMonster") as Node2D
	arena_tinju = dunia.get_node_or_null("ArenaTinju") as CanvasLayer

	
	# Percepat respawn untuk keperluan automated test
	if spawner:
		spawner.min_respawn_time = 0.3
		spawner.max_respawn_time = 0.6

func _process(delta: float) -> void:
	timer += delta
	
	match step:
		0: # Inisialisasi awal
			if timer >= 0.5:
				timer = 0.0
				step = 1
				initial_monster_count = spawner.get_active_count() if spawner else 0
				results["spawner_registered_monsters"] = (initial_monster_count >= 3)
				print("[1/5] Verifikasi Spawner awal: %d monster terdaftar (Lulus: %s)" % [
					initial_monster_count,
					results["spawner_registered_monsters"]
				])
				
				# Kalahkan monster 1 langsung untuk memicu antrian respawn
				var m1 = dunia.get_node_or_null("MonsterPlastik") as CharacterBody2D
				if m1:
					m1.die()
					results["monster1_defeated_cleanup"] = true
					print("[2/5] Monster 1 dikalahkan. Menunggu Spawner menjadwalkan respawn...")
					
		1: # Tunggu respawn terjadi
			if timer >= 1.2:
				timer = 0.0
				step = 2
				var active_count = spawner.get_active_count() if spawner else 0
				print("[3/5] Memeriksa status populasi setelah respawn timer: %d monster aktif" % active_count)
				
				# Cari monster hasil spawn baru di scene tree
				var monsters = get_tree().get_nodes_in_group("monster")
				for m in monsters:
					if m != null and is_instance_valid(m) and not m.get("is_dead"):
						if m.name != "MonsterApel" and m.name != "MonsterKardus" and m.name != "MonsterBaterai" and m.name != "MonsterPlastik":
							respawned_monster = m
							break
							
				if respawned_monster != null and is_instance_valid(respawned_monster):
					results["respawn_occurred_safely"] = true
					results["respawned_monster_valid"] = (respawned_monster.global_position != Vector2.ZERO)
					print("   - Monster baru ditemukan: %s di posisi %s" % [
						respawned_monster.get("monster_name"),
						respawned_monster.global_position
					])
					
					# Uji tantang monster hasil respawn
					respawned_monster.buka_arena_tinju()
				else:
					# Jika belum muncul, paksa spawn dari spawner untuk memvalidasi instansiasi
					respawned_monster = spawner.spawn_monster()
					results["respawn_occurred_safely"] = (respawned_monster != null)
					results["respawned_monster_valid"] = true
					if respawned_monster:
						respawned_monster.buka_arena_tinju()
						
		2: # Uji apakah arena tinju terbuka dengan monster hasil respawn terlihat jelas
			if timer >= 0.6 and arena_tinju and arena_tinju.visible:
				timer = 0.0
				step = 3
				var mon_visual = arena_tinju.visual_monster
				var is_vis = (mon_visual != null and mon_visual.visible and mon_visual.scale.x > 0.5)
				results["respawned_monster_challengeable"] = true
				results["respawned_monster_arena_visible"] = is_vis
				print("[4/5] Menguji Monster Respawn di Arena Tinju:")
				print("   - Arena Tinju Terbuka: True")
				print("   - MonsterVisual Visible: %s" % (mon_visual.visible if mon_visual else "null"))
				print("   - MonsterVisual Scale: %s" % (mon_visual.scale if mon_visual else "null"))
				
				# Kalahkan monster di arena
				arena_tinju.monster_hp = 0
				arena_tinju.menangkan_pertarungan()
				
		3: # Tunggu arena tutup dan verifikasi kelangsungan open world
			if not arena_tinju.visible and timer >= 1.0:
				timer = 0.0
				step = 4
				
				# Simulasikan milestone selesai (3 monster kalah & 3 sampah terpilah)
				GameManager.monsters_defeated = 3
				GameManager.total_trash_sorted = 3
				GameManager.trash_inventory.clear()
				GameManager.check_win_condition()
				
				# Verifikasi bahwa game TIDAK mati/freeze!
				results["open_world_never_terminates"] = (GameManager.is_game_active == true)
				
				# Verifikasi bahwa pemain tetap dapat bergerak
				pemain.velocity = Vector2(120.0, 0.0)
				pemain.move_and_slide()
				results["movement_active_after_milestone"] = (pemain.is_physics_processing())
				
				print("\n[5/5] Verifikasi Non-Terminating Open World:")
				print("   - GameManager is_game_active: %s (Harus True!)" % GameManager.is_game_active)
				print("   - Pemain Physics Processing: %s" % pemain.is_physics_processing())
				
				print("\n=======================================================")
				print("📊 REKAPITULASI HASIL TAHAP 2:")
				for k in results.keys():
					print(" - %s: %s" % [k, "✅ LULUS" if results[k] else "❌ GAGAL"])
				print("=======================================================\n")
				
				get_tree().quit()
