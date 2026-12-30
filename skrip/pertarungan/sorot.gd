extends Node2D

const E := preload("res://skrip/pertarungan/emblem.gd")
const FONT := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
const TINTA := Color("20192a")
const KULIT := Color("ffbc87")
const PUTIH := Color("fff9e9")
const SARUNG := preload("res://aset/gambar/monster/sarung_ring.svg")
var penutup := false
var tangan := 1.
var potret := false
var tint := ShaderMaterial.new()
var id := 0
var t := 0.
var c := Color.WHITE

func mulai(pilihan: int) -> void:
	id = pilihan
	penutup = false
	tint.shader = preload("res://skrip/karakter/seragam.gdshader")
	tint.set_shader_parameter("hanya_tekstur",true)
	tint.set_shader_parameter("baju",Color.WHITE)
	tint.set_shader_parameter("warna",GameManager.sarung!="Merah")
	tint.set_shader_parameter("sarung",Color(GameManager.TOKO[GameManager.sarung][3]))
	material = tint
	c = E.WARNA[id]
	show()
	pose(0)

func pose(dt: float) -> void:
	t = dt
	modulate.a = 1.-smoothstep(.82 if penutup else .91,1.,t)
	queue_redraw()

func bentuk(data: Array, cat: Color, tebal := 0.) -> void:
	var pts := PackedVector2Array()
	for i in range(0,data.size(),2):
		pts.append(Vector2(data[i],data[i+1]))
	draw_colored_polygon(pts,cat)
	if tebal>0:
		pts.append(pts[0])
		draw_polyline(pts,TINTA,tebal,true)

func oval(p: Vector2,r: Vector2,cat: Color,garis := 0.) -> void:
	var pts := PackedVector2Array()
	for j in 40:
		pts.append(p+r*Vector2.from_angle(j*TAU/40.))
	draw_colored_polygon(pts,cat)
	if garis>0:
		pts.append(pts[0])
		draw_polyline(pts,TINTA,garis,true)

func seragam() -> void:
	var kain := Color(GameManager.TOKO[GameManager.baju][3])
	bentuk([-190,746,-186,407,-236,339,-239,226,-176,163,-66,125,62,125,182,163,246,234,236,339,188,407,198,746],kain,9)
	bentuk([-181,583,-188,389,-211,328,-179,197,-89,365,-153,326,-97,420,-159,388,-135,457,-161,436],kain.darkened(.21))
	bentuk([-70,123,1,182,65,122,124,162,71,236,0,187,-74,234,-122,163],kain,7)
	bentuk([-31,185,32,185,17,220,44,433,0,485,-45,433,-16,219],Color("c32835"),7)

func wajah(teriak: float) -> void:
	bentuk([-178,14,-211,-48,-171,-47,-216,-109,-144,-100,-173,-151,145,-154,195,-100,164,-97,219,-48,183,-47,164,52],Color("392931"),9)
	for s in [-1,1]:
		oval(Vector2(s*141,58),Vector2(36,43),KULIT,8)
		oval(Vector2(s*149,59),Vector2(15,22),Color("d57c60"))
	var menton := 157.+20*teriak
	bentuk([-145,-46,143,-44,133,70,100,114,41,menton-6,0,menton,-42,menton-6,-108,112,-136,65],KULIT,9)
	bentuk([-133,14,-101,100,-34,menton-12,0,menton-6,49,menton-19,-18,menton-22,-80,91,-96,42],Color("ec906b"))
	bentuk([-131,-41,138,-51,117,12,69,-7,2,30,-62,-8,-108,24],Color("d7805e"))
	for s in [-1,1]:
		var x: float = 64*s
		oval(Vector2(x,43),Vector2(40,37),PUTIH,5)
		oval(Vector2(x-9*s,42),Vector2(21,33),TINTA)
		oval(Vector2(x-9*s,55),Vector2(14,12),Color("6e3c32"))
		oval(Vector2(x-13*s,42),Vector2(13,24),Color("130f1d"))
		draw_circle(Vector2(x-2*s,26),7.,Color.WHITE)
		bentuk([16*s,34,36*s,11,100*s,-6,120*s,1,94*s,8,34*s,36],TINTA)
		bentuk([78*s,84,108*s,74,99*s,84],Color("ba6953"))
	bentuk([-4,70,-13,85,8,85],Color("b76046"))
	bentuk([-48,112,-24,100,23,100,47,110,33,121+teriak*26,-29,121+teriak*26],Color("551427"),6)
	bentuk([-41,111,-22,104,22,104,41,111,27,117,-28,117],PUTIH)
	if teriak>.1:
		oval(Vector2(0,119+18*teriak),Vector2(23,8*teriak),Color("ff6b78"))
	bentuk([-159,44,-171,-29,-198,-64,-139,-62,-166,-116,164,-110,140,-64,182,-73,149,-15,129,35,99,-18,70,-46,24,14,5,-30,-25,6,-63,-40,-104,-8,-117,38,-133,9],Color("382531"),8)
	bentuk([-137,-47,-100,-68,-67,-52,-97,-44,-117,-14],Color("68433b"))

func topi() -> void:
	bentuk([-161,-76,-146,-153,-103,-206,-30,-229,41,-228,113,-196,145,-152,162,-79,84,-95,-5,-97,-88,-92],Color("d3293f"),9)
	bentuk([-81,-96,-78,-176,-52,-208,-5,-224,50,-213,78,-184,84,-94],PUTIH,6)
	bentuk([-42,-100,-39,-145,-22,-158,23,-158,42,-145,44,-98],TINTA)
	bentuk([-36,-104,-35,-124,36,-124,38,-104],Color("c72836"))
	bentuk([-161,-75,-83,-96,3,-102,95,-95,163,-76,125,-50,34,-60,-56,-57,-128,-48],Color("a41d36"),8)
	bentuk([-129,-81,-49,-94,28,-95,120,-83,23,-85],Color("ff8976"))

# Posisi gambar dalam kanvas 1152 x 648. Siku dihitung dari bahu dan
# pangkal sarung supaya lengan tetap tersambung ketika kamera mendekat.
func lengan(bahu: Vector2, p: Vector2, s: float, putar: float, besar: float, k: float) -> void:
	var manset := p+Vector2(0,84*besar).rotated(putar)
	var siku := bahu.lerp(manset,.5)+Vector2(s*41,112)*k
	var garis := PackedVector2Array([siku,manset])
	var kain := Color(GameManager.TOKO[GameManager.baju][3])
	var ruas := siku-bahu
	var panjang := ruas.length()/k
	draw_set_transform(bahu,ruas.angle()-PI*.5,Vector2.ONE*k)
	draw_line(Vector2.ZERO,Vector2.DOWN*panjang,TINTA,99.,true)
	draw_line(Vector2.ZERO,Vector2.DOWN*panjang,KULIT,84.,true)
	var ujung := minf(96.,panjang*.68)
	bentuk([-58,-6,-41,-38,26,-41,57,-17,62,ujung,-60,ujung],kain,7.)
	bentuk([-54,ujung-5,-50,13,0,ujung-19,56,ujung-14,58,ujung-4],kain.darkened(.23))
	draw_set_transform(Vector2.ZERO)
	draw_polyline(garis,TINTA,99*k,true)
	draw_circle(siku,49*k,TINTA)
	draw_polyline(garis,KULIT,84*k,true)
	draw_circle(siku,42*k,KULIT)
	draw_line(siku+Vector2(0,28*k),manset,Color("ce6a4b"),13*k,true)
	draw_set_transform(p,putar,Vector2(-s*besar,besar))
	draw_texture_rect(SARUNG,Rect2(-124,-134,248,268),false)
	draw_set_transform(Vector2.ZERO)

func bintang(p: Vector2, r: float, cat: Color) -> void:
	if r<1.: return
	for i in 4:
		var v := Vector2.from_angle(PI*.5*i)
		var n := v.orthogonal()*r*.12
		draw_colored_polygon(PackedVector2Array([p-n,p+v*r,p+n]),cat)

func kilat(a: Vector2,b: Vector2,benih: int) -> void:
	var titik := PackedVector2Array([a])
	for j in range(1,10):
		titik.append(a.lerp(b,j*.1)+Vector2(30.*sin(j*17+benih+floor(t*18.)),16.*cos(j*22+benih)))
	titik.append(b)
	draw_polyline(titik,Color("8b44ff",.64),18.,true)
	draw_polyline(titik,Color("f0feff"),5.,true)

func latar() -> void:
	var gelap := Color("0a0d21")
	draw_rect(Rect2(-1350,-600,2700,1200),gelap)
	match id:
		E.NAGA:
			for i in 55:
				var x := fposmod(i*53.,1660.)-830.
				var y := 440.-fposmod(i*119.+t*(530.+i*7.),900.)
				var v := Vector2(x*.16,-78.-32.*cos(i))
				var p := Vector2(x,y)
				var a := 16.+14.*cos(i)
				draw_colored_polygon(PackedVector2Array([p,p+v*2.6,p+Vector2(a,15)]),Color(c,.25+.2*sin(i)))
				draw_line(p,p+v*.3,Color("ffdb63"),3.,true)
		E.PISTOL:
			for i in 68:
				var p := Vector2(fposmod(i*137.-t*2000.,2100.)-1300.,i*15.-498.)
				draw_line(p,p+Vector2(432,-50),Color(c,.38+.24*cos(i)),5.+4*sin(i),true)
		E.PETIR:
			for i in 7:
				var a := Vector2.from_angle(TAU*i/7.+.1)
				kilat(a*170.,a*980.,i*41)
		E.ES:
			for i in 26:
				var x := i*65.-819.
				var p := Vector2(x,500.)
				var v := Vector2(-x*.28,-430.-295.*cos(i*17.+t))
				draw_colored_polygon(PackedVector2Array([p-Vector2(125,0),p+v,p+Vector2(88,0)]),Color(c,.16))
				draw_line(p,p+v,Color(c,.56),3.,true)
				bintang(Vector2(x,390.-fposmod(i*237.+174.*t,800.)),6.+5.*cos(i+t*5.),Color.WHITE)
		E.TOPAN:
			draw_set_transform(get_viewport_rect().size*.5,-.33,Vector2(1.,.48)*skala_layar())
			for i in 23:
				var a := t*7.+i*1.71
				draw_arc(Vector2.ZERO,150.+i*36.,a,a+2.7,48,Color(c,.24+.23*cos(i)),4.+i*.6,true)
		E.METEOR:
			for i in 60:
				var p := Vector2(fposmod(i*133.,1700.)-850.,fposmod(91.*i+t*900.,1200.)-720.)
				draw_line(p,p+Vector2(-99,263),Color("ff5539",.31),8.,true)
				draw_line(p,p+Vector2(-40,104),Color("ffe096"),2.,true)
				bintang(p,8.,Color.WHITE)
	draw_set_transform(Vector2.ZERO)

func skala_layar() -> float:
	var layar := get_viewport_rect().size
	return minf(layar.x/1152.,layar.y/648.)

func _draw() -> void:
	if potret:
		seragam()
		wajah(0.)
		topi()
		return
	var layar := get_viewport_rect().size
	var pusat := layar*.5
	var k := skala_layar()
	draw_set_transform(pusat,0,Vector2.ONE*k)
	latar()
	var u := smoothstep(.05,.73,t)
	var teriak := smoothstep(.53,.74,t)
	var posisi := Vector2(0,-18)
	var zoom := .92
	var sudut := 0.
	var tunduk := 0.
	var kiri := Vector2(-215,145)
	var kanan := Vector2(215,145)
	var rot := Vector2(.44,-.44)
	var besar := Vector2.ONE
	var kilau := 0.
	match id:
		E.NAGA:
			if penutup:
				# Justin menurunkan dagu, menyimpan tinju di pinggang, lalu menatap sasaran.
				var naik := smoothstep(.54,.91,t)
				tunduk = 1.-naik
				zoom = 1.14+.29*t
				posisi = Vector2(tangan*(-85.+104.*naik),39.-99.*naik)
				sudut = tangan*(-.24+.31*naik)
				kiri = Vector2(-172,80)
				kanan = Vector2(225,238.-120.*naik)
				if tangan<0:
					kiri = Vector2(-225,238.-120.*naik)
					kanan = Vector2(172,80)
				teriak = naik
			else:
				var rapat := maxf(smoothstep(.03,.22,t)*(1.-smoothstep(.24,.36,t)),smoothstep(.36,.48,t)*(1.-smoothstep(.52,.70,t)))
				kilau = maxf(0.,1.-minf(absf(t-.22),absf(t-.48))*15.)
				kiri = Vector2(-238.+123.*rapat,121.+29.*rapat+89.*teriak)
				kanan = Vector2(-kiri.x,kiri.y)
				rot = Vector2(1,-1)*(.21+.75*rapat)
				zoom = .78+.31*u
				posisi.y -= 22.*teriak
		E.PISTOL:
			var a := maxf(0.,1.-absf(t-.26)/.21)
			var b := smoothstep(.35,.59,t)*(1.-smoothstep(.71,.96,t))
			posisi = Vector2(-207.+69.*a-78.*b,-28.)
			sudut = -.14+.25*a-.05*b
			kiri = Vector2(-184+116*a,87-104*a)
			kanan = Vector2(202+130*b,122-135*b)
			besar = Vector2(.91+.79*a,.89+1.21*b)
			rot = Vector2(.14,-.38)
			teriak = b
		E.PETIR:
			var buka := smoothstep(.39,.61,t)
			zoom = 1.66-.80*buka
			posisi = Vector2(172.-232.*buka,-77.+65.*buka)
			sudut = -.17+.28*buka
			kiri = Vector2(30.-336.*buka,107.-240.*buka)
			kanan = Vector2(-30.+312.*buka,162.+85.*buka)
			rot = Vector2(.99,-1.)*(1.-.73*buka)
			teriak = buka
		E.ES:
			var pisah := smoothstep(.41,.86,t)
			tunduk = .78*(1.-pisah)
			teriak = 0.
			zoom = .98-.29*pisah
			posisi.y = -47.
			kiri = Vector2(-121.-256.*pisah,178.-73.*pisah)
			kanan = Vector2(-kiri.x,kiri.y)
			rot = Vector2(.88,-.88)
		E.TOPAN:
			sudut = -.44+.85*u
			posisi = Vector2(257.-459.*u,55.-103.*u)
			zoom = .73+.33*u
			kiri = Vector2(-245.+135.*sin(PI*u),238.-343.*u)
			kanan = Vector2(248.-164.*sin(PI*u),-127.+355.*u)
			rot = Vector2(.78,-.81)
			besar = Vector2(.72+.68*u,1.48-.77*u)
		E.METEOR:
			var angkat := smoothstep(.21,.66,t)
			zoom = 1.13-.37*angkat
			posisi = Vector2(-66.-115.*angkat,55.+68.*angkat)
			sudut = -.19*angkat
			kanan = Vector2(242.+129.*angkat,127.-380.*angkat)
			kiri = Vector2(-173.,131.)
			rot = Vector2(.22,.14)
			besar.y = 1.+.62*angkat
			teriak = angkat
	var fokus := pusat+posisi*k
	var ukuran := Vector2.ONE*k*zoom
	draw_set_transform(fokus,sudut,ukuran)
	seragam()
	wajah(teriak)
	if tunduk>.01:
		oval(Vector2(0,13),Vector2(129,73),Color(TINTA,.65*tunduk))
	draw_set_transform(fokus+Vector2.DOWN*83.*tunduk*ukuran.y,sudut,ukuran)
	topi()
	draw_set_transform(Vector2.ZERO)
	var a := fokus+kiri*ukuran
	var b := fokus+kanan*ukuran
	lengan(fokus+Vector2(-181,206).rotated(sudut)*ukuran.x,a,-1.,rot.x,ukuran.x*besar.x,ukuran.x)
	lengan(fokus+Vector2(181,206).rotated(sudut)*ukuran.x,b,1.,rot.y,ukuran.x*besar.y,ukuran.x)
	match id:
		E.NAGA:
			if penutup:
				var api := b if tangan>0 else a
				for i in 13:
					var q := api+Vector2(103.*cos(i*8.),112.-fposmod(t*427.+i*55.,261.))*k
					draw_line(q,q+Vector2(-23,55)*k,Color("ff9a19",.74),6.,true)
				bintang(fokus+Vector2(58*tangan,39)*ukuran,54.*sin(PI*teriak),Color("fff3ae"))
			else: bintang((a+b)*.5,kilau*139.,Color("ffec9c"))
		E.PETIR: kilat(a,b,6)
		E.ES:
			var kristal := (a+b)*.5
			var r := 97.*k*smoothstep(.29,.7,t)
			if r>1.:
				var p := PackedVector2Array([kristal-Vector2(0,r),kristal+Vector2(.71*r,0),kristal+Vector2(0,r),kristal-Vector2(.71*r,0)])
				draw_colored_polygon(p,Color("5af4ff",.78))
				p.append(p[0])
				draw_polyline(p,Color.WHITE,4.,true)
				bintang(kristal,r*.83,Color.WHITE)
		E.TOPAN:
			for i in 3:
				draw_set_transform(pusat+Vector2.DOWN*(i*108.+66.)*k,sudut-.28,Vector2(1,.27)*k)
				draw_arc(Vector2.ZERO,428.+i*34.,t*9.+i,t*9.+i+2.2,45,Color("b1fff2"),13.,true)
		E.METEOR:
			for i in 15:
				var v := Vector2.from_angle(TAU*i/15.+t*3.)
				bintang(b+v*145.*k,19.*u,Color("ffde77"))
	draw_set_transform(Vector2.ZERO)
	if penutup: return
	var label: String = E.JURUS[id].to_upper()
	# Saat memberi aba-aba meteor Justin turun ke kiri, sisakan ruang untuk wajah.
	var tinggi := 127.*k if id==E.METEOR else layar.y-63.*k
	draw_set_transform(Vector2(36-230*(1.-smoothstep(0,.18,t)),tinggi),-.066,Vector2.ONE*k)
	var panjang := FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,64).x
	bentuk([-75,-73,panjang+71,-73,panjang+38,25,-75,25],TINTA)
	bentuk([-75,19,panjang+45,19,panjang+20,31,-75,31],c)
	draw_string(FONT,Vector2.ZERO,label,HORIZONTAL_ALIGNMENT_LEFT,-1,64,PUTIH)
