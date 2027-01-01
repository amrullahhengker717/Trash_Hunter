extends Node

func _ready() -> void:
	var a := preload("res://adegan/pertarungan/arena_tinju.tscn").instantiate() as ArenaTinju
	add_child(a)
	var g := GameManager
	g.jalur = "user://uji_emblem.cfg"
	g.arsip.clear()
	g.otomatis = true
	g.pilih_profil("A")
	g.emblem = 5
	g.simpan()
	g.pilih_profil("B")
	assert(g.emblem==0)
	g.pilih_profil("A")
	assert(g.emblem==5)
	for i in 6:
		g.emblem = i
		g.player_hp = 90
		a.mulai_pertarungan({"name":"Monster Apel","max_hp":180})
		assert(a.status_ring.kepala.frame==2)
		assert(a.status_ring.rasio().y==1.)
		a.monster_timer = 20
		a.daya.lepas()
		assert(a.player_state==a.PlayerState.IDLE)
		assert(a.daya.energi==0)
		a.btn_block.button_down.emit()
		await get_tree().create_timer(2.5).timeout
		if i%2 == 0:
			a.btn_block.button_up.emit()
		assert(a.daya.energi==100)
		a.daya.jurus.pressed.emit()
		if i%2==1:
			a.btn_block.button_up.emit()
		var k = a.daya.kombo
		assert(k.sorot.visible and k.kena==0 and a.daya.energi==0)
		assert(k.sorot.id==i and not k.sorot.penutup)
		assert(k.sorot.orbit.justin.sprite_frames==a.pemain_tinju.sprite_frames)
		assert(k.sorot.orbit.justin.material==a.pemain_tinju.material)
		assert(k.sorot.dekat.sprite_frames==a.pemain_tinju.sprite_frames)
		assert(not a.daya.jurus.visible and not a.btn_jab.is_visible_in_tree())
		assert(a.player_state==a.PlayerState.ATTACKING)
		a.daya.lepas()
		var awal_orbit: float = k.sorot.orbit.sudut
		await get_tree().create_timer(.68).timeout
		assert(k.sorot.visible and a.monster_hp==180)
		var orbit_penuh := false
		var terbang := false
		var meteor := false
		var fokus := false
		var terpisah := false
		var raung := false
		var efek := false
		var merunduk := false
		var sorot_akhir := false
		var jurus_akhir := false
		var sapuan := false
		var tekanan := false
		var hentakan := false
		var batas := 7.
		while a.daya.aktif>=0 and batas>0:
			await get_tree().process_frame
			batas -= get_process_delta_time()
			orbit_penuh = orbit_penuh or absf(k.sorot.orbit.sudut-awal_orbit)>TAU-.02
			sapuan = sapuan or a.daya.fx.sapuan>0.
			tekanan = tekanan or k.tekanan>.8
			if k.hentakan>.85:
				assert(k.kena==k.E.KOMBO[i].size())
				hentakan = true
			for e in a.daya.fx.ledakan:
				efek = efek or e.jenis==i
			if i==0:
				for audio in a.daya.suara:
					if audio.stream==a.daya.SUARA.raung:
						assert(k.kena==4)
						raung = true
			if a.daya.fx.ancang==i:
				jurus_akhir = true
				if i==0:
					if k.sorot.penutup and k.sorot.visible:
						assert(k.sorot.dekat.animation==a.pemain_tinju.animation)
						assert(k.sorot.dekat.frame==a.pemain_tinju.frame)
					sorot_akhir = sorot_akhir or (k.sorot.penutup and k.sorot.visible and k.kena==3)
					merunduk = merunduk or (not k.sorot.visible and a.pemain_tinju.position.y>a.POSISI_PEMAIN.y+40.)
			if k.lompat>.9:
				assert(k.kena==4)
				terbang = true
				terpisah = terpisah or absf(a.monster_node.position.x-a.pemain_tinju.position.x)>120.
			fokus = fokus or k.fokus_akhir>.9
			meteor = meteor or a.daya.fx.meteor>.5
		assert(orbit_penuh and sapuan and tekanan and hentakan)
		assert(k.tekanan==0 and k.hentakan==0 and a.daya.fx.sapuan<0.)
		assert(jurus_akhir and a.daya.fx.ancang==-1)
		assert(a.daya.jurus.visible and a.btn_jab.is_visible_in_tree())
		assert(merunduk==(i==0) and sorot_akhir==(i==0))
		assert(efek and raung==(i==0))
		assert(batas>0 and not k.sorot.visible)
		assert(fokus and is_zero_approx(k.fokus_akhir) and is_zero_approx(k.lompat))
		assert(k.kena==[4,3,4,3,3,4][i])
		assert(terbang==(i==0) and terpisah==terbang and meteor==(i==5))
		assert(a.monster_hp==180-[46,39,31,35,32,44][i])
		if i==2: assert(a.monster_state==a.MonsterState.VULNERABLE)
		if i==3:
			assert(a.monster_state==a.MonsterState.BEKU and a.daya.fx.beku)
			await get_tree().create_timer(.65).timeout
			assert(a.daya.fx.beku and a.daya.fx.beku_sejak>.24)
			assert(a.jarak_es>.9 and a.lensa_zoom<1.12)
			await get_tree().create_timer(.405).timeout
			assert(not a.daya.fx.beku and a.monster_state==a.MonsterState.IDLE)
			assert(a.daya.fx.retakan>=0.)
		if i==4: assert(a.player_hp==102 and g.player_hp==102)
		a.tutup_arena()
		assert(a.daya.fx.ledakan.is_empty() and not a.daya.fx.jubah.visible)
		assert(not a.daya.isi.playing and a.daya.fx.retakan<0 and a.daya.fx.ancang<0)
		for suara in a.daya.suara:
			assert(not suara.playing)
	a.mulai_pertarungan({"name":"Monster Botol"})
	assert(a.status_ring.kepala.frame==0 and a.status_ring.kepala.hframes==1)
	# Keluar di tengah jatuh tidak boleh memutar atau menutup duel baru.
	a.terapkan_damage_ke_monster(a.monster_hp,"hook")
	a.tutup_arena()
	a.mulai_pertarungan({"name":"Monster Botol"})
	a.monster_timer = 20
	await get_tree().create_timer(1.4).timeout
	assert(a.is_active and is_zero_approx(a.monster_node.rotation) and a.daya.fx.waktu_ko<0.)
	g.emblem = 3
	a.daya.tambah(100)
	a.monster_mengelak("kanan")
	var awal := a.monster_hp
	a.daya.lepas()
	await get_tree().create_timer(a.daya.kombo.durasi_awal+.60).timeout
	assert(a.monster_hp==awal and not a.daya.fx.beku and a.daya.kombo.kena==0)
	a.tutup_arena()
	# KO di tengah kombo membatalkan sisa benturan dan tidak terbawa ke duel baru.
	g.emblem = 5
	a.mulai_pertarungan({"name":"Monster Apel","max_hp":4})
	a.daya.tambah(100)
	a.daya.lepas()
	await get_tree().create_timer(a.daya.kombo.durasi_awal+.31).timeout
	assert(a.combat_resolved and a.monster_hp==0 and a.daya.kombo.kena==1)
	await get_tree().create_timer(.75).timeout
	assert(a.daya.fx.waktu_ko>.55 and a.monster_node.scale==Vector2.ONE)
	await get_tree().create_timer(.60).timeout
	assert(a.daya.fx.waktu_ko<0.)
	assert(not a.is_in_combat and a.daya.aktif==-1 and a.daya.fx.meteor<0)
	a.mulai_pertarungan({"name":"Monster Kaleng"})
	a.daya.tambah(100)
	a.daya.lepas()
	assert(a.daya.kombo.sorot.visible)
	a.tutup_arena()
	assert(not a.daya.kombo.sorot.visible)
	a.mulai_pertarungan({"name":"Monster Botol"})
	a.daya.lawan = 100
	a.mulai_telegraph_serangan()
	assert(a.daya.kuat and a.jenis_pukulan_botol==&"uppercut")
	a.tutup_arena()
	await get_tree().create_timer(.6).timeout
	assert(a.daya.aktif==-1 and not a.daya.fx.jubah.visible)
	print("Lulus: profil, blok, enam kombo, lompatan, meteor, beku dan elak, serangan penuh lawan dan reset.")
	get_tree().quit()
