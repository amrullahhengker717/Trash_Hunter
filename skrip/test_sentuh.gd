extends Node

func sentuh(id: int, pos: Vector2, tekan: bool, batal := false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = pos
	e.pressed = tekan
	e.canceled = batal
	get_viewport().push_input(e, true)

func geser(id: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = pos
	get_viewport().push_input(e, true)

func _ready() -> void:
	GameManager.otomatis = false
	GameManager.jalur = "user://uji_sentuh.cfg"
	var dunia := preload("res://adegan/kota/distrik_tahap_awal.tscn").instantiate()
	add_child(dunia)
	await get_tree().process_frame
	await get_tree().process_frame
	var hud := dunia.get_node("HUD") as HUD
	var pemain = dunia.get_node("Pemain")
	var p := hud.kendali.pusat()
	sentuh(3, p, true)
	geser(3, p + Vector2(36, 0))
	await get_tree().process_frame
	await get_tree().process_frame
	assert(pemain.virtual_input_vector.x > 0.3 and pemain.virtual_input_vector.x < 0.6)
	geser(3, p + Vector2(110, -110))
	assert(hud.kendali.arah.is_equal_approx(Vector2(1,-1).normalized()))
	var tombol := hud.btn_attack.get_global_transform_with_canvas() * (hud.btn_attack.size * 0.5)
	sentuh(1, tombol, true)
	sentuh(1, tombol, false)
	assert(pemain.is_attacking and not hud.kendali.arah.is_zero_approx())
	dunia.toggle_map_overview()
	await get_tree().process_frame
	await get_tree().process_frame
	assert(pemain.virtual_input_vector.is_zero_approx())
	dunia.toggle_map_overview()
	sentuh(3, p, false)
	var a := dunia.get_node("ArenaTinju") as ArenaTinju
	a.mulai_pertarungan({"name":"Monster Botol", "max_hp":400})
	a.monster_timer = 50
	await get_tree().process_frame
	assert(a.kendali and a.kendali.is_visible_in_tree() and not a.btn_jab.visible)
	assert(not hud.kendali.is_visible_in_tree())
	p = a.kendali.pusat()
	var kanan := a.kendali.size * Vector2(.76, .48)
	sentuh(4, p, true)
	geser(4, p + Vector2.LEFT * 82)
	assert(a.current_dodge_dir == "kiri")
	await get_tree().create_timer(1.0).timeout
	geser(4, p + Vector2.LEFT * 80)
	assert(a.player_state == a.PlayerState.IDLE)
	geser(4, p)
	geser(4, p + Vector2.RIGHT * 76)
	assert(a.current_dodge_dir == "kanan")
	await get_tree().create_timer(1.0).timeout
	geser(4, p + Vector2.DOWN * 80)
	assert(a.player_state == a.PlayerState.BLOCKING)
	sentuh(2, kanan, true)
	sentuh(2, kanan, false, true)
	assert(a.player_state == a.PlayerState.BLOCKING)
	sentuh(2, kanan, true)
	sentuh(2, kanan + Vector2(3,-2), false)
	assert(str(a.pemain_tinju.animation).begins_with("jab_"))
	sentuh(4, p, false)
	assert(not a.tahan_sentuh)
	for v in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP]:
		await get_tree().create_timer(a.attack_cooldown + 0.2).timeout
		sentuh(2, kanan, true)
		geser(2, kanan + v * 72)
		assert(str(a.pemain_tinju.animation).begins_with("uppercut_" if v == Vector2.UP else "hook_"))
		await get_tree().create_timer(a.attack_cooldown + 0.2).timeout
		sentuh(2, kanan, false)
		assert(a.player_state == a.PlayerState.IDLE)
	sentuh(5, a.kendali.ikon(2), true)
	sentuh(5, a.kendali.ikon(2), false)
	assert(str(a.pemain_tinju.animation).begins_with("uppercut_"))
	await get_tree().create_timer(a.attack_cooldown + 0.2).timeout
	sentuh(4, p + Vector2.DOWN * 80, true)
	get_window().focus_exited.emit()
	assert(not a.tahan_sentuh)
	sentuh(4, p + Vector2.DOWN * 80, true)
	await get_tree().create_timer(2.6).timeout
	assert(a.daya.energi == 100)
	var jurus: Vector2 = a.daya.jurus.get_global_transform_with_canvas() * (a.daya.jurus.size * 0.5)
	sentuh(7, jurus, true)
	sentuh(7, jurus, false)
	assert(a.daya.aktif >= 0 and not a.tahan_sentuh)
	var ukuran := a.kendali.size
	a.tutup_arena()
	dunia.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	print("SENTUH_OK ", ukuran)
	get_tree().quit()
