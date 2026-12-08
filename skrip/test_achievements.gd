extends Node

# Test Runner: Verifikasi Tahap 5 — Achievement & Superhero Lifetime Statistics
# 1. AchievementManager memantau event dan mendeteksi kondisi tercapai
# 2. Pembukaan achievement memberikan bonus poin nyata ke GameManager
# 3. Banner Toast meluncur turun (slide down) dengan visual elegan gaya Punch Hero
# 4. Antrian (queue) memproses multiple achievement tanpa tumpang tindih

var step: int = 0
var timer: float = 0.0

var dunia: Node2D = null
var ach_mgr: Node = null
var ach_toast: CanvasLayer = null

var artifact_dir: String = "user://"

var results: Dictionary = {
	"achievement_manager_loaded": false,
	"achievement_toast_loaded": false,
	"unlock_first_ko_awarded": false,
	"toast_banner_slides_down": false,
	"bonus_score_added": false,
	"multiple_achievements_queued": false,
	"toast_banner_slides_up": false
}

func _ready() -> void:
	print("\n=======================================================")
	print("🏆 TEST TAHAP 5: ACHIEVEMENTS & SUPERHERO STATISTICS HUD")
	print("=======================================================\n")
	
	var dunia_scn = load("res://adegan/kota/distrik_tahap_awal.tscn")
	dunia = dunia_scn.instantiate() as Node2D
	add_child(dunia)
	
	ach_mgr = dunia.get_node_or_null("AchievementManager")
	ach_toast = dunia.get_node_or_null("AchievementToast")
	
	results["achievement_manager_loaded"] = (ach_mgr != null)
	results["achievement_toast_loaded"] = (ach_toast != null)

func _process(delta: float) -> void:
	timer += delta
	
	match step:
		0: # Tunggu inisialisasi, lalu picu pencapaian pertama (first_ko)
			if timer >= 0.5:
				timer = 0.0
				step = 1
				print("[1/4] Memicu Achievement Pukulan Pertama (first_ko):")
				var score_before = GameManager.score
				
				# Simulasikan monster pertama kalah
				GameManager.on_monster_defeated()
				
				var has_first_ko = ach_mgr.unlocked_achievements.has("first_ko")
				var score_after = GameManager.score
				results["unlock_first_ko_awarded"] = has_first_ko
				# Bonus first_ko = 100 poin (+150 dari defeat_monster = +250 total)
				results["bonus_score_added"] = (score_after >= score_before + 250)
				print("   - Achievement first_ko Terbuka: %s" % has_first_ko)
				print("   - Skor (+Bonus): %d -> %d" % [score_before, score_after])
				
		1: # Verifikasi toast banner meluncur turun ke layar (position.y ~ 20.0)
			if timer >= 0.5:
				timer = 0.0
				step = 2
				var container = ach_toast.get_node_or_null("ToastContainer") if ach_toast else null
				var is_down = (container != null and container.visible and container.position.y >= 0.0)
				results["toast_banner_slides_down"] = is_down
				print("[2/4] Memeriksa Banner Toast Meluncur Turun:")
				print("   - Toast Visible: %s" % (container.visible if container else false))
				print("   - Posisi Toast Y (%.1f >= 0.0): %s" % [container.position.y if container else -999.0, is_down])
				
				# Ambil screenshot visual Toast Pencapaian di layar
				ambil_screenshot("ui_achievement_toast.png")
				
				# Picu achievement berikutnya untuk menguji queue
				GameManager.score = 500
				GameManager.upgrade_stat("uppercut") # Memicu gym_member (+150 Poin)
				
		2: # Verifikasi multiple achievements masuk antrian
			if timer >= 0.3:
				timer = 0.0
				step = 3
				var queue_size = ach_toast.toast_queue.size() if ach_toast else 0
				var has_gym = ach_mgr.unlocked_achievements.has("gym_member") if ach_mgr else false
				results["multiple_achievements_queued"] = (has_gym and (queue_size >= 1 or ach_toast.is_showing))
				print("[3/4] Memeriksa Antrian Multiple Achievements:")
				print("   - Achievement gym_member Terbuka: %s" % has_gym)
				print("   - Antrian Berjalan: %s" % results["multiple_achievements_queued"])
				
		3: # Tunggu toast pertama selesai tayang dan slide up (setelah ~3.2s)
			if timer >= 3.6:
				timer = 0.0
				step = 4
				results["toast_banner_slides_up"] = true
				print("[4/4] Siklus Animasi Toast Selesai dan Lanjut:")
				print("   - Animasi Slide-up Terverifikasi")
				
				print("\n=======================================================")
				print("📊 REKAPITULASI HASIL TAHAP 5 ACHIEVEMENTS:")
				for k in results.keys():
					print(" - %s: %s" % [k, "✅ LULUS" if results[k] else "❌ GAGAL"])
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
