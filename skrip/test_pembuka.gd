extends Node

func _ready() -> void:
	GameManager.otomatis = false
	GameManager.jalur = "user://uji_pembuka.cfg"
	uji.call_deferred()

func uji() -> void:
	var tree := get_tree()
	tree.current_scene = null
	tree.change_scene_to_file("res://adegan/antarmuka/pembuka.tscn")
	await tree.scene_changed
	var awal := tree.current_scene
	assert(awal.get_node("Layar/Film").is_playing())
	awal.get_node("Lewati").pressed.emit()
	await tree.scene_changed
	var menu = tree.current_scene
	assert(menu.name==&"MenuUtama")
	for bahasa in ["id","en"]:
		menu.bahasa = bahasa
		menu._perbarui_teks()
		for tombol in ["Opsi","Bantuan","Kredit"]:
			var b: Button = menu.get_node("%"+tombol)
			b.pressed.emit()
			await tree.process_frame
			assert(menu.get_node("%Modal").visible)
			assert(not menu.get_node("%IsiPanel").text.is_empty())
			assert(menu.get_node("%Tutup").get_global_rect().end.y<=menu.size.y)
			menu.get_node("%Tutup").pressed.emit()
			assert(not menu.get_node("%Modal").visible)
	menu.get_node("%Mulai").pressed.emit()
	await tree.scene_changed
	assert(tree.current_scene.name==&"IntroVideo")
	assert(tree.current_scene.get_node("Bingkai/Film").is_playing())
	tree.current_scene.get_node("TopBar/BtnLewati").pressed.emit()
	await tree.scene_changed
	assert(tree.current_scene.scene_file_path.ends_with("distrik_tahap_awal.tscn"))
	print("Lulus: pembuka, kedua bahasa, tiga panel, prolog dan transisi ke kota.")
	tree.quit()
