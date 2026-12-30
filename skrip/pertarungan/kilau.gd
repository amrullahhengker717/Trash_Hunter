extends Node2D

const Emblem := preload("res://skrip/pertarungan/emblem.gd")
const NAGA := preload("res://aset/gambar/emblem/naga_bara.svg")
const SARUNG := preload("res://aset/gambar/monster/sarung_ring.svg")
var pijar := GradientTexture2D.new()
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
	pijar.fill = GradientTexture2D.FILL_RADIAL
	pijar.fill_from = Vector2(.5,.5)
	pijar.fill_to = Vector2(1.,.5)
	pijar.width = 128
	pijar.height = 128
	var gradasi := Gradient.new()
	gradasi.offsets = PackedFloat32Array([0.,.25,.56,1.])
	gradasi.colors = PackedColorArray([Color.WHITE,Color(Color.WHITE,.68),Color(Color.WHITE,.2),Color(Color.WHITE,0.)])
	pijar.gradient = gradasi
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

func pancar(pos: Vector2, c: Color, tipe := -1, besar := 1.0, asal := Vector2.ZERO, sisi := 1., gaya := "") -> void:
	ledakan.append({"p":pos,"asal":asal,"c":c,"jenis":tipe,"skala":besar,"t":0.0,
		"sisi":sisi, "gaya":gaya,
		"lama":.33 if tipe<0 else (.94 if tipe==Emblem.NAGA else (.38 if tipe==Emblem.PISTOL else .72))})

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	usia += dt
	var sasaran := 0.0 if isi < 0 else .36+.64*isi
	nyala = lerpf(nyala,sasaran,1.0-exp(-dt*17.0))
	jubah.visible = nyala > .035
	if jubah.visible:
		var tinggi := 372+179*nyala+23*persiapan
		jubah.scale = petinju.scale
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

func cahaya(p: Vector2, r: float, c: Color) -> void:
	draw_texture_rect(pijar,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,c)

# Bagi lintasan lengkung menjadi potongan yang mengecil ke arah ekor.
func jejak(jalur: PackedVector2Array, lebar: float, c: Color) -> void:
	for i in range(1,jalur.size()):
		var u := float(i)/(jalur.size()-1)
		draw_line(jalur[i-1],jalur[i],Color(c,c.a*sqrt(u)),maxf(.7,lebar*u),true)

func naga(p: Vector2,t: float,s: float) -> void:
	var a := 1.-smoothstep(.58,1.,t)
	var buka := smoothstep(0.,.36,t)
	var kepala := p+Vector2(s*(19.+134.*buka+51.*t),-15.-65.*buka-100.*t*t)
	var api := Color("ff3d14",a)
	cahaya(kepala,222.,Color(api,a*.68))
	var jalur := PackedVector2Array()
	var perut := PackedVector2Array()
	var surai := PackedVector2Array()
	for i in 27:
		var u := i/26.
		var x := -184.*(1.-u)+61.*sin(TAU*u-3.*t)*(1.-u)
		var q := kepala+Vector2(s*x, (1.-u)*(310.+71.*sin(6.*u+4.*t)))
		jalur.append(q)
		perut.append(q+Vector2(s*17.*u,14.*u))
		surai.append(q-Vector2(s*25.*u,9.*u))
		if i%2==1:
			var v := Vector2(-s,.32+.4*cos(t*15.+i)).normalized()
			serpih(q,v,(54.+32.*sin(i*12.+t*11.))*u,33.*u,api)
			serpih(q,v,(43.+23.*sin(i*12.+t*11.))*u,15.*u,Color("ffdf36",a))
	jejak(jalur,94.,Color("f7330e",a*.5))
	jejak(jalur,65.,Color("ff7614",a))
	jejak(surai,11.,Color("ffe745",a))
	jejak(perut,26.,Color("fff4a3",a))
	jejak(perut,7.,Color("fffdea",a))
	var k := .42+.58*buka+.12*t
	draw_set_transform(kepala,s*(-.95+.48*buka-.21*t),Vector2(k*s,k))
	draw_texture_rect(NAGA,Rect2(-214,-109,323,224),false,Color(Color.WHITE,a))
	draw_set_transform(Vector2.ZERO)
	for i in 19:
		var u := fposmod(i*.62+t,1.)
		var q := p+Vector2(179.*sin(i*27.+u),188.-u*372.)
		serpih(q,Vector2(s*.36,-1),24.*u,4.,Color("fff1a1",a*sin(PI*u)))

func jatuh(t: float) -> void:
	var awal := Vector2(musuh.x+117,-173)
	var titik := awal.lerp(musuh-Vector2(0,58),t*t)
	var v := (awal-musuh).normalized()
	cahaya(titik,214.,Color("ff6026",.8))
	for i in range(-5,6):
		var q := titik+v.orthogonal()*16.*i
		var panjang := 344.-absf(i)*40.+44.*sin(i*4.+t*19.)
		serpih(q,v,panjang,31.,Color("ff3346",.92))
		serpih(q,v,panjang*.8,21.,Color("ff981d"))
		serpih(q,v,panjang*.56,12.,Color("fff399"))
	sarung_meteor(titik,1.,.68+.33*t)

func sarung_meteor(p: Vector2,a: float,k: float) -> void:
	draw_set_transform(p,PI+.27,Vector2.ONE*k)
	draw_texture_rect(SARUNG,Rect2(-120,-130,240,260),false,Color(Color.WHITE,a))
	draw_set_transform(Vector2.ZERO)

func meteor_pecah(p: Vector2,t: float) -> void:
	var a := 1.-t*t
	var u := 1.-pow(1.-t,3)
	cahaya(p,232.,Color("ff9325",a*.7))
	for i in 18:
		var v := Vector2.from_angle(i*2.4)
		var q: Vector2 = p+v*u*(143.+81.*cos(i*31.))+Vector2.DOWN*t*t*134.
		serpih(q,v,33.*a,18.*a,Color("63213c",a))
		serpih(q-v*4.,v,24.*a,9.*a,Color("ff8822",a))
		serpih(q-v*9.,v,14.*a,4.*a,Color("ffe682",a))
	draw_set_transform(p+Vector2.DOWN*41.,0,Vector2(1.,.28))
	draw_arc(Vector2.ZERO,240.*u,0,TAU,54,Color("ff6f26",a),39.*a+1.,true)
	draw_arc(Vector2.ZERO,240.*u,0,TAU,54,Color("fff391",a),12.*a+1.,true)
	draw_set_transform(Vector2.ZERO)
	sarung_meteor(p-Vector2(0,58.-68.*u),1.-smoothstep(.15,.53,t),1.01-.17*t)

func kristal(p: Vector2,naik: float,a: float) -> void:
	for i in range(-4,5):
		var q := p+Vector2(i*31.,156.-absf(i)*9.)
		var v := Vector2.from_angle(-PI*.5+i*.116)
		var h := (142.+52.*sin(i*4.2)+17.*absf(i))*naik
		var sisi := v.orthogonal()*31.*naik
		var ujung := q+v*h
		var tengah := q+v*h*.71
		if h<3.: continue
		draw_colored_polygon(PackedVector2Array([q-sisi,tengah-sisi,ujung,tengah+sisi,q+sisi]),Color("3285df",a*.86))
		draw_colored_polygon(PackedVector2Array([q-sisi,tengah-sisi,ujung,tengah]),Color("73eeff",a))
		draw_colored_polygon(PackedVector2Array([tengah,ujung,tengah+sisi]),Color("f0ffff",a))
		draw_line(ujung,q,Color("b6ffff",a),2.,true)
	for i in 15:
		var b := p+Vector2(154*cos(i*2.4),168.-fposmod(usia*95.+i*38.,245.))
		serpih(b,Vector2.UP,9.,3.,Color("d5ffff",a))
		serpih(b,Vector2.RIGHT,6.,2.,Color(Color.WHITE,a))

func petir(p: Vector2,t: float) -> void:
	var a := (1.-t*t)*(.87+.13*sin(t*38.))
	cahaya(p,174.,Color("8766ff",a*.72))
	for j in range(-1,2):
		var q := p
		for i in range(1,11):
			var x := sin(i*36.4+j*3.76)*42.+j*i*17.+12.*sin(i*3.+t*17.)
			var b := p+Vector2(x,-i*41.)
			garis(q,b,Color("976aff",a),((8. if j==0 else 3.)*a+1.))
			if i%3==1:
				var r := b+Vector2(54.*signf(x),27.)
				garis(b,r,Color("93deff",a),3.)
				garis(r,r+Vector2(signf(x)*33.,-2),Color("93deff",a),1.)
			q=b

func topan(p: Vector2,t: float) -> void:
	for i in 5:
		var jalur := PackedVector2Array()
		var u := fposmod(t+i*.2,1.)
		for j in 25:
			var v := j/24.
			var sudut := t*11.+i*4.4+v*4.
			var r := (70.+152.*u)
			jalur.append(p+Vector2(r*cos(sudut),206.-u*339.-83.*v+.27*r*sin(sudut)))
		var a := sin(PI*u)*(1.-t*t)
		jejak(jalur,30.,Color("11cbaf",a*.72))
		jejak(jalur,13.,Color("79ffda",a))
		jejak(jalur,4.,Color("f0ffff",a))

func benturan(p: Vector2,t: float,k: float,c: Color,s: float,gaya: String) -> void:
	if t>=1.: return
	var a := (1.-t)*(1.-t)
	var u := 1.-pow(1.-t,3.)
	cahaya(p,159.*k,Color(c,.69*a))
	if gaya=="hook" or gaya=="uppercut":
		var jalur := PackedVector2Array()
		for i in 19:
			var j := 1.-i/18.
			var q := Vector2(-s*j*188.,58.*sin(j*PI)-12.*j)
			if gaya=="uppercut": q=Vector2(-s*71.*sin(PI*j),j*176.)
			jalur.append(p+q+Vector2(s*67.,-29.)*u)
		jejak(jalur,34.*a,Color(c,a*.72))
		jejak(jalur,9.*a,Color(Color.WHITE,a))
	for i in 13:
		var v := Vector2.from_angle(i*2.4)
		var q: Vector2 = p+v*u*k*(71.+36.*sin(i*13.))
		var r := k*a*(71.+35.*cos(i*33.))
		serpih(q,v,r,12.*a,Color(c,a))
		serpih(q,v,r*.69,5.*a,Color("fffde2",a))
		if i%2==1:
			serpih(q+v*u*52.,v,11.*a,5.*a,Color(Color.WHITE,a))
	serpih(p,Vector2.RIGHT,90.*a,8.*a,Color("fff5c6",a))
	serpih(p,Vector2.UP,60.*a,12.*a,Color(Color.WHITE,a))

func _draw() -> void:
	if meteor>=0: jatuh(meteor)
	if beku: kristal(musuh,1.,.86)
	if nyala>.05: aura(pusat,nyala,warna)
	if lawan>=0: aura(musuh,lawan,Color("ff5d47"))
	for e in ledakan:
		var t: float = e.t
		var p: Vector2 = e.p
		var c: Color = e.c
		var a := 1.-t*t
		match e.jenis:
			Emblem.NAGA: naga(p,t,e.sisi)
			Emblem.METEOR: meteor_pecah(p,t)
			Emblem.PETIR: petir(p,t)
			Emblem.TOPAN: topan(p,t)
			Emblem.ES:
				if not beku: kristal(p,smoothstep(0.,.26,t),.86)
			Emblem.PISTOL:
				var asal: Vector2 = e.asal
				var v := (p-asal).normalized()
				garis(asal.lerp(p,t),p+v*79.*t,Color("ffb61d",a),11.*a+.5)
				for j in [-1,1]:
					var q: Vector2 = v.orthogonal()*17.*j
					garis(asal.lerp(p,t)+q,p+q,Color("fff7a5",a),2.)
				draw_set_transform(p,v.angle(),Vector2(.38,1.))
				draw_arc(Vector2.ZERO,24.+62.*t,0,TAU,30,Color("ffdc62",a),7.*a+.5,true)
				draw_set_transform(Vector2.ZERO)
		benturan(p,minf(1.,t*e.lama/.33),e.skala,c,e.sisi,e.gaya)
