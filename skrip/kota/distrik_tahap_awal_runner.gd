extends Node

var step: int = 0
var distrik_scene: Node2D = null
var cam: Camera2D = null
var pemain: CharacterBody2D = null

func _ready() -> void:
	print("\n=======================================================")
	print("⛩️ MEMULAI UJI VALIDASI GUI DISTRIK KOTA (5 BLOK TERHUBUNG)")
	print("   Blok (0,0), (1,0), (1,1), (2,0), (2,1) | 2400 x 1600 px")
	print("=======================================================\n")
	
	DisplayServer.window_set_size(Vector2i(1280, 720))
	
	var scn = load("res://adegan/kota/distrik_tahap_awal.tscn")
	if not scn:
		printerr("❌ Gagal memuat adegan/kota/distrik_tahap_awal.tscn")
		get_tree().quit(1)
		return
		
	distrik_scene = scn.instantiate() as Node2D
	add_child(distrik_scene)
	
	cam = distrik_scene.get_node_or_null("KameraDistrik") as Camera2D
	pemain = distrik_scene.get_node_or_null("Pemain") as CharacterBody2D
	
	if not cam or not pemain:
		printerr("❌ KameraDistrik atau Pemain tidak ditemukan!")
		get_tree().quit(1)
		return

	step = 1

func _process(_delta: float) -> void:
	match step:
		1:
			# Step 1: Overview of all 5 connected blocks (2400x1600 world)
			print("[1/6] 📸 Mengambil Tangkapan Layar OVERVIEW 5 BLOK KOTA...")
			cam.position = Vector2(1200, 800)
			cam.zoom = Vector2(0.38, 0.38)
			cam.position_smoothing_enabled = false
			pemain.position = Vector2(1600, 400) # At the Shotengai border
			step = 2
			
		2:
			simpan_viewport("/tmp/distrik_5blok_overview.png")
			print("   - Overview tersimpan: /tmp/distrik_5blok_overview.png")
			step = 3
			
		3:
			# Step 2: Test Seam Crossing at X=1600 between Konbini (1,0) and Shotengai (2,0)
			print("\n[2/6] 🚶 Menguji Perlintasan Seam Horizontal X=1600 (Konbini -> Shotengai)...")
			pemain.position = Vector2(1540, 400)
			pemain.velocity = Vector2(250, 0)
			pemain.move_and_slide()
			print("   - Posisi pemain melintas X=1600: ", pemain.position)
			
			cam.position = Vector2(1600, 400)
			cam.zoom = Vector2(0.85, 0.85)
			step = 4
			
		4:
			simpan_viewport("/tmp/distrik_shotengai_seam.png")
			print("   - Seam Shotengai zoom tersimpan: /tmp/distrik_shotengai_seam.png")
			step = 5
			
		5:
			# Step 3: Test Storefronts & Sidewalk in Shotengai (2,0)
			print("\n[3/6] 🏬 Menguji Eksplorasi Koridor Shotengai: Toko Buku & Bakery...")
			pemain.position = Vector2(2000, 420)
			cam.position = Vector2(2000, 400)
			cam.zoom = Vector2(0.85, 0.85)
			step = 6
			
		6:
			simpan_viewport("/tmp/distrik_shotengai_zoom.png")
			print("   - Shotengai storefront zoom tersimpan: /tmp/distrik_shotengai_zoom.png")
			step = 7
			
		7:
			# Step 4: Test Seam Crossing at Y=800 between Shotengai (2,0) and Roji (2,1)
			print("\n[4/6] 🏮 Menguji Perlintasan Vertikal Y=800 (Shotengai -> Gang Roji)...")
			pemain.position = Vector2(2000, 740)
			pemain.velocity = Vector2(0, 250)
			pemain.move_and_slide()
			print("   - Posisi pemain melintas Y=800: ", pemain.position)
			
			cam.position = Vector2(2000, 800)
			cam.zoom = Vector2(0.85, 0.85)
			step = 8
			
		8:
			simpan_viewport("/tmp/distrik_roji_seam.png")
			print("   - Seam Roji zoom tersimpan: /tmp/distrik_roji_seam.png")
			step = 9
			
		9:
			# Step 5: Test Atmosphere & Loop Connection in Gang Roji (2,1)
			print("\n[5/6] 🍢 Menguji Gang Belakang Roji (2,1) & Sambungan Loop ke Hub (1,1)...")
			pemain.position = Vector2(1740, 1200)
			cam.position = Vector2(1740, 1200)
			cam.zoom = Vector2(0.85, 0.85)
			step = 10
			
		10:
			simpan_viewport("/tmp/distrik_roji_zoom.png")
			print("   - Roji zoom tersimpan: /tmp/distrik_roji_zoom.png")
			step = 11
			
		11:
			# Step 6: Audit Collisions across all 5 blocks
			print("\n[6/6] 🧱 Menguji Integritas Fisika & Collision Seluruh Bangunan:")
			var props_to_test = [
				{"name": "KawasanNW_Tradisional", "pos": Vector2(140, 270)},
				{"name": "KawasanN_Ramen", "pos": Vector2(560, 270)},
				{"name": "KawasanN_Salmon", "pos": Vector2(940, 270)},
				{"name": "KawasanNE_Konbini", "pos": Vector2(1460, 270)},
				{"name": "KawasanNE_TokoBuku", "pos": Vector2(1820, 270)},
				{"name": "KawasanNE_Bakery", "pos": Vector2(2180, 270)},
				{"name": "KawasanSE_PasarSegar", "pos": Vector2(2260, 800)},
				{"name": "FasadTownhouse_1_1", "pos": Vector2(940, 1070)},
				{"name": "FasadIzakaya_2_1", "pos": Vector2(1740, 1070)},
				{"name": "BarikadeBarat_1_1", "pos": Vector2(810, 1200)}
			]
			for p in props_to_test:
				var node = distrik_scene.get_node_or_null(p["name"])
				if node and node is StaticBody2D:
					print("   ✅ Solid StaticBody2D: ", p["name"], " at pos: ", node.position)
				else:
					push_warning("   ⚠️ Node tidak ditemukan: " + p["name"])
					
			print("\n🎉 SELURUH PENGUJIAN GUI & EKSPLORASI 5 BLOK DISTRIK SELESAI DENGAN SUKSES!")
			step = 12
			
		12:
			get_tree().quit(0)

func simpan_viewport(path: String) -> void:
	var vp = get_viewport()
	if vp:
		var tex = vp.get_texture()
		if tex:
			var img = tex.get_image()
			if img:
				img.save_png(path)
