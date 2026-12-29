extends Node

# Uji jalur kota dengan ukuran tabrakan pemain, tanpa gangguan patroli.
func _ready() -> void:
	GameManager.otomatis = false
	var kota := preload("res://adegan/kota/distrik_tahap_awal.tscn").instantiate()
	add_child(kota)
	var pemain: CharacterBody2D = kota.get_node("Pemain")
	pemain.collision_mask = 4
	pemain.set_physics_process(false)
	await get_tree().physics_frame
	var jalur := [
		[Vector2(70,395),Vector2(2330,395)],
		[Vector2(70,1145),Vector2(2330,1145)],
		[Vector2(1200,395),Vector2(1200,1310)],
		[Vector2(1960,395),Vector2(1960,1145)],
		[Vector2(563,395),Vector2(563,560)]
	]
	for tempat in ["Bank","Toko","GedungGym"]:
		var pintu: Vector2 = kota.get_node(tempat).position
		jalur.append([Vector2(pintu.x,1145),pintu+Vector2(0,42)])
	for rute in jalur:
		if pemain.test_move(Transform2D(0,rute[0]),rute[1]-rute[0]):
			push_error("Jalur terhalang %s" % str(rute))
			get_tree().quit(1)
			return
	for x in [450,940,1570,2200]:
		if not pemain.test_move(Transform2D(0,Vector2(x,1145)),Vector2(0,-400)):
			push_error("Bangunan tembus pada x=%d" % x)
			get_tree().quit(1)
			return
	if DisplayServer.get_name() != "headless":
		kota.toggle_map_overview()
		await get_tree().create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://pesisir.png")
	print("Lulus: delapan jalur pesisir dan empat batas bangunan.")
	get_tree().quit()
