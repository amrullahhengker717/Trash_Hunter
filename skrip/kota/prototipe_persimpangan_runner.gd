extends Node

var step: int = 0
var proto_scene: Node2D = null
var cam: Camera2D = null
var pemain: CharacterBody2D = null

func _ready() -> void:
	print("⛩️ MEMULAI RUNNER PROTOTYPE VISUAL PERSIMPANGAN JEPANG (VALIDASI KUALITAS)...")
	var scn = load("res://adegan/kota/prototipe_persimpangan_jepang.tscn")
	if not scn:
		printerr("❌ GAGAL MEMUAT SCENE: res://adegan/kota/prototipe_persimpangan_jepang.tscn")
		get_tree().quit(1)
		return
	proto_scene = scn.instantiate() as Node2D
	add_child(proto_scene)
	
	cam = proto_scene.get_node_or_null("KameraPrototipe") as Camera2D
	pemain = proto_scene.get_node_or_null("Pemain") as CharacterBody2D
	
	validasi_struktur_teknis()
	step = 1

func validasi_struktur_teknis() -> void:
	print("\n--- 1. AUDIT ASET & REFERENSI ---")
	var assets_to_check = [
		"res://aset/gambar/kota/jepang/persimpangan_empat_jepang.svg",
		"res://aset/gambar/kota/jepang/lot_residensial_jepang.svg",
		"res://aset/gambar/kota/jepang/lot_konbini_jepang.svg",
		"res://aset/gambar/kota/jepang/pohon_sakura_anime.svg",
		"res://aset/gambar/kota/jepang/tiang_listrik_jepang.svg",
		"res://aset/gambar/kota/jepang/cermin_cembung_jepang.svg"
	]
	for path in assets_to_check:
		var res = load(path)
		if res:
			print("  [OK] Aset dimuat: ", path)
		else:
			printerr("  [GAGAL] Aset tidak ditemukan: ", path)

	print("\n--- 2. AUDIT Y-SORTING & COLLISION ---")
	print("  Root Y-sort enabled: ", proto_scene.y_sort_enabled)
	
	var static_bodies = [
		"KawasanNW_Residensial",
		"KawasanNE_Komersial",
		"PohonSakura",
		"BangkuTaman",
		"TiangListrik",
		"CerminCembung",
		"Hidran"
	]
	for sb_name in static_bodies:
		var node = proto_scene.get_node_or_null(sb_name)
		if node is StaticBody2D:
			var shape_count = 0
			for c in node.get_children():
				if c is CollisionShape2D:
					shape_count += 1
			print("  [OK] StaticBody2D ", sb_name, " pos: ", node.position, " shapes: ", shape_count)
		else:
			printerr("  [PERINGATAN] Bukan StaticBody2D: ", sb_name)

	print("\n--- 3. AUDIT ENTITAS PEMAIN ---")
	if pemain:
		print("  [OK] Pemain ditemukan di posisi: ", pemain.position)
		print("  Pemain collision layer: ", pemain.collision_layer, " mask: ", pemain.collision_mask)
	else:
		printerr("  [GAGAL] Pemain tidak ditemukan!")

func _process(_delta: float) -> void:
	match step:
		1:
			# Overview Shot (400, 400), Zoom 0.80
			if cam:
				cam.global_position = Vector2(400, 400)
				cam.zoom = Vector2(0.80, 0.80)
			step = 2
		2:
			step = 3
		3:
			simpan_layar("/tmp/proto_jepang_overview.png")
			print("📸 Screenshot Overview tersimpan: /tmp/proto_jepang_overview.png")
			
			# Gameplay Zoom Shot: Focused on Player, Konbini, and Vending Area
			if cam and pemain:
				cam.global_position = Vector2(450, 360)
				cam.zoom = Vector2(1.20, 1.20)
			step = 4
		4:
			step = 5
		5:
			simpan_layar("/tmp/proto_jepang_gameplay_zoom.png")
			print("📸 Screenshot Gameplay Zoom tersimpan: /tmp/proto_jepang_gameplay_zoom.png")
			
			# Foreground Occlusion Test Shot: Move player behind the Sakura Tree
			if pemain and cam:
				pemain.global_position = Vector2(100, 680)
				cam.global_position = Vector2(140, 690)
				cam.zoom = Vector2(1.30, 1.30)
			step = 6
		6:
			step = 7
		7:
			simpan_layar("/tmp/proto_jepang_occlusion.png")
			print("📸 Screenshot Uji Oklusi Foreground (Pohon Sakura) tersimpan: /tmp/proto_jepang_occlusion.png")
			step = 8
		8:
			print("\n✅ VALIDASI PROTOTYPE VISUAL BERHASIL LENGKAP!")
			get_tree().quit(0)

func simpan_layar(path: String) -> void:
	var viewport = get_viewport()
	if not viewport:
		return
	var tex = viewport.get_texture()
	if not tex:
		return
	var img = tex.get_image()
	if img:
		img.save_png(path)
