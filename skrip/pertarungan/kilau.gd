extends Node2D

const Emblem := preload("res://skrip/pertarungan/emblem.gd")
const NAGA := preload("res://aset/gambar/emblem/naga_bara.svg")
const SARUNG := preload("res://aset/gambar/emblem/tinju_langit.svg")
const HURUF := preload("res://aset/font/barlow_condensed/BarlowCondensed-BlackItalic.ttf")
var waktu_ko := -1.
var pijar := GradientTexture2D.new()
var lawan_ring: AnimatedSprite2D
var sapuan := -1.
var gaya_sapuan := ""
var arah_sapuan := 1.
var fase := 0.
var sisi_akhir := 1.
var ancang := -1
var retakan := -1.
var beku_sejak := 0.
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
	waktu_ko = -1.
	persiapan = 0
	retakan = -1.
	beku_sejak = 0.
	ancang = -1
	nyala = 0
	jubah.hide()
	ledakan.clear()
	queue_redraw()

func pancar(pos: Vector2, c: Color, tipe := -1, besar := 1.0, asal := Vector2.ZERO, sisi := 1., gaya := "") -> void:
	ledakan.append({"p":pos,"asal":asal,"c":c,"jenis":tipe,"skala":besar,"t":0.0,
		"sisi":sisi, "gaya":gaya,
		"lama":.33 if tipe<0 else (1.13 if tipe==Emblem.NAGA else (.38 if tipe==Emblem.PISTOL else .72))})

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	usia += dt
	if waktu_ko>=0.: waktu_ko += dt
	if beku:
		beku_sejak += dt
	elif retakan>=0.:
		retakan += dt
		if retakan>=.38: retakan = -1.
	else:
		beku_sejak = 0.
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
	# Api terbelah di bahu dan mengerucut di atas kepala.
	for sisi: float in [-1.,1.]:
		for j in 3:
			var alur := PackedVector2Array()
			var denyut := usia*8.+j*2.1+sisi
			var tinggi := tenaga*(223.+46.*sin(denyut))
			for i in 18:
				var u := i/17.
				var x := 99.+19.*j+34.*sin(PI*u)-66.*u*u+16.*sin(11.*u-denyut)
				alur.append(p+Vector2(sisi*x,186.-(1.-u)*(147.+tinggi)))
			var a := tenaga*(.64+.27*sin(denyut))
			jejak(alur,18.*a,Color(c,a*.76))
			jejak(alur,4.*a,Color(c.lightened(.81),a))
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
	var a := 1.-smoothstep(.79,1.,t)
	var buka := smoothstep(0.,.36,t)
	# Setelah kepala melewati batas layar, ekornya terus mengejar.
	var langit := smoothstep(.23,.91,t)
	var kepala := p+Vector2(s*(19.+175.*buka+50.*sin(7.*t)),-12.-85.*buka-(p.y+305.)*langit)
	var api := Color("ff3d14",a)
	cahaya(kepala,222.,Color(api,a*.68))
	var jalur := PackedVector2Array()
	var perut := PackedVector2Array()
	var surai := PackedVector2Array()
	for i in 27:
		var u := i/26.
		var x := -184.*(1.-u)+61.*sin(TAU*u-3.*t)*(1.-u)
		var q := kepala+Vector2(s*x, (1.-u)*(338.+342.*langit+71.*sin(6.*u+4.*t)))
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
	var k := .46+.81*buka+.23*t
	draw_set_transform(kepala,s*(-.95+.48*buka-.81*langit),Vector2(k*s,k))
	draw_texture_rect(NAGA,Rect2(-214,-109,323,224),false,Color(Color.WHITE,a))
	draw_set_transform(Vector2.ZERO)
	for i in 19:
		var u := fposmod(i*.62+t,1.)
		var q := p+Vector2(179.*sin(i*27.+u),188.-u*372.)
		serpih(q,Vector2(s*.36,-1),24.*u,4.,Color("fff1a1",a*sin(PI*u)))

func langit(p: Vector2, t: float, a: float) -> void:
	var layar := get_viewport_rect().size
	var x := layar.x
	var y := layar.y
	var bidang := PackedVector2Array([Vector2.ZERO,Vector2(x,0),layar,Vector2(0,y)])
	var atas := Color("070722",a)
	var bawah := Color("812846",a)
	draw_polygon(bidang,PackedColorArray([atas,atas,bawah,bawah]))
	for i in 62:
		var b := Vector2(fposmod(i*139.,x),fposmod(i*191.+t*79.,y))
		serpih(b,Vector2.UP,4.+2.*sin(i),1.3,Color("fce4c7",a))
	cahaya(p,x*.43,Color("ff5628",a*.69))
	# Tiga lapisan awan membuka dari celah yang disinari meteor.
	for j in 3:
		var terang := Color(["ac3750","692443","391633"][j],a)
		var bayang := Color(["411639","260f30","110d24"][j],a)
		for i in 18:
			var sisi := -1. if i%2==0 else 1.
			var q := Vector2(p.x+sisi*(80.+j*84.+floorf(i/2.)*93.+t*122.),43.+j*63.+sin(6.*j+7.*i)*39.-t*t*244.)
			var r := 91.+26.*cos(i*8.)+j*18.
			draw_circle(q,r,terang,true,-1,true)
			draw_circle(q+Vector2(7*sisi,-12),r,bayang,true,-1,true)
	for i in 21:
		var v := Vector2.from_angle(i*2.4+t*.68)
		var q := p+v*(239.+cos(i*5.)*74.+t*186.)
		serpih(q,-v,126.,5.,Color("ffba74",a*.49))

func jatuh(t: float) -> void:
	var layar := get_viewport_rect().size
	var asal := Vector2(layar.x*.5,layar.y*.35)
	var buka := smoothstep(0.,.19,t)
	var terjun := smoothstep(.25,.69,t)
	var tiba := clampf((t-.70)/.30,0.,1.)
	var a := buka*(1.-smoothstep(.60,.85,t))
	if a>.01: langit(asal,t,a)
	# Lensa melihat kepalan dari bawah. Saat langit memudar, kepalan
	# melesat ke posisi lawan di ring dengan ukuran dan lintasan yang kontinu.
	var p := asal+Vector2(168.-t*212.,-130.+172.*terjun)
	# Tarik kamera kembali ke ring sebelum tumbukan.
	p = p.lerp(musuh+Vector2(123.,-301.),smoothstep(.59,.83,t))
	p = p.lerp(musuh-Vector2(0,58),tiba*tiba*tiba)
	var besar := .05+1.31*smoothstep(.16,.60,t)-.67*smoothstep(.60,.81,t)+.32*smoothstep(.81,1.,t)
	var api := smoothstep(.13,.40,t)
	if api<.01: return
	cahaya(p,305.*besar,Color("ff4511",api*.9))
	var v := Vector2(.31,-1.).normalized()
	for i in range(-8,9):
		var lebar := 1.-absf(i)*.091
		var q := p+v.orthogonal()*i*12.*besar
		var panjang := (440.+110.*cos(i*34.+t*37.))*lebar*besar
		serpih(q,v,panjang,38.*besar,Color("ff3210",api*.85))
		serpih(q,v,panjang*.76,25.*besar,Color("ff9219",api))
		serpih(q,v,panjang*.59,14.*besar,Color("fff17b",api))
	for i in 36:
		var u := fposmod(i*.339+t*1.8,1.)
		var sisi := -1. if i%2==0 else 1.
		var q := p+v.orthogonal()*(89.+55.*sin(i*4.)+51.*u)*sisi*besar+v*(u*460.-47.)
		serpih(q,v,18.+61.*u,4.,Color("ffe27e",sin(PI*u)*api))
	draw_set_transform(p,.26,Vector2(1.,.71)*besar)
	draw_arc(Vector2.ZERO,120.,0,TAU,48,Color("ffd02f",.86*api),14.,true)
	draw_arc(Vector2.ZERO,112.,0,TAU,48,Color("fffbb8",api),6.,true)
	draw_set_transform(Vector2.ZERO)
	sarung_meteor(p,api,besar)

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

func kristal() -> void:
	# Ikuti telapak kaki dan skala petinju secara langsung, termasuk saat
	# kamera mundur. Bidang tengah tetap bening agar ekspresi terbaca.
	var kaki := to_local(lawan_ring.to_global(Vector2.ZERO))
	var skala := kaki.distance_to(to_local(lawan_ring.to_global(Vector2.UP*400.)))/400.
	var tumbuh := smoothstep(0.,.24,beku_sejak)
	var a := tumbuh*(1.-smoothstep(0.,.19,retakan))
	var pusat_es := kaki-Vector2.DOWN*362.*skala
	if a>.01:
		draw_set_transform(pusat_es,0,Vector2(1.,.37+.63*tumbuh)*skala)
		var luar := PackedVector2Array([Vector2(0,-489),Vector2(216,-323),Vector2(272,-40),Vector2(171,313),Vector2(0,452),Vector2(-171,313),Vector2(-272,-40),Vector2(-216,-323)])
		var dalam := PackedVector2Array([Vector2(0,-351),Vector2(152,-247),Vector2(180,-39),Vector2(108,262),Vector2(0,329),Vector2(-108,262),Vector2(-180,-39),Vector2(-152,-247)])
		draw_colored_polygon(luar,Color("5bdcff",.16*a))
		for i in luar.size():
			var j := (i+1)%luar.size()
			var kiri := Color("78fcff",(.42+.16*cos(i*4.))*a)
			var kanan := Color("2271d7",.60*a)
			draw_colored_polygon(PackedVector2Array([luar[i],luar[j],dalam[j]]),kiri)
			draw_colored_polygon(PackedVector2Array([luar[i],dalam[i],dalam[j]]),kanan)
			draw_line(luar[i],luar[j],Color("46d8ff",a*.63),16.,true)
			draw_line(luar[i],luar[j],Color("e1ffff",a),5.,true)
			draw_line(luar[i],dalam[j],Color("d0ffff",a*.7),2.8,true)
			draw_line(dalam[i],dalam[j],Color("ffffff",a*.72),3.,true)
		for i in 3:
			var x := -118.+i*113.
			draw_colored_polygon(PackedVector2Array([Vector2(x-44,105),Vector2(x+24,-137),Vector2(x+39,-142),Vector2(x-37,111)]),Color(Color.WHITE,.2*a))
		for i in 6:
			var b := luar[i+1]
			var r := 22.+15.*cos(usia*11.+i*4.)
			serpih(b,Vector2.UP,r*1.7,5.,Color(Color.WHITE,a))
			serpih(b,Vector2.RIGHT,r,5.,Color(Color.WHITE,a))
		draw_set_transform(Vector2.ZERO)
	if retakan>=0.:
		var u := retakan/.38
		for i in 23:
			var v := Vector2.from_angle(i*2.4)
			var p := pusat_es+v*Vector2(226,358)*skala*(.75+1.3*u)+Vector2.DOWN*u*u*72.
			serpih(p,v,34.*(1.-u),12.,Color("a3faff",1.-u))
			serpih(p,v,23.*(1.-u),4.,Color(Color.WHITE,1.-u))

func awalan() -> void:
	var u := fase
	var s := sisi_akhir
	var a := smoothstep(.06,.48,u)*(1.-smoothstep(.79,1.,u))
	if a<.01: return
	var q := pusat+Vector2(s*66.,-35.)
	var c := Color(warna,a)
	match ancang:
		Emblem.NAGA:
			q += Vector2(0,91.)
			cahaya(q,165.,Color("ff6014",.57*a))
			for i in 18:
				var b := q+Vector2(78.*sin(i*13.),93.-fposmod(i*69.+u*406.,175.))
				serpih(b,Vector2.UP,25.+19.*sin(i),6.,Color("ffc943",a))
		Emblem.PISTOL:
			cahaya(q,118.,c)
			for i in 12:
				var v := Vector2.from_angle(i*TAU/12.)
				serpih(q+v*(202.-178.*u),-v,46.,4.,c)
			draw_circle(q,24.*a,Color.WHITE)
		Emblem.PETIR:
			for i in 5:
				var b := q+Vector2(-144.,-83.+46.*i)
				for j in 6:
					var lanjut := b+Vector2(47.,26.*sin(i+8.*j+floorf(u*16.)))
					garis(b,lanjut,c,2.)
					b=lanjut
		Emblem.ES:
			cahaya(q,114.,Color(c,.64*a))
			for i in 9:
				var v := Vector2.from_angle(i*TAU/9.+u*4.)
				serpih(q+v*(133.-87.*u),v,34.,11.,c)
		Emblem.TOPAN:
			topan(pusat,1.-a*.73)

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

# Koordinat dalam bidang UI. Pangkal selalu mengikuti bahu, ujung mengarah
# ke posisi pukulan pada frame ini, termasuk saat kamera bergerak.
func titik_wajah(tipe: String, sisi: float) -> Vector2:
	var rig = lawan_ring.get_node("Rangka")
	var dagu := 84. if tipe=="uppercut" else 57.
	return to_local(rig.to_global(rig.wajah.position + Vector2(-38.*sisi,dagu).rotated(rig.wajah.rotation)))

func ayunan() -> void:
	var sasaran := titik_wajah(gaya_sapuan,arah_sapuan)
	var awal := pusat+Vector2(88.*arah_sapuan,61.)
	var belok := Vector2(13.*arah_sapuan,-12.)
	if gaya_sapuan=="hook":
		belok = Vector2(141.*arah_sapuan,-58.)
	elif gaya_sapuan=="uppercut":
		belok = Vector2(46.*arah_sapuan,153.)
	var jalur := PackedVector2Array()
	for i in 13:
		var u := sapuan*i/12.
		jalur.append(awal.lerp(sasaran,u)+belok*sin(PI*u))
	var a := smoothstep(.03,.56,sapuan)
	jejak(jalur,41.*a,Color(warna,a*.36))
	jejak(jalur,16.*a,Color(warna.lightened(.21),a*.83))
	jejak(jalur,5.*a,Color(Color.WHITE,a))
	cahaya(jalur[-1],83.*a,Color(warna,a*.62))

func gelombang(p: Vector2, waktu: float, id: int, c: Color, s: float) -> void:
	if waktu>=.54: return
	var t := waktu/.54
	var buka := 1.-pow(1.-t,3.)
	var a := 1.-smoothstep(.05,.86,t)
	# Semburan dari tepi bingkai, sisakan ruang untuk wajah di tengah.
	for i in 34:
		var v := Vector2.from_angle(i*2.4+.035*s*t)
		var jarak := 180.+buka*240.+93.*sin(i*7.3)
		serpih(p+v*(jarak+152.),-v,149.+87.*cos(i),5.+i%4,Color(c,a*.64))
		if i%3==0:
			serpih(p+v*(jarak+169.),-v,142.,2.,Color(Color.WHITE,a))
	match id:
		Emblem.METEOR,Emblem.ES:
			# Es bergerak ke atas, pecahan lantai meteor jatuh lagi.
			for i in 16:
				var v := Vector2.from_angle(-.18-2.77*i/15.)
				var es := id==Emblem.ES
				var q := p+Vector2(0,145)+v*(36.+buka*(188.+96.*cos(i*4.)))
				q.y += (13. if es else 315.)*t*t
				var r := (57. if es else 23.)*(1.+.44*sin(i))*a
				var d := v if es else v.rotated(s*t*9.)
				serpih(q,d,r,12.*a,Color("207eac" if es else "4f1937",a))
				serpih(q+d.orthogonal()*4.,d,r*.91,6.*a,Color("ccffff" if es else "ffb249",a))
		Emblem.PISTOL,Emblem.PETIR:
			for i in 3:
				var v := Vector2(s,-.17+(i-1)*.22).normalized()
				if id==Emblem.PETIR: v = v.rotated(s*-.42)
				var q := p+v*buka*(360.+97.*i)
				serpih(q,v,173.,9.*a,Color(c,a))
				serpih(q,v,165.,3.*a,Color(Color.WHITE,a))
		Emblem.NAGA,Emblem.TOPAN:
			for j in 2:
				var arc := PackedVector2Array()
				for i in 17:
					var k := i/16.
					var u := 3.8*k+7.*t+PI*j
					arc.append(p+Vector2(s*cos(u)*(108.+118.*buka),66.*sin(u)+165.-(k+buka)*185.))
				jejak(arc,19.*a,Color(c,a*.88))
				jejak(arc,5.*a,Color("fffad5",a))

func _draw() -> void:
	if sapuan>0.: ayunan()
	if meteor>=0: jatuh(meteor)
	if beku or retakan>=0.: kristal()
	if ancang>=0 and ancang!=Emblem.METEOR: awalan()
	if nyala>.05: aura(pusat,nyala,warna)
	if lawan>=0: aura(musuh,lawan,Color("ff5d47"))
	for e in ledakan:
		var t: float = e.t
		var p: Vector2 = e.p
		var c: Color = e.c
		var a := 1.-t*t
		if e.jenis>=0 and e.skala>1.:
			gelombang(p,t*e.lama,e.jenis,c,e.sisi)
		match e.jenis:
			Emblem.NAGA: naga(p,t,e.sisi)
			Emblem.METEOR: meteor_pecah(p,t)
			Emblem.PETIR: petir(p,t)
			Emblem.TOPAN: topan(p,t)
			Emblem.ES:
				if t<.42: cahaya(p,157.,Color("91faff",.52*(1.-t/.42)))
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
	if waktu_ko>.31: kemenangan()

func kemenangan() -> void:
	var t := waktu_ko-.31
	var masuk := 1.-pow(1.-clampf(t/.16,0.,1.),3.)
	var ukuran := minf(get_viewport_rect().size.x/1152.,get_viewport_rect().size.y/648.)
	var kiri := get_viewport_rect().size*.5+Vector2(-392.-459.*(1.-masuk),-55.)*ukuran
	var skala := ukuran*(1.+.07*sin(PI*clampf(t/.22,0.,1.)))
	draw_set_transform(kiri,-.105,Vector2.ONE*skala)
	draw_colored_polygon(PackedVector2Array([Vector2(-332,-86),Vector2(160,-86),Vector2(104,88),Vector2(-332,88)]),Color("101326"))
	draw_colored_polygon(PackedVector2Array([Vector2(-335,49),Vector2(165,49),Vector2(114,94),Vector2(-335,94)]),Color("df2437"))
	draw_string(HURUF,Vector2(-102,35),"K.O.",HORIZONTAL_ALIGNMENT_LEFT,-1,153,Color("fb5131"))
	draw_string(HURUF,Vector2(-99,29),"K.O.",HORIZONTAL_ALIGNMENT_LEFT,-1,153,Color("fff9ea"))
	draw_string(HURUF,Vector2(-90,84),"KAMU MENANG",HORIZONTAL_ALIGNMENT_LEFT,-1,39,Color.WHITE)
	draw_set_transform(Vector2.ZERO)
