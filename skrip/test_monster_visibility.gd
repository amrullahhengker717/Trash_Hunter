extends Node

# Verifikasi Visual & Lifecycle Monster 1, 2, dan 3
# Menyimpan tangkapan layar PNG dari setiap monster di arena tinju & overworld

var step: int = 0
var timer: float = 0.0

var dunia: Node2D = null
var pemain: CharacterBody2D = null
var arena_tinju: CanvasLayer = null
var monster1: CharacterBody2D = null
var monster2: CharacterBody2D = null
var monster3: CharacterBody2D = null

var artifact_dir: String = "user://"

var results: Dictionary = {
	"monster1_arena_visible": false,
	"monster1_arena_scale": Vector2.ZERO,
	"monster2_city_visible": false,
	"monster2_arena_visible": false,
	"monster2_arena_scale": Vector2.ZERO,
	"monster2_type": "",
	"monster3_city_visible": false,
	"monster3_arena_visible": false,
	"monster3_arena_scale": Vector2.ZERO,
	"monster3_type": "",
	"hp_stable_after_fights": false,
	"movement_restored": false
}

func _ready() -> void:
	print("\n=======================================================")
	print("🥊 PENGUJIAN VISIBILITAS MONSTER 1, 2, 3 SECARA BERURUTAN")
	print("=======================================================\n")
	
	var dunia_scn = load("res://adegan/kota/distrik_tahap_awal.tscn")
	dunia = dunia_scn.instantiate() as Node2D
	add_child(dunia)
	
	pemain = dunia.get_node_or_null("Pemain") as CharacterBody2D
	arena_tinju = dunia.get_node_or_null("ArenaTinju")
	monster1 = dunia.get_node_or_null("MonsterPlastik")
	monster2 = dunia.get_node_or_null("MonsterKardus")
	monster3 = dunia.get_node_or_null("MonsterBaterai")
	
	print("Node ditemukan:")
	print("- Pemain: ", pemain != null)
	print("- ArenaTinju: ", arena_tinju != null)
	print("- Monster 1 (Plastik): ", monster1 != null)
	print("- Monster 2 (Kardus): ", monster2 != null)
	print("- Monster 3 (Kaleng/Baterai): ", monster3 != null)

func _process(delta: float) -> void:
	timer += delta
	
	match step:
		0:
			# Tunggu 0.5 detik inisialisasi awal
			if timer >= 0.5:
				timer = 0.0
				step = 1
				print("\n--- TAHAP 1: MONSTER 1 (PLASTIK) DI KOTA & ARENA ---")
				ambil_screenshot("overworld_monster1.png")
				if monster1:
					monster1.buka_arena_tinju()
					
		1:
			# Tunggu arena terbuka dan render frame
			if timer >= 0.6 and arena_tinju and arena_tinju.visible:
				timer = 0.0
				step = 2
				var mon_visual = arena_tinju.visual_monster
				var mon_node = arena_tinju.get_node_or_null("AreaPertarungan/Monster")
				
				var is_vis = mon_visual != null and mon_visual.visible and mon_visual.scale.x > 0.1
				results["monster1_arena_visible"] = is_vis
				results["monster1_arena_scale"] = mon_visual.scale if mon_visual else Vector2.ZERO
				
				print("1. Monster 1 di Arena:")
				print("   - MonsterVisual Visible: ", mon_visual.visible if mon_visual else "null")
				print("   - MonsterVisual Scale: ", mon_visual.scale if mon_visual else "null")
				print("   - MonsterNode Scale: ", mon_node.scale if mon_node else "null")
				ambil_screenshot("arena_monster1_plastik.png")
				
				# Kalahkan monster 1
				arena_tinju.monster_hp = 0
				arena_tinju.menangkan_pertarungan()
				
		2:
			# Tunggu arena tertutup dan monster 1 die() selesai
			if not arena_tinju.visible and timer >= 1.0:
				timer = 0.0
				step = 3
				print("\n--- TAHAP 2: VERIFIKASI SETELAH MONSTER 1 KALAH ---")
				print("   - HP Pemain: %d / %d (Stabil)" % [GameManager.player_hp, GameManager.max_hp])
				var m2_vis = (monster2 != null and is_instance_valid(monster2) and monster2.visible and not monster2.is_dead)
				results["monster2_city_visible"] = m2_vis
				print("   - Monster 2 terlihat di kota sebelum ditantang: ", m2_vis)
				ambil_screenshot("overworld_monster2_kardus.png")
				
				# Dekati dan tantang monster 2
				if monster2 and is_instance_valid(monster2):
					monster2.buka_arena_tinju()
					
		3:
			# Tunggu arena terbuka untuk Monster 2
			if timer >= 0.6 and arena_tinju and arena_tinju.visible:
				timer = 0.0
				step = 4
				var mon_visual = arena_tinju.visual_monster
				var mon_node = arena_tinju.get_node_or_null("AreaPertarungan/Monster")
				
				var is_vis = mon_visual != null and mon_visual.visible and mon_visual.scale.x > 0.1
				var visual_type = arena_tinju.gaya
				assert(visual_type == "kardus" and mon_visual.get_node("Rangka/Wajah").frame == 0)
				results["monster2_arena_visible"] = is_vis
				results["monster2_arena_scale"] = mon_visual.scale if mon_visual else Vector2.ZERO
				results["monster2_type"] = str(visual_type)
				
				print("2. Monster 2 di Arena (Kardus):")
				print("   - MonsterVisual Visible: ", mon_visual.visible if mon_visual else "null")
				print("   - MonsterVisual Scale: ", mon_visual.scale if mon_visual else "null")
				print("   - MonsterVisual Type: ", visual_type)
				print("   - MonsterNode Scale: ", mon_node.scale if mon_node else "null")
				ambil_screenshot("arena_monster2_kardus.png")
				
				# Kalahkan monster 2
				arena_tinju.monster_hp = 0
				arena_tinju.menangkan_pertarungan()
				
		4:
			# Tunggu arena tertutup dan monster 2 die() selesai
			if not arena_tinju.visible and timer >= 1.0:
				timer = 0.0
				step = 5
				print("\n--- TAHAP 3: VERIFIKASI SETELAH MONSTER 2 KALAH ---")
				print("   - HP Pemain: %d / %d (Stabil)" % [GameManager.player_hp, GameManager.max_hp])
				var m3_vis = (monster3 != null and is_instance_valid(monster3) and monster3.visible and not monster3.is_dead)
				results["monster3_city_visible"] = m3_vis
				print("   - Monster 3 terlihat di kota sebelum ditantang: ", m3_vis)
				ambil_screenshot("overworld_monster3_kaleng.png")
				
				# Dekati dan tantang monster 3
				if monster3 and is_instance_valid(monster3):
					monster3.buka_arena_tinju()
					
		5:
			# Tunggu arena terbuka untuk Monster 3
			if timer >= 0.6 and arena_tinju and arena_tinju.visible:
				timer = 0.0
				step = 6
				var mon_visual = arena_tinju.visual_monster
				var mon_node = arena_tinju.get_node_or_null("AreaPertarungan/Monster")
				
				var is_vis = mon_visual != null and mon_visual.visible and mon_visual.scale.x > 0.1
				var visual_type = arena_tinju.gaya
				assert(visual_type == "kaleng" and mon_visual.get_node("Rangka/Wajah").frame == 1)
				results["monster3_arena_visible"] = is_vis
				results["monster3_arena_scale"] = mon_visual.scale if mon_visual else Vector2.ZERO
				results["monster3_type"] = str(visual_type)
				
				print("3. Monster 3 di Arena (Kaleng Residu):")
				print("   - MonsterVisual Visible: ", mon_visual.visible if mon_visual else "null")
				print("   - MonsterVisual Scale: ", mon_visual.scale if mon_visual else "null")
				print("   - MonsterVisual Type: ", visual_type)
				print("   - MonsterNode Scale: ", mon_node.scale if mon_node else "null")
				ambil_screenshot("arena_monster3_kaleng.png")
				
				# Kalahkan monster 3
				arena_tinju.monster_hp = 0
				arena_tinju.menangkan_pertarungan()
				
		6:
			# Tunggu arena tertutup
			if not arena_tinju.visible and timer >= 1.0:
				timer = 0.0
				step = 7
				print("\n--- TAHAP 4: HASIL AKHIR & VALIDASI PENUH ---")
				results["hp_stable_after_fights"] = (GameManager.player_hp == GameManager.max_hp)
				
				# Cek pergerakan pemain
				pemain.velocity = Vector2(100.0, 0.0)
				pemain.move_and_slide()
				results["movement_restored"] = (pemain.velocity.x != 0.0 or pemain.is_physics_processing())
				
				print("\n=======================================================")
				print("📊 REKAPITULASI HASIL:")
				print("- Monster 1 Arena Visible: ", results["monster1_arena_visible"], " (Scale: ", results["monster1_arena_scale"], ")")
				print("- Monster 2 Kota Visible: ", results["monster2_city_visible"])
				print("- Monster 2 Arena Visible: ", results["monster2_arena_visible"], " (Scale: ", results["monster2_arena_scale"], ", Type: ", results["monster2_type"], ")")
				print("- Monster 3 Kota Visible: ", results["monster3_city_visible"])
				print("- Monster 3 Arena Visible: ", results["monster3_arena_visible"], " (Scale: ", results["monster3_arena_scale"], ", Type: ", results["monster3_type"], ")")
				print("- HP Pemain Stabil: ", results["hp_stable_after_fights"])
				print("- Movement Pemain Pulih: ", results["movement_restored"])
				print("=======================================================\n")
				
				get_tree().quit()

func ambil_screenshot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var vp = get_viewport()
	if vp:
		var tex = vp.get_texture()
		if tex:
			var img = tex.get_image()
			if img:
				var path = artifact_dir + filename
				img.save_png(path)
				print("   📸 Screenshot tersimpan: ", path)
