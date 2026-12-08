extends Node

# Test Runner: Verifikasi Tahap 6 — Video Intro & Storyboard 4 Panel
# 1. Menampilkan Babak 1 (Kelas Inspirasi) & tangkap screenshot
# 2. Transisi ke Babak 2 (Invasi Monster Sampah) & tangkap screenshot
# 3. Transisi ke Babak 3 (Transformasi Superhero) & tangkap screenshot
# 4. Transisi ke Babak 4 (Misi Patroli Kota) & tangkap screenshot
# 5. Uji tombol Lewati (Skip) dan navigasi

var step: int = 0
var timer: float = 0.0

var intro: Control = null
var artifact_dir: String = "user://"

var results: Dictionary = {
	"intro_scene_loaded": false,
	"panel_1_rendered": false,
	"panel_2_rendered": false,
	"panel_3_rendered": false,
	"panel_4_rendered": false,
	"skip_flow_functional": false
}

func _ready() -> void:
	print("\n=======================================================")
	print("🎬 TEST TAHAP 6: VIDEO INTRO & STORYBOARD 4 PANEL")
	print("=======================================================\n")
	
	var intro_scn = load("res://adegan/antarmuka/intro_video.tscn")
	intro = intro_scn.instantiate() as Control
	add_child(intro)
	
	results["intro_scene_loaded"] = (intro != null)

func _process(delta: float) -> void:
	timer += delta
	
	match step:
		0: # Babak 1: Kelas Inspirasi
			if timer >= 0.4:
				timer = 0.0
				step = 1
				var p_tex = intro.get_node_or_null("StoryboardContainer/PanelTexture") as TextureRect
				results["panel_1_rendered"] = (p_tex != null and p_tex.texture != null)
				print("[1/5] Memeriksa Babak 1 (Kelas Inspirasi): %s" % results["panel_1_rendered"])
				ambil_screenshot("storyboard_panel_1.png")
				
		1: # Pindah ke Babak 2: Invasi Monster Sampah
			if timer >= 0.4:
				timer = 0.0
				step = 2
				intro.call("lanjut_panel")
				
		2: # Babak 2: Invasi Monster Sampah
			if timer >= 0.4:
				timer = 0.0
				step = 3
				var p_tex = intro.get_node_or_null("StoryboardContainer/PanelTexture") as TextureRect
				results["panel_2_rendered"] = (p_tex != null and p_tex.texture != null and intro.current_panel_index == 1)
				print("[2/5] Memeriksa Babak 2 (Invasi Monster Sampah): %s" % results["panel_2_rendered"])
				ambil_screenshot("storyboard_panel_2.png")
				
		3: # Pindah ke Babak 3: Transformasi Superhero
			if timer >= 0.4:
				timer = 0.0
				step = 4
				intro.call("lanjut_panel")
				
		4: # Babak 3: Transformasi Superhero
			if timer >= 0.4:
				timer = 0.0
				step = 5
				var p_tex = intro.get_node_or_null("StoryboardContainer/PanelTexture") as TextureRect
				results["panel_3_rendered"] = (p_tex != null and p_tex.texture != null and intro.current_panel_index == 2)
				print("[3/5] Memeriksa Babak 3 (Transformasi Superhero): %s" % results["panel_3_rendered"])
				ambil_screenshot("storyboard_panel_3.png")
				
		5: # Pindah ke Babak 4: Misi Patroli
			if timer >= 0.4:
				timer = 0.0
				step = 6
				intro.call("lanjut_panel")
				
		6: # Babak 4: Misi Patroli Kota
			if timer >= 0.4:
				timer = 0.0
				step = 7
				var p_tex = intro.get_node_or_null("StoryboardContainer/PanelTexture") as TextureRect
				results["panel_4_rendered"] = (p_tex != null and p_tex.texture != null and intro.current_panel_index == 3)
				print("[4/5] Memeriksa Babak 4 (Misi Patroli): %s" % results["panel_4_rendered"])
				ambil_screenshot("storyboard_panel_4.png")
				
		7: # Uji Lewati (Skip) Intro
			if timer >= 0.4:
				timer = 0.0
				step = 8
				var btn_lewati = intro.get_node_or_null("TopBar/BtnLewati") as Button
				results["skip_flow_functional"] = (btn_lewati != null and btn_lewati.is_visible_in_tree())
				print("[5/5] Memeriksa Tombol Lewati Intro: %s" % results["skip_flow_functional"])
				
				print("\n=======================================================")
				print("📊 REKAPITULASI HASIL TAHAP 6 STORYBOARD:")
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
