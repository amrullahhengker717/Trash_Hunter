extends Node

func _ready() -> void:
	var a := preload("res://adegan/pertarungan/arena_tinju.tscn").instantiate() as ArenaTinju
	add_child(a)
	var g := GameManager
	g.jalur = "user://uji_emblem.cfg"
	g.arsip.clear()
	g.otomatis = true
	g.pilih_profil("A")
	g.emblem = 3
	g.simpan()
	g.pilih_profil("B")
	assert(g.emblem==0)
	g.pilih_profil("A")
	assert(g.emblem==3)
	for i in 5:
		g.emblem = i
		g.player_hp = 90
		a.mulai_pertarungan({"name":"Monster Apel","max_hp":180})
		a.monster_timer = 20
		a.daya.lepas()
		assert(a.player_state==a.PlayerState.IDLE)
		assert(a.daya.energi==0)
		a.btn_block.button_down.emit()
		await get_tree().create_timer(2.5).timeout
		if i%2 == 0:
			a.btn_block.button_up.emit()
		assert(a.daya.energi==100)
		a.daya.lepas()
		if i%2==1:
			a.btn_block.button_up.emit()
		assert(a.daya.energi==0 and a.player_state==a.PlayerState.ATTACKING)
		await get_tree().create_timer(.32).timeout
		assert(a.daya.fx.persiapan>.8 and a.monster_hp==180)
		assert(a.pemain_tinju.animation==&"block")
		await get_tree().create_timer(1.42).timeout
		var harapan: int = 180 - [46,39,31,35,32][i]
		assert(a.monster_hp==harapan)
		if i==2: assert(a.monster_state==a.MonsterState.VULNERABLE)
		if i==3: assert(a.monster_timer>1.5 and a.monster_timer<2.7)
		if i==4: assert(a.player_hp==102 and g.player_hp==102)
		a.tutup_arena()
		assert(a.daya.fx.ledakan.is_empty() and not a.daya.fx.jubah.visible)
		assert(not a.daya.isi.playing)
		for suara in a.daya.suara:
			assert(not suara.playing)
	a.mulai_pertarungan({"name":"Monster Botol"})
	a.daya.lawan = 100
	a.mulai_telegraph_serangan()
	assert(a.daya.kuat and a.jenis_pukulan_botol==&"uppercut")
	a.tutup_arena()
	await get_tree().create_timer(.6).timeout
	assert(a.daya.aktif==-1 and not a.daya.fx.jubah.visible)
	print("Lulus: profil, blok, lima jurus, efek, serangan penuh lawan dan reset.")
	get_tree().quit()
