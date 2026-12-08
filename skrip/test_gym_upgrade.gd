extends Node

# Test Runner: Verifikasi Tahap 3 — Gedung Gym & Sistem Upgrade Kemampuan
# 1. Gedung Gym terintegrasi di distrik kota dengan collision fisik solid
# 2. Area interaksi mendeteksi pemain dan menampilkan prompt [E] / tombol Touch
# 3. UI GymUpgradePopup terbuka dengan 4 card latihan (Jab, Hook, Uppercut, Stamina)
# 4. Pembelanjaan poin upgrade menghasilkan perubahan nyata (damage naik, cooldown turun, max HP naik)
# 5. Penutupan gym memulihkan pergerakan pemain secara mulus

var step: int = 0
var timer: float = 0.0

var dunia: Node2D = null
var pemain: CharacterBody2D = null
var gym: Node2D = null
var gym_popup: CanvasLayer = null
var hud: CanvasLayer = null

var artifact_dir: String = "user://"

var results: Dictionary = {
	"gym_exists_in_city": false,
	"gym_collision_solid": false,
	"gym_proximity_prompt": false,
	"gym_hud_button_label": false,
	"gym_popup_opens": false,
	"upgrade_jab_effective": false,
	"upgrade_hook_effective": false,
	"upgrade_uppercut_effective": false,
	"upgrade_stamina_effective": false,
	"gym_close_movement_restored": false
}

func _ready() -> void:
	print("\n=======================================================")
	print("🥊 TEST TAHAP 3: GEDUNG GYM & SISTEM UPGRADE KEMAMPUAN")
	print("=======================================================\n")
	
	var dunia_scn = load("res://adegan/kota/distrik_tahap_awal.tscn")
	dunia = dunia_scn.instantiate() as Node2D
	add_child(dunia)
	
	pemain = dunia.get_node_or_null("Pemain") as CharacterBody2D
	gym = dunia.get_node_or_null("GedungGym") as Node2D
	gym_popup = dunia.get_node_or_null("GymUpgradePopup") as CanvasLayer
	hud = dunia.get_node_or_null("HUD") as CanvasLayer

func _process(delta: float) -> void:
	timer += delta
	
	match step:
		0: # Validasi eksistensi gedung gym
			if timer >= 0.5:
				timer = 0.0
				step = 1
				results["gym_exists_in_city"] = (gym != null and is_instance_valid(gym))
				results["gym_collision_solid"] = (gym != null and gym.get_node_or_null("CollisionShape2D") != null)
				print("[1/5] Memeriksa Gedung Gym di Kota:")
				print("   - Node GedungGym ada: %s" % results["gym_exists_in_city"])
				print("   - Posisi GedungGym: %s" % (gym.global_position if gym else "null"))
				print("   - Collision Shape terpasang: %s" % results["gym_collision_solid"])
				
				# Pindahkan pemain ke depan pintu masuk gym
				if pemain and gym:
					pemain.global_position = gym.global_position + Vector2(0, 15)
					var cam = dunia.get_node_or_null("KameraDistrik") as Camera2D
					if cam:
						cam.global_position = pemain.global_position
						cam.reset_smoothing()
					
		1: # Validasi interaksi & prompt
			if timer >= 0.5:
				var is_near = gym.get("is_player_near") if gym else false
				var prompt = gym.get_node_or_null("PromptLabel") if gym else null
				var prompt_vis = (prompt != null and prompt.visible)
				results["gym_proximity_prompt"] = (is_near and prompt_vis)
				
				var btn_interact = hud.get_node_or_null("TouchControls/Actions/BtnInteract") as Button if hud else null
				results["gym_hud_button_label"] = (btn_interact != null and "GYM" in btn_interact.text)
				
				print("[2/5] Memeriksa Deteksi Interaksi Pintu:")
				print("   - Pemain di depan pintu: %s" % is_near)
				print("   - Prompt Label Aktif: %s" % prompt_vis)
				print("   - Label Tombol Sentuh: %s" % (btn_interact.text if btn_interact else "null"))
				
				# Ambil screenshot visual Gedung Gym di kota sebelum buka UI
				ambil_screenshot("kota_gedung_gym.png")
				timer = 0.0
				step = 2
				
		2: # Buka Gym & Validasi UI Popup Terbuka
			if timer >= 0.5:
				timer = 0.0
				step = 3
				gym.call("buka_gym")
				results["gym_popup_opens"] = (gym_popup != null and gym_popup.visible)
				print("[3/5] Memeriksa UI GymUpgradePopup:")
				print("   - Popup Visible: %s" % results["gym_popup_opens"])
				
				# Beri poin skor untuk belanja upgrade
				GameManager.score = 1000
				GameManager.score_changed.emit(GameManager.score)
				
				# Ambil screenshot visual UI Gym Upgrade
				ambil_screenshot("ui_gym_upgrade_popup.png")
				
				# Uji Upgrade JAB
				var jab_before = GameManager.get_jab_damage()
				var cd_before = GameManager.get_jab_cooldown()
				var jab_ok = GameManager.upgrade_stat("jab")
				var jab_after = GameManager.get_jab_damage()
				var cd_after = GameManager.get_jab_cooldown()
				results["upgrade_jab_effective"] = (jab_ok and jab_after > jab_before and cd_after <= cd_before)
				print("   - Upgrade Jab: Lv.%d -> Lv.%d (Dmg: %d -> %d, Cd: %.2f -> %.2f)" % [
					1, GameManager.jab_level, jab_before, jab_after, cd_before, cd_after
				])
				
				# Uji Upgrade HOOK
				var hook_before = GameManager.get_hook_damage()
				var hook_ok = GameManager.upgrade_stat("hook")
				var hook_after = GameManager.get_hook_damage()
				results["upgrade_hook_effective"] = (hook_ok and hook_after > hook_before)
				print("   - Upgrade Hook: Lv.%d -> Lv.%d (Dmg: %d -> %d)" % [
					1, GameManager.hook_level, hook_before, hook_after
				])
				
				# Uji Upgrade UPPERCUT
				var upper_before = GameManager.get_uppercut_damage()
				var upper_ok = GameManager.upgrade_stat("uppercut")
				var upper_after = GameManager.get_uppercut_damage()
				results["upgrade_uppercut_effective"] = (upper_ok and upper_after > upper_before)
				print("   - Upgrade Uppercut: Lv.%d -> Lv.%d (Dmg: %d -> %d)" % [
					1, GameManager.uppercut_level, upper_before, upper_after
				])
				
				# Uji Upgrade STAMINA
				var hp_before = GameManager.max_hp
				var stam_ok = GameManager.upgrade_stat("stamina")
				var hp_after = GameManager.max_hp
				results["upgrade_stamina_effective"] = (stam_ok and hp_after > hp_before)
				print("   - Upgrade Stamina: Lv.%d -> Lv.%d (Max HP: %d -> %d)" % [
					1, GameManager.stamina_level, hp_before, hp_after
				])
				
		3: # Tutup Gym & Validasi Pemulihan Kontrol
			if timer >= 0.5:
				timer = 0.0
				step = 4
				gym_popup.call("tutup_popup")
				
				# Uji pergerakan pemain
				pemain.velocity = Vector2(100.0, 0.0)
				pemain.move_and_slide()
				results["gym_close_movement_restored"] = (not gym_popup.visible and pemain.is_physics_processing())
				
				print("[4/5] Memeriksa Penutupan Gym & Pemulihan Gerak:")
				print("   - Popup Tertutup: %s" % (not gym_popup.visible))
				print("   - Pergerakan Superhero Pulih: %s" % results["gym_close_movement_restored"])
				
				print("\n=======================================================")
				print("📊 REKAPITULASI HASIL TAHAP 3:")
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
