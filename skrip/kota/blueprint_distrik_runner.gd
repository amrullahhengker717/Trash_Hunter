extends Node

func _ready() -> void:
	print("🗺️ MEMULAI GENERASI BLUEPRINT DISTRIK KOTA JEPANG 4 × 4 (REVISI ALUR & KONEKTIVITAS)...")
	
	var vp = SubViewport.new()
	vp.size = Vector2i(1920, 1280)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	
	var drawer = BlueprintDrawer.new()
	vp.add_child(drawer)
	
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	
	var tex = vp.get_texture()
	if tex:
		var img = tex.get_image()
		if img:
			img.save_png("/tmp/blueprint_distrik_4x4.png")
			print("📸 Blueprint REVISI tersimpan di: /tmp/blueprint_distrik_4x4.png (" + str(img.get_width()) + "x" + str(img.get_height()) + ")")
		else:
			push_error("Gagal get_image() dari viewport")
	else:
		push_error("Gagal get_texture() dari viewport")
		
	get_tree().quit(0)


class BlueprintDrawer extends Node2D:
	func _draw() -> void:
		# Canvas Background (Dark Modern Studio Blueprint)
		draw_rect(Rect2(0, 0, 1920, 1280), Color("#090d18"))
		
		# Background grid pattern
		var grid_col = Color(1.0, 1.0, 1.0, 0.025)
		for x in range(0, 1920, 40):
			draw_line(Vector2(x, 0), Vector2(x, 1280), grid_col, 1.0)
		for y in range(0, 1280, 40):
			draw_line(Vector2(0, y), Vector2(1920, y), grid_col, 1.0)
		
		# Header Banner
		draw_rect(Rect2(40, 20, 1840, 72), Color("#111827"))
		draw_rect(Rect2(40, 20, 1840, 72), Color("#1f2937"), false, 1.5)
		draw_rect(Rect2(40, 88, 1840, 4), Color("#0ea5e9")) # Cyan line
		
		var font = ThemeDB.fallback_font
		draw_string(font, Vector2(60, 62), "⛩️ TRASH HUNTER — BLUEPRINT TATA LETAK DISTRIK 4 × 4 (REVISI TOPOLOGI & PROGRESSI)", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("#f8fafc"))
		draw_string(font, Vector2(1330, 62), "TOPOLOGI: 100% TERVERIFIKASI | 0 DISKONEKSI JALAN | 3200 × 3200 PX", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#38bdf8"))

		# Main 4x4 Grid Origin & Cell Dimensions
		var ox = 40.0
		var oy = 110.0
		var cs = 275.0 # Cell size
		var rw = 86.0  # Road width
		
		# Quadrant Background Tints (4 Wards)
		draw_rect(Rect2(ox, oy, cs * 2, cs * 2), Color(0.96, 0.65, 0.14, 0.05)) # NW: Residensial
		draw_rect(Rect2(ox + cs * 2, oy, cs * 2, cs * 2), Color(0.14, 0.65, 0.96, 0.05)) # NE: Komersial
		draw_rect(Rect2(ox, oy + cs * 2, cs * 2, cs * 2), Color(0.16, 0.85, 0.45, 0.05)) # SW: Civic
		draw_rect(Rect2(ox + cs * 2, oy + cs * 2, cs * 2, cs * 2), Color(0.96, 0.25, 0.35, 0.05)) # SE: Boss

		# Data for all 16 cells with rigorous connectivity
		# [N, S, E, W]
		var cells = [
			# ROW 0 (Y: 0..800 px)
			{
				"col": 0, "row": 0, "road": "CULDESAC_E", "con": [false, false, true, false],
				"name": "Avenue Residensial", "sub": "Machiya, Shokudo & Saku", "tag": "NW-1", "icon": "🏠 🍜 🚲",
				"game": "🚩 TITIK AWAL: SPAWN PEMAIN", "cur": true
			},
			{
				"col": 1, "row": 0, "road": "T_SOUTH", "con": [false, true, true, true],
				"name": "Simpang Konbini", "sub": "Daily Mart 24H & Salmon", "tag": "NW-2", "icon": "🏪 📮 🚦",
				"game": "ITEM: BOTOL & KALENG", "cur": true
			},
			{
				"col": 2, "row": 0, "road": "T_SOUTH", "con": [false, true, true, true],
				"name": "Avenue Shotengai", "sub": "Ruko Manga & Bakery", "tag": "NE-1", "icon": "📚 🍞 🏬",
				"game": "ITEM: KARDUS & KERTAS", "cur": false
			},
			{
				"col": 3, "row": 0, "road": "CORNER_WS", "con": [false, true, false, true],
				"name": "Sudut Timur Laut", "sub": "Koban Polisi & Halte Bus", "tag": "NE-2", "icon": "👮 🚏 🚨",
				"game": "PATROLI MONSTER 1", "cur": false
			},
			
			# ROW 1 (Y: 800..1600 px)
			{
				"col": 0, "row": 1, "road": "CORNER_SE", "con": [false, true, true, false],
				"name": "Gang Hunian Tenang", "sub": "Perumahan Warga & Sumur", "tag": "NW-3", "icon": "🏡 🌸 🚲",
				"game": "ITEM: SISA ORGANIK", "cur": false
			},
			{
				"col": 1, "row": 1, "road": "4WAY", "con": [true, true, true, true],
				"name": "Persimpangan Sentral", "sub": "Hub Persilangan Utama", "tag": "NW-4", "icon": "🗼 🧭 🚦",
				"game": "TRANSISI / PATROLI MONSTER", "cur": false
			},
			{
				"col": 2, "row": 1, "road": "T_WEST", "con": [true, true, false, true],
				"name": "Gang Belakang Roji", "sub": "Pasar Malam & Yakitori", "tag": "NE-3", "icon": "🏮 🍢 📦",
				"game": "COMBAT: KALENG ROJI", "cur": false
			},
			{
				"col": 3, "row": 1, "road": "V", "con": [true, true, false, false],
				"name": "Koridor Timur", "sub": "Gudang Komersial & Cargo", "tag": "NE-4", "icon": "🏢 🚛 📦",
				"game": "ITEM: BATERAI / B3", "cur": false
			},

			# ROW 2 (Y: 1600..2400 px)
			{
				"col": 0, "row": 2, "road": "V", "con": [true, true, false, false],
				"name": "Avenue Kuil Shinto", "sub": "Sakura, Torii & Lampion", "tag": "SW-1", "icon": "⛩️ 🌸 🏮",
				"game": "REST ZONE / HEALING", "cur": false
			},
			{
				"col": 1, "row": 2, "road": "T_EAST", "con": [true, true, true, false],
				"name": "Simpang Pemilahan", "sub": "Pusat Daur Ulang Lingkungan", "tag": "SW-2", "icon": "♻️ 📦 🚯",
				"game": "♻️ STASIUN PEMILAHAN UTAMA", "cur": false
			},
			{
				"col": 2, "row": 2, "road": "4WAY", "con": [true, true, true, true],
				"name": "Plaza Hiroba", "sub": "Lapangan Festival Kota", "tag": "SE-1", "icon": "🎪 🎏 💥",
				"game": "⚔️ MINI-BOSS: TRASH GOBBLER", "cur": false
			},
			{
				"col": 3, "row": 2, "road": "T_WEST", "con": [true, true, false, true],
				"name": "Koridor Industri", "sub": "Akses Fasilitas Pengolahan", "tag": "SE-2", "icon": "🏭 🚚 ⚙️",
				"game": "COMBAT: MONSTER PLASTIK", "cur": false
			},

			# ROW 3 (Y: 2400..3200 px)
			{
				"col": 0, "row": 3, "road": "CORNER_NE", "con": [true, false, true, false],
				"name": "Sudut Barat Daya", "sub": "Taman Danau & Paviliun", "tag": "SW-3", "icon": "🌳 🦆 🪑",
				"game": "AREA SANTAI & NPC QUEST", "cur": false
			},
			{
				"col": 1, "row": 3, "road": "T_NORTH", "con": [true, false, true, true],
				"name": "Gerbang Selatan", "sub": "Depo Logistik & Sanitasi", "tag": "SW-4", "icon": "🚛 ♻️ 🚧",
				"game": "DROP-POINT CADANGAN", "cur": false
			},
			{
				"col": 2, "row": 3, "road": "T_NORTH", "con": [true, false, true, true],
				"name": "Avenue Selatan", "sub": "Perbatasan Industri & Rel", "tag": "SE-3", "icon": "🏗️ 🚧 📦",
				"game": "ITEM: LIMBAH CAMPURAN", "cur": false
			},
			{
				"col": 3, "row": 3, "road": "CORNER_NW", "con": [true, false, false, true],
				"name": "Sudut Tenggara", "sub": "Depot Kompaksi Akhir", "tag": "SE-4", "icon": "☠️ 🥊 👑",
				"game": "💀 FINAL BOSS: TRASH TITAN", "cur": false
			}
		]

		# Render Cells
		for cell in cells:
			var cx = ox + cell["col"] * cs
			var cy = oy + cell["row"] * cs
			
			# Cell Lot Base
			draw_rect(Rect2(cx, cy, cs, cs), Color("#0f172a"))
			draw_rect(Rect2(cx, cy, cs, cs), Color("#1e293b"), false, 1.0)
			
			if cell["cur"]:
				draw_rect(Rect2(cx + 2, cy + 2, cs - 4, cs - 4), Color(0.96, 0.75, 0.2, 0.12))
				draw_rect(Rect2(cx + 2, cy + 2, cs - 4, cs - 4), Color("#f59e0b"), false, 1.5)
			
			# Road Drawing
			var rx = cx + (cs - rw) * 0.5
			var ry = cy + (cs - rw) * 0.5
			var road_col = Color("#293548")
			var green_curb = Color("#10b981")
			
			var n = cell["con"][0]
			var s = cell["con"][1]
			var e = cell["con"][2]
			var w = cell["con"][3]
			
			# Draw center intersection block if connecting multiple directions
			draw_rect(Rect2(rx, ry, rw, rw), road_col)
			
			# Extend arms
			if n:
				draw_rect(Rect2(rx, cy, rw, ry - cy), road_col)
				draw_line(Vector2(rx, cy), Vector2(rx, ry), green_curb, 2.5)
				draw_line(Vector2(rx + rw, cy), Vector2(rx + rw, ry), green_curb, 2.5)
				draw_dashed_line(Vector2(rx + rw * 0.5, cy), Vector2(rx + rw * 0.5, ry), Color("#ffffff"), 2.0, 7.0)
			if s:
				draw_rect(Rect2(rx, ry + rw, rw, cy + cs - (ry + rw)), road_col)
				draw_line(Vector2(rx, ry + rw), Vector2(rx, cy + cs), green_curb, 2.5)
				draw_line(Vector2(rx + rw, ry + rw), Vector2(rx + rw, cy + cs), green_curb, 2.5)
				draw_dashed_line(Vector2(rx + rw * 0.5, ry + rw), Vector2(rx + rw * 0.5, cy + cs), Color("#ffffff"), 2.0, 7.0)
			if e:
				draw_rect(Rect2(rx + rw, ry, cx + cs - (rx + rw), rw), road_col)
				draw_line(Vector2(rx + rw, ry), Vector2(cx + cs, ry), green_curb, 2.5)
				draw_line(Vector2(rx + rw, ry + rw), Vector2(cx + cs, ry + rw), green_curb, 2.5)
				draw_dashed_line(Vector2(rx + rw, ry + rw * 0.5), Vector2(cx + cs, ry + rw * 0.5), Color("#ffffff"), 2.0, 7.0)
			if w:
				draw_rect(Rect2(cx, ry, rx - cx, rw), road_col)
				draw_line(Vector2(cx, ry), Vector2(rx, ry), green_curb, 2.5)
				draw_line(Vector2(cx, ry + rw), Vector2(rx, ry + rw), green_curb, 2.5)
				draw_dashed_line(Vector2(cx, ry + rw * 0.5), Vector2(rx, ry + rw * 0.5), Color("#ffffff"), 2.0, 7.0)
				
			# If arm is closed, draw boundary curb
			if not n:
				draw_line(Vector2(rx, ry), Vector2(rx + rw, ry), green_curb, 2.5)
			if not s:
				draw_line(Vector2(rx, ry + rw), Vector2(rx + rw, ry + rw), green_curb, 2.5)
			if not e:
				draw_line(Vector2(rx + rw, ry), Vector2(rx + rw, ry + rw), green_curb, 2.5)
			if not w:
				draw_line(Vector2(rx, ry), Vector2(rx, ry + rw), green_curb, 2.5)
				
			# Intentional Cul-de-sac / Gate indicator
			if cell["road"] == "CULDESAC_E":
				# Draw residential wooden gate at west side
				draw_line(Vector2(rx, ry), Vector2(rx, ry + rw), Color("#f59e0b"), 4.0)
				draw_string(font, Vector2(cx + 12, ry + rw * 0.5 + 4), "BARIKADE", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#f59e0b"))

			# Center intersection dot for 4way
			if n and s and e and w:
				draw_circle(Vector2(cx + cs * 0.5, cy + cs * 0.5), 6.0, Color("#64748b"))

			# Semi-transparent text info card
			draw_rect(Rect2(cx + 6, cy + 6, cs - 12, 68), Color(0.06, 0.09, 0.16, 0.90))
			draw_rect(Rect2(cx + 6, cy + 6, cs - 12, 68), Color("#1e293b"), false, 1.0)
			
			# Badge
			var badge_bg = Color("#0284c7")
			if cell["cur"]:
				badge_bg = Color("#b45309")
			elif "FINAL BOSS" in cell["game"]:
				badge_bg = Color("#991b1b")
			elif "MINI-BOSS" in cell["game"]:
				badge_bg = Color("#dc2626")
			elif "PEMILAHAN UTAMA" in cell["game"]:
				badge_bg = Color("#059669")
				
			draw_rect(Rect2(cx + 10, cy + 10, 85, 18), badge_bg)
			draw_string(font, Vector2(cx + 14, cy + 23), "(" + str(cell["col"]) + "," + str(cell["row"]) + ") " + cell["tag"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#ffffff"))
			
			if cell["cur"]:
				draw_rect(Rect2(cx + 100, cy + 10, 80, 18), Color(0.96, 0.75, 0.2, 0.2))
				draw_rect(Rect2(cx + 100, cy + 10, 80, 18), Color("#f59e0b"), false, 1.0)
				draw_string(font, Vector2(cx + 104, cy + 23), "PROTOTYPE", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#fbbf24"))

			# Cell Names
			draw_string(font, Vector2(cx + 10, cy + 42), cell["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#f8fafc"))
			draw_string(font, Vector2(cx + 10, cy + 56), cell["sub"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#94a3b8"))
			draw_string(font, Vector2(cx + 10, cy + 70), cell["icon"], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffffff"))

			# Gameplay Role Banner (Bottom)
			var game_col = Color("#334155")
			if "TITIK AWAL" in cell["game"]:
				game_col = Color("#15803d") # Emerald Green
			elif "PEMILAHAN UTAMA" in cell["game"]:
				game_col = Color("#047857") # Deep Green
			elif "FINAL BOSS" in cell["game"]:
				game_col = Color("#881337") # Deep Rose / Boss
			elif "MINI-BOSS" in cell["game"]:
				game_col = Color("#b91c1c") # Red
			elif "COMBAT" in cell["game"] or "MONSTER" in cell["game"]:
				game_col = Color("#b45309") # Amber
			elif "REST" in cell["game"] or "QUEST" in cell["game"]:
				game_col = Color("#6d28d9") # Purple
			elif "ITEM" in cell["game"]:
				game_col = Color("#0369a1") # Blue

			draw_rect(Rect2(cx + 6, cy + cs - 26, cs - 12, 20), game_col, true)
			draw_string(font, Vector2(cx + 10, cy + cs - 12), cell["game"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#ffffff"))

		# District Outer Border
		draw_rect(Rect2(ox, oy, cs * 4, cs * 4), Color("#0ea5e9"), false, 2.5)

		# OVERLAY: Visual Narrative Exploration Trajectory Flow
		# Flow 1: Spawn -> Konbini -> Shotengai -> Roji (Cyan glow path)
		var flow_points_1 = [
			Vector2(ox + 0.5 * cs, oy + 0.5 * cs),
			Vector2(ox + 1.5 * cs, oy + 0.5 * cs),
			Vector2(ox + 2.5 * cs, oy + 0.5 * cs),
			Vector2(ox + 2.5 * cs, oy + 1.5 * cs)
		]
		for i in range(flow_points_1.size() - 1):
			draw_line(flow_points_1[i], flow_points_1[i+1], Color(0.2, 0.8, 1.0, 0.4), 6.0)
			draw_line(flow_points_1[i], flow_points_1[i+1], Color("#38bdf8"), 2.0)
			draw_circle(flow_points_1[i], 6.0, Color("#38bdf8"))
		
		# Flow 2: Roji -> Central Crossing -> Pusat Pemilahan (Emerald glow path)
		var flow_points_2 = [
			Vector2(ox + 2.5 * cs, oy + 1.5 * cs),
			Vector2(ox + 1.5 * cs, oy + 1.5 * cs),
			Vector2(ox + 1.5 * cs, oy + 2.5 * cs)
		]
		for i in range(flow_points_2.size() - 1):
			draw_line(flow_points_2[i], flow_points_2[i+1], Color(0.1, 0.9, 0.5, 0.4), 6.0)
			draw_line(flow_points_2[i], flow_points_2[i+1], Color("#10b981"), 2.0)
			draw_circle(flow_points_2[i], 6.0, Color("#10b981"))
			
		# Flow 3: Pemilahan -> Plaza Hiroba (Mini-Boss) -> Koridor Industri -> Final Boss (Ruby glow path)
		var flow_points_3 = [
			Vector2(ox + 1.5 * cs, oy + 2.5 * cs),
			Vector2(ox + 2.5 * cs, oy + 2.5 * cs),
			Vector2(ox + 3.5 * cs, oy + 2.5 * cs),
			Vector2(ox + 3.5 * cs, oy + 3.5 * cs)
		]
		for i in range(flow_points_3.size() - 1):
			draw_line(flow_points_3[i], flow_points_3[i+1], Color(1.0, 0.2, 0.3, 0.4), 6.0)
			draw_line(flow_points_3[i], flow_points_3[i+1], Color("#ef4444"), 2.0)
			draw_circle(flow_points_3[i], 6.0, Color("#ef4444"))
		draw_circle(flow_points_3[3], 9.0, Color("#ef4444"))

		# Flow Indicator Markers on Nodes
		draw_string(font, Vector2(ox + 0.5 * cs - 14, oy + 0.5 * cs - 12), "①", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#38bdf8"))
		draw_string(font, Vector2(ox + 2.5 * cs - 14, oy + 1.5 * cs - 12), "②", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#38bdf8"))
		draw_string(font, Vector2(ox + 1.5 * cs - 14, oy + 2.5 * cs - 12), "③", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#10b981"))
		draw_string(font, Vector2(ox + 2.5 * cs - 14, oy + 2.5 * cs - 12), "④", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f43f5e"))
		draw_string(font, Vector2(ox + 3.5 * cs - 14, oy + 3.5 * cs - 12), "⑤", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#dc2626"))

		# Sidebar Legend & Project Specs (Right Side: X = 1170..1880)
		var lx = 1170.0
		var ly = 110.0
		var lw = 710.0
		var lh = cs * 4
		draw_rect(Rect2(lx, ly, lw, lh), Color("#111827"))
		draw_rect(Rect2(lx, ly, lw, lh), Color("#374151"), false, 1.5)
		
		# Legend Header
		draw_rect(Rect2(lx, ly, lw, 38), Color("#0f172a"))
		draw_string(font, Vector2(lx + 20, ly + 25), "📋 SPESIFIKASI TOPOLOGI & PROGRESSI EKSPLORASI", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#f8fafc"))
		
		# 4 Key Landmark Highlights
		var wy = ly + 56
		draw_rect(Rect2(lx + 20, wy, 24, 24), Color("#15803d"))
		draw_string(font, Vector2(lx + 52, wy + 16), "① TITIK AWAL / SPAWN PEMAIN: (0,0) Avenue Residensial", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#86efac"))
		draw_string(font, Vector2(lx + 52, wy + 32), "Pemain memulai dari lingkungan hunian tenang (Machiya & Shokudo).", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94a3b8"))

		wy += 48
		draw_rect(Rect2(lx + 20, wy, 24, 24), Color("#0284c7"))
		draw_string(font, Vector2(lx + 52, wy + 16), "② KORIDOR KOMERSIAL & ROJI: (1,0) -> (2,0) -> (2,1)", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#7dd3fc"))
		draw_string(font, Vector2(lx + 52, wy + 32), "Eksplorasi Shotengai, kumpul kardus/kaleng, pertempuran patroli.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94a3b8"))

		wy += 48
		draw_rect(Rect2(lx + 20, wy, 24, 24), Color("#059669"))
		draw_string(font, Vector2(lx + 52, wy + 16), "③ PUSAT PEMILAHAN UTAMA: (1,2) Simpang Pemilahan", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#6ee7b7"))
		draw_string(font, Vector2(lx + 52, wy + 32), "Hub deposit daur ulang, konversi skor, upgrade & pengosongan muatan.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94a3b8"))

		wy += 48
		draw_rect(Rect2(lx + 20, wy, 24, 24), Color("#f43f5e"))
		draw_string(font, Vector2(lx + 52, wy + 16), "④ MINI-BOSS ARENA: (2,2) Plaza Terbuka Hiroba", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fda4af"))
		draw_string(font, Vector2(lx + 52, wy + 32), "Pertarungan melawan Trash Gobbler di lapangan terbuka festival.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94a3b8"))

		wy += 48
		draw_rect(Rect2(lx + 20, wy, 24, 24), Color("#dc2626"))
		draw_string(font, Vector2(lx + 52, wy + 16), "⑤ FINAL BOSS ARENA: (3,3) Depot Kompaksi Akhir", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fca5a5"))
		draw_string(font, Vector2(lx + 52, wy + 32), "Pertarungan puncak melawan TRASH TITAN di hanggar kompaksi limbah.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94a3b8"))

		# Divider
		wy += 44
		draw_line(Vector2(lx + 20, wy), Vector2(lx + lw - 20, wy), Color("#374151"), 1.0)
		
		# Connectivity Specs
		wy += 20
		draw_string(font, Vector2(lx + 20, wy), "🔍 AUDIT KONEKTIVITAS & SAMBUNGAN 16 BLOK:", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#38bdf8"))
		wy += 18
		draw_string(font, Vector2(lx + 20, wy), "• Semua 24 sambungan antar-blok internal terverifikasi MATEMATIS (100% Cocok).", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#cbd5e1"))
		wy += 16
		draw_string(font, Vector2(lx + 20, wy), "• Tidak ada jalan buntu tidak disengaja. Simpang T & tikungan presisi pada tetangga.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#cbd5e1"))
		wy += 16
		draw_string(font, Vector2(lx + 20, wy), "• Jalan buntu terencana (Cul-de-sac): Barat (0,0) berpintu gerbang hunian kayu.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#cbd5e1"))
		wy += 16
		draw_string(font, Vector2(lx + 20, wy), "• Loop Sekunder Warga: Akses Kuil (0,2) & Taman (0,3) terhubung ke Pemilahan (1,2).", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#cbd5e1"))

		# Divider
		wy += 22
		draw_line(Vector2(lx + 20, wy), Vector2(lx + lw - 20, wy), Color("#374151"), 1.0)

		# Initial Implementation Plan
		wy += 20
		draw_string(font, Vector2(lx + 20, wy), "🧱 TAHAP IMPLEMENTASI AWAL (PROTOTYPE + 1 TETANGGA):", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#38bdf8"))
		wy += 18
		draw_string(font, Vector2(lx + 20, wy), "• Area Awal Terpasang: Blok (0,0) Avenue Residensial & Blok (1,0) Simpang Konbini", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#cbd5e1"))
		wy += 16
		draw_string(font, Vector2(lx + 20, wy), "• 1 Blok Sambungan Baru: Blok (1,1) Persimpangan Sentral Hub (Selatan Konbini)", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#fbbf24"))
		wy += 16
		draw_string(font, Vector2(lx + 20, wy), "• Menguji sambungan vertikal aspal (Y=800), crossing Y-sort & pergerakan kamera.", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#cbd5e1"))

		# Compass Rose
		var comp_x = lx + lw - 65.0
		var comp_y = ly + lh - 65.0
		draw_circle(Vector2(comp_x, comp_y), 32.0, Color("#0f172a"))
		draw_circle(Vector2(comp_x, comp_y), 32.0, Color("#38bdf8"), false, 1.5)
		draw_line(Vector2(comp_x, comp_y - 26), Vector2(comp_x, comp_y + 26), Color("#38bdf8"), 2.0)
		draw_line(Vector2(comp_x - 26, comp_y), Vector2(comp_x + 26, comp_y), Color("#38bdf8"), 2.0)
		draw_string(font, Vector2(comp_x - 5, comp_y - 30), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ef4444"))
		draw_string(font, Vector2(comp_x - 4, comp_y + 40), "S", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94a3b8"))
		draw_string(font, Vector2(comp_x + 32, comp_y + 4), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94a3b8"))
		draw_string(font, Vector2(comp_x - 42, comp_y + 4), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94a3b8"))
