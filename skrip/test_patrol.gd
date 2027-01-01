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
	uji_tempo(dunia.get_node("ArenaTinju"))
	uji_petinju(dunia.get_node("ArenaTinju"))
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

func uji_petinju(arena: ArenaTinju) -> void:
	var sprite := arena.animasi_botol
	for jenis in ["Kardus","Kaleng","Apel","Botol"]:
		arena.mulai_pertarungan({"name":"Monster "+jenis})
		var wajah := sprite.get_node_or_null("Rangka/Wajah") as Sprite2D
		if jenis == "Botol":
			assert(wajah == null and sprite.material == null)
		else:
			assert(wajah.frame == ["Kardus","Kaleng","Apel"].find(jenis))
			for aksi in sprite.sprite_frames.get_animation_names():
				sprite.play(aksi)
				for i in sprite.sprite_frames.get_frame_count(aksi):
					sprite.frame = i
					var pusat := wajah.position / 3.0
					assert(absf(pusat.x) < 100 and pusat.y > -255 and pusat.y < -80)
		assert(arena.pemain_tinju.get_index()>arena.monster_node.get_index())
		assert(arena.pemain_tinju.z_index>=arena.monster_node.z_index)
		uji_rangka(sprite)
		arena.tutup_arena()
	print("Lulus: identitas dan posisi wajah empat petinju.")

func uji_tempo(arena: ArenaTinju) -> void:
	for sisi in ["kiri", "kanan"]:
		var sebelumnya := 0.0
		for jenis in [&"jab", &"hook", &"uppercut"]:
			var aksi := StringName("%s_%s" % [jenis, sisi])
			var pemain := arena.pemain_tinju.sprite_frames
			var lawan := arena.animasi_botol.sprite_frames
			var siap := StringName("telegraph_" + str(aksi))
			var pukul := StringName("punch_" + str(aksi))
			var n := lawan.get_frame_count(siap)
			assert(n >= 5)
			assert(pemain.get_frame_count(aksi) >= 20)
			assert(pemain.get_frame_count(aksi) == n + lawan.get_frame_count(pukul))
			var durasi := arena.durasi_frame(lawan, siap, 0, n)
			assert(is_equal_approx(durasi, ArenaTinju.ANCAMAN_MONSTER[jenis]))
			var ayun := arena.durasi_frame(lawan, pukul, 0, arena.indeks_kontak(lawan, pukul))
			assert(ayun < ArenaTinju.JARAK_ABA_KE_KONTAK)
			var kontak := arena.durasi_frame(pemain, aksi, 0, arena.indeks_kontak(pemain, aksi))
			assert(kontak > sebelumnya)
			sebelumnya = kontak
	print("Lulus: tempo, pose dan kontak enam pukulan untuk kedua petinju.")


func uji_rangka(sprite: AnimatedSprite2D) -> void:
	var rig = sprite.get_node("Rangka")
	for sisi in ["kiri","kanan"]:
		var i := 0 if sisi == "kiri" else 1
		for aksi in ["jab","hook","uppercut"]:
			sprite.play(StringName("telegraph_" + aksi + "_" + sisi))
			var n := sprite.sprite_frames.get_frame_count(sprite.animation)
			sprite.set_frame_and_progress(n >> 1, 0.1)
			rig.perbarui_pose(0.0)
			var titik: Vector2 = rig.sarung[i].position
			sprite.set_frame_and_progress(n >> 1, 0.9)
			rig.perbarui_pose(0.0)
			assert(titik.distance_to(rig.sarung[i].position) > 0.5)
			sprite.set_frame_and_progress(n-1, 1.0)
			rig.perbarui_pose(0.0)
			var awal: Vector2 = rig.sarung[i].position
			sprite.play(StringName("punch_" + aksi + "_" + sisi))
			rig.perbarui_pose(0.0)
			assert(awal.distance_to(rig.sarung[i].position) < 0.1)
			sprite.set_frame_and_progress(rig.kontak, 0)
			rig.perbarui_pose(0.0)
			assert(rig.sarung[i].scale.x > 0.7)
			assert(rig.lengan[i].z_index==1 and rig.lengan[1-i].z_index==0)
			rig.pemain.play(&"dodge_kiri")
			rig.perbarui_pose(0.)
			assert(rig.lengan[i].z_index==0)
			rig.pemain.play(&"idle")
	for aksi in sprite.sprite_frames.get_animation_names():
		sprite.play(aksi)
		for f in sprite.sprite_frames.get_frame_count(aksi):
			sprite.set_frame_and_progress(f,.5)
			rig.perbarui_pose(1./30.)
			for i in 2:
				assert(rig.sarung[i].get_parent()==rig.lengan[i])
				assert(rig.sarung[i].z_index==0)
				if rig.lengan[i].z_index>0:
					assert(String(aksi).begins_with("punch_") and rig.rentang>.24)
				assert(rig.siku[i].distance_to(rig.pundak[i])<=rig.LENGAN_ATAS+.01)
				assert(rig.siku[i].distance_to(rig.sarung[i].position)<=rig.LENGAN_BAWAH+.01)
