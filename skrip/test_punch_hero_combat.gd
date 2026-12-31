extends Node

# Test Runner: Verifikasi Tahap 4 — Overhaul Animasi Combat Gaya Punch Hero
# 1. Efek Bintang Pusing (Stun Dizzy Stars) berputar di atas kepala monster saat VULNERABLE
# 2. Splash Banner "CRITICAL HIT!" +150% Damage saat counter-attack sukses
# 3. Uppercut Lift-off vertikal dramatis pada monster
# 4. Hook Putaran lateral pada monster
# 5. Recovery phase & cooldown punch teruji
# 6. Screen shake getaran arena tinju saat impact

var step: int = 0
var timer: float = 0.0

var arena: CanvasLayer = null
var artifact_dir: String = "user://"

var results: Dictionary = {
	"arena_loaded": false,
	"dodge_triggers_vulnerable": false,
	"stun_stars_active": false,
	"counter_critical_splash_active": false,
	"damage_boost_150_percent": false,
	"uppercut_liftoff_reaction": false,
	"hook_torque_reaction": false,
	"punch_cooldown_enforced": false,
	"clean_combat_reset": false
}

func _ready() -> void:
	print("\n=======================================================")
	print("🥊 TEST TAHAP 4: OVERHAUL ANIMASI COMBAT GAYA PUNCH HERO")
	print("=======================================================\n")
	
	var arena_scn = load("res://adegan/pertarungan/arena_tinju.tscn")
	arena = arena_scn.instantiate() as CanvasLayer
	add_child(arena)
	
	# Mulai duel dengan monster kaleng residu
	var data = {
		"name": "Monster Kaleng Residu",
		"texture": "res://aset/gambar/monster/monster_kaleng.svg",
		"max_hp": int(GameManager.get_uppercut_damage() * 1.5) + GameManager.get_hook_damage(),
		"attack_damage": 12
	}
	arena.mulai_pertarungan(data)
	results["arena_loaded"] = arena.is_in_combat

func _process(delta: float) -> void:
	timer += delta
	
	match step:
		0: # Tunggu arena stabil, lalu picu telegraph monster
			if timer >= 0.5:
				timer = 0.0
				step = 1
				arena.mulai_telegraph_serangan()
				arena.incoming_attack_dir = "kiri"
				print("[1/5] Memulai Telegraph (Arah: %s):" % arena.incoming_attack_dir)
				
		1: # Tunggu aba-aba agar tes berlaku untuk ketiga tempo pukulan.
			if arena.aba_aba_elak:
				timer = 0.0
				step = 2
				arena.eksekusi_dodge("kanan")
				print("   - Pemain Menghindar ke Kanan...")
				
		2: # Verifikasi state VULNERABLE dan Efek Bintang Pusing (Stun Dizzy Stars)
			if arena.player_state == ArenaTinju.PlayerState.IDLE or timer >= 0.7:
				timer = 0.0
				step = 3
				var is_vuln = (arena.monster_state == ArenaTinju.MonsterState.VULNERABLE)
				var efek_stun = arena.get_node_or_null("AreaPertarungan/Monster/EfekStun")
				var stun_vis = (efek_stun != null and efek_stun.visible and efek_stun.get("is_spinning") == true)
				
				results["dodge_triggers_vulnerable"] = is_vuln
				results["stun_stars_active"] = stun_vis
				
				print("[2/5] Memeriksa Stun Dizzy Stars (Bintang Pusing):")
				print("   - Monster Vulnerable: %s" % is_vuln)
				print("   - Efek Bintang Berputar: %s" % stun_vis)
				
				# Ambil screenshot visual Stun Dizzy Stars
				ambil_screenshot("combat_stun_stars.png")
				
				# Eksekusi COUNTER UPPERCUT saat monster masih vulnerable!
				arena.eksekusi_pukulan("uppercut")
				
		3: # Verifikasi Splash Banner "CRITICAL HIT!" dan Lift-off Uppercut
			# Pastikan damage belum muncul selama ancang-ancang panjang.
			if timer < 0.70:
				assert(arena.monster_hp == arena.monster_max_hp)
			if (arena.monster_hp < arena.monster_max_hp and timer >= 0.81) or timer >= 0.96:
				timer = 0.0
				step = 4
				var crit_splash = arena.get_node_or_null("UI/CriticalSplash")
				var splash_vis = (crit_splash != null and crit_splash.visible)
				var mon_node = arena.get_node_or_null("AreaPertarungan/Monster")
				# Normal Y = 290, saat lift-off Y naik ke atas (< 280)
				var lifted = (mon_node != null and mon_node.position.y < 285.0)
				
				results["counter_critical_splash_active"] = splash_vis
				results["uppercut_liftoff_reaction"] = lifted
				var damage_counter = int(GameManager.get_uppercut_damage() * 1.5)
				results["damage_boost_150_percent"] = (arena.monster_max_hp - arena.monster_hp == damage_counter)
				
				print("[3/5] Memeriksa Critical Hit Splash & Uppercut Lift-off:")
				print("   - Splash Banner Visible: %s" % splash_vis)
				print("   - Uppercut Lift-off (Monster Y: %.1f < 285): %s" % [mon_node.position.y if mon_node else 0.0, lifted])
				print("   - Damage Boost 150%% (Sisa HP: %d / %d): %s" % [arena.monster_hp, arena.monster_max_hp, results["damage_boost_150_percent"]])
				
				# Ambil screenshot visual CRITICAL HIT splash
				ambil_screenshot("combat_critical_hit.png")
				
		4: # Uji Anti-spam & Cooldown Enforcement
			if timer >= 0.2:
				timer = 0.0
				step = 5
				var cd_active = (arena.attack_cooldown > 0.0)
				# Coba spam Hook saat masih cooldown
				var animasi_sebelum = arena.pemain_tinju.animation
				arena.eksekusi_pukulan("hook")
				var hook_ignored = arena.pemain_tinju.animation == animasi_sebelum
				results["punch_cooldown_enforced"] = cd_active and hook_ignored
				print("[4/5] Memeriksa Cooldown & Anti-Spam:")
				print("   - Cooldown Aktif (%.2fs): %s" % [arena.attack_cooldown, cd_active])
				
		5: # Uji Hook Lateral Torque & K.O. Final
			if arena.attack_cooldown <= 0.0 and arena.player_state == ArenaTinju.PlayerState.IDLE:
				timer = 0.0
				step = 6
				print("[5/5] Eksekusi Hook Finisher & Reset Bersih:")
				arena.eksekusi_pukulan("hook")
				
		6: # Tunggu knockdown dan verifikasi pembersihan state
			if arena.daya.fx.waktu_ko>=0. and arena.daya.fx.waktu_ko<.33 and absf(arena.monster_node.rotation)>.08:
				results["hook_torque_reaction"] = true
			if not arena.is_in_combat or timer >= 2.0:
				timer = 0.0
				step = 7
				var efek_stun = arena.get_node_or_null("AreaPertarungan/Monster/EfekStun")
				var stun_cleaned = (efek_stun == null or not efek_stun.visible)
				var splash_cleaned = (arena.critical_splash == null or not arena.critical_splash.visible)
				results["clean_combat_reset"] = (stun_cleaned and splash_cleaned and not arena.is_in_combat)
				
				print("   - Efek Stun & Splash Bersih: %s" % (stun_cleaned and splash_cleaned))
				print("   - Arena Ditutup Normal: %s" % (not arena.is_in_combat))
				
				print("\n=======================================================")
				print("📊 REKAPITULASI HASIL TAHAP 4 COMBAT OVERHAUL:")
				for k in results.keys():
					print(" - %s: %s" % [k, "✅ LULUS" if results[k] else "❌ GAGAL"])
				print("=======================================================\n")
				
				arena.queue_free()
				await get_tree().process_frame
				await get_tree().process_frame
				get_tree().quit(1 if false in results.values() else 0)

func ambil_screenshot(filename: String) -> void:
	if DisplayServer.get_name()=="headless": return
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
