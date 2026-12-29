extends Node

func _ready() -> void:
	var g := GameManager
	g.otomatis = false
	g.jalur = "user://uji_patrol.cfg"
	g.arsip.clear()
	g.otomatis = true
	g.pilih_profil("A")
	var dunia = preload("res://adegan/kota/distrik_tahap_awal.tscn").instantiate()
	add_child(dunia)
	await get_tree().process_frame
	assert(dunia.get_node("SpawnerMonster").get_active_count() == 4)
	assert(g.prestasi.is_empty())
	g.collect_trash({"name":"Sisa Apel","kategori":"organik"})
	var salah := g.sort_trash(0,"anorganik")
	assert(not salah and g.siap_setor == 0 and g.trash_inventory.size() == 1)
	assert(not g.prestasi.has("first_sort"))
	g.sort_trash(0,"organik")
	g.on_monster_defeated()
	g.setor()
	g.setor()
	assert(g.koin == 20 and g.setoran == 1)
	g.pakai("Emas")
	assert(g.koin == 20 and g.sarung == "Merah")
	g.pakai("Samudra")
	g.pakai("Samudra")
	assert(g.koin == 0 and g.sarung == "Samudra")
	for i in 2:
		g.collect_trash({"name":"Kaleng","kategori":"anorganik"})
		g.sort_trash(0,"anorganik")
	g.setor()
	g.pakai("Mint")
	g.upgrade_stat("jab")
	assert(g.baju == "Mint" and g.level() == 2 and g.koin == 10)
	assert(g.prestasi.has("bank") and g.prestasi.has("gym_member"))
	assert(not g.prestasi.has("stamina_boost"))
	g.collect_trash({"name":"Kardus","kategori":"anorganik"})
	dunia.queue_free()
	await get_tree().process_frame
	g.pilih_profil("B")
	assert(g.koin == 0 and g.level() == 1 and g.jab_level == 1 and g.trash_inventory.is_empty())
	g.arsip.clear()
	var hasil := g.arsip.load(g.jalur)
	assert(hasil == OK)
	g.pilih_profil("A")
	assert(g.jab_level == 2 and g.koin == 10 and g.trash_inventory.size() == 1)
	assert(g.sarung == "Samudra" and g.baju == "Mint" and g.prestasi.has("bank"))
	print("Lulus: 4 monster, pilah ulang, bank, koleksi, gym dan dua profil lokal.")
	get_tree().quit()
