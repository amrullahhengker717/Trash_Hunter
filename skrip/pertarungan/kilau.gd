extends Node2D

const Emblem := preload("res://skrip/pertarungan/emblem.gd")
const NAGA := preload("res://aset/gambar/emblem/naga_bara.svg")
const SARUNG := preload("res://aset/gambar/monster/sarung_ring.svg")
var meteor := -1.0
var beku := false
var usia := 0.0
var pusat := Vector2.ZERO
var musuh := Vector2.ZERO
var isi := -1.0
var lawan := -1.0
var warna := Color.WHITE
var persiapan := 0.0
var petinju: AnimatedSprite2D
var jubah := ColorRect.new()
var bahan := ShaderMaterial.new()
var nyala := 0.0
var ledakan: Array[Dictionary] = []

func pasang(pemain: AnimatedSprite2D) -> void:
	bahan.shader = preload("res://skrip/pertarungan/nyala.gdshader")
	jubah.material = bahan
	jubah.mouse_filter = Control.MOUSE_FILTER_IGNORE

	jubah.visible = false
	petinju = pemain
	var ring := pemain.get_parent()
	ring.add_child(jubah)
	ring.move_child(jubah,0)
	jubah.scale = pemain.scale

func padam() -> void:
	persiapan = 0
	nyala = 0
	jubah.hide()
	ledakan.clear()
	queue_redraw()

func pancar(pos: Vector2, c: Color, tipe := -1, besar := 1.0, asal := Vector2.ZERO) -> void:
	ledakan.append({"p":pos,"asal":asal,"c":c,"jenis":tipe,"skala":besar,"t":0.0,
		"lama":.34 if tipe<0 or tipe==1 else .74})

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	usia += dt
	var sasaran := 0.0 if isi < 0 else .36+.64*isi
	nyala = lerpf(nyala,sasaran,1.0-exp(-dt*17.0))
	jubah.visible = nyala > .035
	if jubah.visible:
		var tinggi := 372+179*nyala+23*persiapan
		jubah.size = Vector2(380+116*nyala,tinggi)
		jubah.position = petinju.position+Vector2(-jubah.size.x*.5,-253-tinggi)*jubah.scale
		jubah.modulate.a = minf(1.0,nyala*1.75)
		bahan.set_shader_parameter("fase",usia)
		bahan.set_shader_parameter("daya",nyala)
		bahan.set_shader_parameter("bara",warna)
	for i in range(ledakan.size()-1,-1,-1):
		ledakan[i].t += dt/ledakan[i].lama
		if ledakan[i].t >= 1:
			ledakan.remove_at(i)
	queue_redraw()

func garis(a: Vector2,b: Vector2,c: Color,w: float) -> void:
	draw_line(a,b,Color(c,c.a*.17),w*4,true)
	draw_line(a,b,c,w*1.7,true)
	draw_line(a,b,Color(Color.WHITE,c.a),w*.62,true)

func serpih(pos: Vector2, arah: Vector2, r: float, w: float, c: Color) -> void:
	# Ketika meredup, serpihan yang lebih kecil dari satu piksel tidak perlu ditriangulasi.
	if r < 1.0 or w < .5 or c.a < .02:
		return
	var sisi := arah.orthogonal()*w
	draw_colored_polygon(PackedVector2Array([pos-arah*r*.4,pos+sisi,pos+arah*r,pos-sisi]),c)

func aura(p: Vector2,tenaga: float,c: Color) -> void:
	for i in 34:
		var t := fposmod(usia*(.93+.31*sin(i*49))+i*.618,1.0)
		var s := -1.0 if i%2==0 else 1.0
		var x := s*(78+sin(i*13.0)*43+tenaga*35+sin(i+7*t)*17-51*t*t)
		var q := p+Vector2(x,215-t*(300+tenaga*160))
		var v := Vector2(s*(.28*sin(i-5*t)-.12),-1)
		var a := sin(t*PI)*minf(1.0,.3+tenaga)
		if i%3==0:
			garis(q,q+v*(10+24*t),Color(c,a*.79),1.5)
		else:
			serpih(q,v,4+8*t,2.6,Color(c.lightened(.4),a))
	# Refleksi api menyapu tepi kiri dan kanan sarung.
	for s in [-1,1]:
		for j in 4:
			var t := fposmod(usia*1.65+j*.25,1.0)
			var q := p+Vector2(s*(90+15*cos(t*6+j)),136-206*t)
			var v := Vector2(s*.22*cos(t*7),-1)
			serpih(q,v,28+12*tenaga,5,Color(c,sin(PI*t)*.72))
			serpih(q,v,21,2,Color(Color.WHITE,sin(PI*t)*.9))

func naga(p: Vector2,a: Vector2,t: float,c: Color) -> void:
	var ujung := a+Vector2(0,147)
	for i in range(1,24):
		var z := i/23.0
		var q := (a+Vector2(0,147)).lerp(p,z)+Vector2(62*sin(z*TAU+t*2),-83*sin(PI*z))
		draw_line(ujung,q,Color("e84024",c.a*.52),z*67,true)
		draw_line(ujung,q,Color("ffe374",c.a),z*24,true)
		if i%2==0:
			serpih(q,Vector2(-.8,-.6),46*z,17*z,c)
		ujung=q
	var arah := Vector2(-6+85*t,-152*t)
	draw_set_transform(p+arah,-.65+t*.28,Vector2.ONE*(.80+t*.48))
	draw_texture_rect(NAGA,Rect2(-230,-102,320,205),false,Color(Color.WHITE,c.a))
	draw_set_transform(Vector2.ZERO)

func jatuh(t: float) -> void:
	var awal := Vector2(musuh.x+117,-173)
	var titik := awal.lerp(musuh-Vector2(0,87),t*t)
	var arah := (awal-titik+Vector2(1,-4)).normalized()
	for j in 27:
		var u := j/26.0
		var sisi := arah.orthogonal()*u*126-63*arah.orthogonal()
		var panjang := 135+115*absf(sin(j*2.41+usia*18))
		serpih(titik+sisi,arah,panjang,25,Color("fa3655",.64))
		serpih(titik+sisi,arah,panjang*.75,14,Color("ffbb24"))
		serpih(titik+sisi,arah,panjang*.53,8,Color("fff7b7"))
	draw_set_transform(titik,PI+.27,Vector2.ONE*(.59+t*.44))
	draw_texture_rect(SARUNG,Rect2(-120,-130,240,260),false)
	draw_set_transform(Vector2.ZERO)

func kristal() -> void:
	for i in 9:
		var p := musuh+Vector2((i-4)*33,159)
		var v := Vector2.from_angle(-PI/2+(i-4)*.11)
		var h := 152+77*sin(4*i)+15*cos(usia*6+i)
		serpih(p,v,h,36,Color("6ae7ff",.66))
		serpih(p+v*25,v,h*.78,14,Color("ecffff",.79))
	for i in 17:
		var p := musuh+Vector2(136*cos(i*2.4),-89+fposmod(usia*59+i*38,230))
		serpih(p,Vector2.UP,14,4,Color.WHITE)

func _draw() -> void:
	if meteor >= 0: jatuh(meteor)
	if beku: kristal()
	if persiapan>0:
		var layar := get_viewport_rect().size
		draw_rect(Rect2(Vector2.ZERO,layar),Color("091333",persiapan*.19))
		for i in 36:
			var v := Vector2.from_angle(i*2.4)
			var p := layar*.5+v*Vector2(layar.x*.59,layar.y*.74)
			serpih(p,-v,80+120*persiapan,3+5*persiapan,Color(warna,persiapan*.78))
	if nyala > .05: aura(pusat,nyala,warna)
	if lawan >= 0: aura(musuh,lawan,Color("ff5d47"))
	for e in ledakan:
		var t: float = e.t
		var p: Vector2 = e.p
		var c := Color(e.c,1.0-t*t)
		var r: float = e.skala*(1.0-pow(1.0-t,3))*128
		if e.jenis == Emblem.METEOR:
			for j in 22:
				var v := Vector2.from_angle(-PI*j/21)
				serpih(p+v*r*.8,v,87*(1.-t),18,Color("ffb535",1.-t))
			draw_set_transform(p+Vector2(0,-84-22*t),PI+.27,Vector2.ONE*(1.-t*.34))
			draw_texture_rect(SARUNG,Rect2(-120,-130,240,260),false,Color(Color.WHITE,1.-t*t))
			draw_set_transform(Vector2.ZERO)
		elif e.jenis == 0:
			naga(p,e.asal,t,c)
		elif e.jenis == 1:
			garis(e.asal,p,c,9*(1-t))
			serpih(p,Vector2.UP,102*(1-t),11,c)
		elif e.jenis == 2:
			for j in 3:
				var a := p
				for i in range(1,11):
					var b := p+Vector2(43*sin(i*14+j*7+floor(t*12))+i*(j-1)*17,-i*39)
					garis(a,b,c,5*(1-t)+1)
					a=b
		elif e.jenis == 3:
			for i in 9:
				var b := p+Vector2((i-4)*35,125)
				var v := Vector2.from_angle(-PI/2+(i-4)*.14)
				var h := (90+50*sin(i*4))*(1-t*t)
				serpih(b,v,h,26,c)
				serpih(b+v*16,v,h*.71,9,Color(Color.WHITE,c.a))
		elif e.jenis == 4:
			for i in 6:
				draw_set_transform(p+Vector2(0,126-i*39-85*t),-.14,Vector2(1,.32))
				var mulai := t*12+i*2
				draw_arc(Vector2.ZERO,68+i*24,mulai,mulai+4,36,c,14,true)
				draw_arc(Vector2.ZERO,75+i*24,mulai,mulai+3,36,Color(Color.WHITE,c.a),5,true)
			draw_set_transform(Vector2.ZERO)
		var alfa := clampf(1-t*1.6,0,1)
		for j in 10:
			var arah := Vector2.from_angle(j*2.40)
			var kilat := p+arah*(r*.52)
			serpih(kilat,arah,(48+40*sin(17*j))*alfa,11*alfa,Color(c,alfa*.87))
			serpih(kilat,arah,52*alfa,4*alfa,Color(Color.WHITE,alfa))
		draw_circle(p,47*alfa,Color("fff6c6",alfa*.8))
		for i in 19:
			var v := Vector2.from_angle(i*2.4)
			var q := p+v*r*(.57+.54*absf(sin(i*37)))
			serpih(q,v,(16+44*alfa)*e.skala,2+5*alfa,Color(c,c.a*(1-t)))
			if i%3==0:
				serpih(q,v,31*alfa,3,Color(Color.WHITE,alfa))
