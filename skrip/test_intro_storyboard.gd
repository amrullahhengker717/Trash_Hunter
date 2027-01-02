extends Node

const INTRO := "res://adegan/antarmuka/intro_video.tscn"
const DISTRIK := "res://adegan/kota/distrik_tahap_awal.tscn"

func _ready() -> void:
	uji.call_deferred()

func uji() -> void:
	var tree := get_tree()
	# Biarkan penguji mengamati pergantian scene dari luar scene aktif.
	tree.current_scene = null
	tree.create_timer(110.0).timeout.connect(func():
		push_error("Intro gagal menuju distrik.")
		tree.quit(1)
	)
	tree.change_scene_to_file(INTRO)
	await tree.scene_changed
	var intro := tree.current_scene
	var film: VideoStreamPlayer = intro.get_node("Bingkai/Film")
	var label: Label = intro.get_node("Takarir/Ucapan")
	var pembicara: Label = intro.get_node("Takarir/Pembicara")
	var teks_terlihat: Array[String] = []
	var urutan_pembicara: Array[String] = []
	while is_instance_valid(intro) and intro.is_inside_tree():
		if label.is_visible_in_tree() and not teks_terlihat.has(label.text):
			assert(label.get_line_count() == 1)
			teks_terlihat.append(label.text)
			urutan_pembicara.append(pembicara.text)
		await tree.process_frame
	if not tree.current_scene:
		await tree.scene_changed
	var urutan_diharapkan: Array[String] = ["Bu Guru", "Bu Guru", "Bu Guru", "Bu Guru", "Bu Guru", "Bu Guru", "Bu Guru", "Warga", "Master Bottle", "Master Bottle",
		"Bu Guru", "Bu Guru", "Justin", "Justin", "Justin", "Justin", "Justin", "Justin", "Master Bottle", "Master Bottle"]
	var jawaban := teks_terlihat.find("Hah? Sendirian?")
	if jawaban < 1 or teks_terlihat[jawaban - 1] != "Aku sendirian.":
		push_error("Justin perlu menyebut bahwa dia sendirian sebelum Master Bottle menjawab.")
		tree.quit(1)
		return
	if urutan_pembicara != urutan_diharapkan or tree.current_scene.scene_file_path != DISTRIK:
		push_error("Periksa urutan 20 takarir dan transisi otomatis.")
		tree.quit(1)
		return
	tree.change_scene_to_file(INTRO)
	await tree.scene_changed
	film = tree.current_scene.get_node("Bingkai/Film")
	if not film.is_playing():
		push_error("Video gagal diputar ulang.")
		tree.quit(1)
		return
	tree.current_scene.get_node("TopBar/BtnLewati").pressed.emit()
	await tree.scene_changed
	if tree.current_scene.scene_file_path != DISTRIK:
		push_error("Tombol Lewati gagal menuju distrik.")
		tree.quit(1)
		return
	print("Lulus: 20 takarir dan urutan pembicara, intro selesai otomatis, dan Lewati menuju distrik.")
	tree.quit()
