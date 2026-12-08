# 🎨 MASTER ART DIRECTION & RENCANA PRODUKSI ASET — TRASH HUNTER
**Godot 4.7.2 | GL Compatibility | Android & Desktop Target**
**Dokumen Referensi: Art Director, Technical Artist, & Senior Gameplay Engineer**

---

## 1. INVENTARIS ASET YANG SUDAH ADA (AUDIT FISIK & KUALITAS)

Berdasarkan audit komprehensif pada direktori `aset/gambar/` dan scene aktif di proyek:

### 1.1. Aset Lingkungan Kota (`aset/gambar/kota/`)
| Nama Aset / File | Format & Dimensi | Fungsi Saat Ini | Evaluasi Kualitas & Keterbatasan |
| :--- | :---: | :--- | :--- |
| `permukaan_frontal/jalan_lurus_frontal.png` | PNG 928x450 | Segmen jalan 2 lajur horizontal + trotoar atas | ✅ Alignment horizontal rapi. ⚠️ Hanya menyediakan variasi lurus tanpa detail lingkungan. |
| `permukaan_frontal/jalan_simpang_t_frontal.png` | PNG 928x450 | Persimpangan T Utara dengan bukaan curb 208 px | ✅ Presisi dan tersambung ke jalan vertikal. |
| `permukaan_frontal/jalan_simpang_t_selatan_frontal.png` | PNG 928x450 | Persimpangan T Selatan dengan bukaan curb atas | ✅ Sambungan curb sudut dan garis henti rapi. |
| `permukaan_frontal/jalan_vertikal_frontal.svg` | SVG 320x350 | Avenue jalan vertikal penghubung | ⚠️ Terlalu datar, marka jalan kurang dinamis, belum ada variasi trotoar kanan-kiri. |
| `permukaan_frontal/jalan_zebra_cross_frontal.png` | PNG 928x450 | Penyeberangan zebra cross | ⚠️ Penempatan masih kaku di tengah jalan tanpa bukaan trotoar yang terarah. |
| `permukaan_frontal/jalan_simpang_empat_frontal.png` | PNG 928x928 | Perempatan 4 arah dengan zebra cross 4 sisi | ⚠️ Ada di folder aset tetapi belum diintegrasikan ke map kota utama. |
| `gedung_modern_1.svg` & `gedung_modern_2.svg` | SVG 240x260 | Latar belakang gedung kota utara & tengah | ❌ **Sangat Datar & Kaku.** Hanya balok SVG dengan jendela kotak biru berulang, tidak memiliki perspektif atap 3/4, tidak ada bayangan, dan tidak mencerminkan identitas kota. |
| `pohon_kota.svg` | SVG 128x140 | Pepohonan pinggir jalan | ⚠️ Sangat generik (hanya 3 lingkaran hijau bertumpuk). |
| `contoh_revisi_frontal_dengan_rumah.png` | PNG 1024x1024 | Acuan Visual rumah Figma di atas trotoar | ⭐ **Standar Emas Gaya Visual Proyek.** Menjadi jangkar perspektif frontal 2.5D, warna salmon/terakota, dan detail atap. |
| `contoh_map_kota_16x9.jpg` | JPG 1920x1080 | Acuan Konsep Tata Kota & Suasana | ⭐ **Referensi Suasana & Properti.** Menjadi inspirasi fasad toko (Café, Bookstore, Market), taman, dan furnitur jalan. |

### 1.2. Aset Karakter Pemain (`aset/gambar/karakter/`)
| Nama Aset / File | Format & Dimensi | Fungsi Saat Ini | Evaluasi Kualitas & Keterbatasan |
| :--- | :---: | :--- | :--- |
| `pemain.svg` | SVG 128x160 | Sprite eksplorasi overworld tampak depan | ⚠️ Gaya kartun proporsi "chibi" sederhana. Sarung tinju hanya berupa bulatan merah. |
| `rig_belakang/` (6 file SVG) | SVG modular | Anggota tubuh rig tinju tampak belakang | ✅ Fungsional secara mekanik skeletal di Godot. ❌ Bentuk anatomi masih sangat dasar (balok dan lingkaran sederhana), belum mencerminkan figur atlet petinju berotot dengan kuda-kuda kokoh. |

### 1.3. Aset Monster (`aset/gambar/monster/`)
| Nama Aset / File | Format & Dimensi | Fungsi Saat Ini | Evaluasi Kualitas & Keterbatasan |
| :--- | :---: | :--- | :--- |
| `monster_plastik.svg` | SVG 128x140 | Monster limbah plastik arena & kota | ❌ **Hanya Slime Ungu Tanpa Artikulasi.** Tangan hanya berupa bulatan kecil menempel di badan, tidak memiliki sendi bahu atau lengan untuk memperlihatkan animasi pukulan/telegraph yang terbaca. |
| `monster_kardus.svg` | SVG 128x140 | Monster kardus / kertas | ❌ **Kotak Kardus Tanpa Tangan.** Tidak memiliki lengan maupun sarung tinju sama sekali, hanya kotak bertelinga lipatan dengan kaki kecil. |

---

## 2. DAFTAR ASET YANG KURANG ATAU PERLU DIGANTI (GAP ANALYSIS)

### 2.1. Lingkungan Kota & Jalanan Modular
Kota saat ini terasa seperti "jalan lingkar buatan" karena minimnya variasi geometris dan nol detail kehidupan jalanan (*street life props*).

1. **Jaringan Jalan Modular Baru yang Diperlukan:**
   - **Tikungan 90 Derajat (4 Sudut):**
     - `jalan_tikungan_barat_laut.png` ($928 \times 928$ px)
     - `jalan_tikungan_timur_laut.png` ($928 \times 928$ px)
     - `jalan_tikungan_barat_daya.png` ($928 \times 928$ px)
     - `jalan_tikungan_tenggara.png` ($928 \times 928$ px)
   - **Jalan Buntu & Gang Sempit (*Cul-de-sac & Alleyways*):**
     - `gang_aspal_sempit_frontal.png` ($320 \times 450$ px) dengan tekstur paving/aspal retak untuk area tempat nongkrong monster sampah.
     - `jalan_buntu_frontal.png` dengan pembatas jalan beton (*Jersey barrier*) dan tempat pembuangan sementara.
   - **Trotoar & Zebra Cross Terarah:**
     - Modul trotoar dengan ramp landai (*curb cut*) khusus penyeberangan zebra cross, lengkap dengan ubin tactile bintik kuning (*warning block*).

2. **Bangunan & Fasad Komersial/Residensial (Pengganti `gedung_modern_*.svg`):**
   *Semua bangunan dibuat dengan skala konsisten terhadap `contoh_revisi_frontal_dengan_rumah.png`: lebar tapak $260 - 320$ px, tinggi $280 - 360$ px, atap miring 3/4 dengan kedalaman $60 - 80$ px.*
   - **Toko & Komersial (Inspirasi `contoh_map_kota_16x9.jpg`):**
     - **Toko 1 — Café Bakery:** Fasad kayu hangat & dinding krem, kanopi kain bergaris cokelat-putih, etalase kue, papan menu kapur di depan, dan 2 set meja teras.
     - **Toko 2 — Toko Buku Klasik (*City Books*):** Fasad bata merah ekspos, atap genteng slate biru tua, jendela kaca besar memajang deretan buku, papan nama retro.
     - **Toko 3 — Butik / Minimarket (*Velvet & Co / Urban Market*):** Fasad modern warna pastel peach, kanopi hijau segar, krat buah/sayur di luar toko, pintu geser kaca otomatis.
   - **Rumah Tinggal Residensial:**
     - **Rumah Tipe A:** Rumah bertingkat warna salmon-terakota dengan unit HVAC di atap (pengembangan langsung dari mockup pengguna).
     - **Rumah Tipe B:** Townhouse modern minimalis warna abu-abu hangat dengan panel kayu dan balkon lantai 2.
   - **Area Taman Kota Publik (*Public Park Modul*):**
     - Gazebo taman segi delapan dengan atap genteng cokelat.
     - Air mancur bundar bertingkat 2 dengan air jernih.
     - Hamparan rumput berpola batu setapak, semak hias, dan pohon rindang.

3. **Street Furniture & Props Kota (Menghidupkan Lingkungan):**
   - **Penerangan & Lalu Lintas:** Tiang lampu jalan klasik warna hitam dengan lentera bulat; tiang lampu lalu lintas perempatan; papan rambu pejalan kaki biru kotak.
   - **Kebersihan:** Tempat sampah trotoar silinder stainless; stasiun daur ulang modern 3 warna di trotoar.
   - **Aktivitas:** Bangku taman kayu kaki besi hitam; rak sepeda pipa logam dengan sepeda terparkir; hidran kebakaran merah menyala; pot tanaman pohon trotoar dengan grill penutup tanah (*tree grate*).
   - **Kendaraan Statis:** Mobil sedan biru dan taksi kuning terparkir di tepi jalan atau area parkir trotoar.

---

### 2.2. Karakter Petinju (Pemain)
Karakter petinju saat ini memiliki tubuh yang terlalu datar dan tidak memiliki siluet atletis.

- **Kebutuhan Perbaikan Desain Karakter:**
  - **Proporsi Tubuh:** Atletis V-taper (bahu bidang, pinggang ramping, rasio kepala terhadap tubuh 1:6 untuk gaya semi-stylized anime/comic).
  - **Pose Kuda-kuda (Stance):** Posisi *Orthodox Boxing Stance* yang solid dari sudut pandang belakang:
    - Kaki kiri sedikit di depan, kaki kanan di belakang menopang berat tubuh.
    - Siku terlipat rapat menutupi tulang rusuk, kedua sarung tinju terangkat melindungi dagu dan pelipis.
  - **Detail Perlengkapan:**
    - Sarung tinju profesional 12-16 oz dengan lekukan ibu jari (*thumb lock*) dan perban putih di pergelangan tangan (*wrist tape*).
    - Celana tinju atletik berbahan satin dengan ban pinggang elastis tebal bergaris kontras.
    - Sepatu bot tinju berpotongan tinggi (*high-top boxing boots*) dengan tali dan sol fleksibel.

---

### 2.3. Monster (Perombakan Total Menjadi Petarung Berstruktur)
Monster tidak boleh lagi berupa gambar statis atau slime bulat tanpa tangan. Setiap monster harus memiliki anatomi petarung yang dapat dianimasikan dan memiliki arah telegraph serangan yang jelas.

1. **Monster 1: "Plastik-Titan" / Giga-Polymer (Kategori Anorganik/Plastik)**
   - **Konsep:** Humanoid raksasa yang terbentuk dari botol air mineral tebal, galon terkompresi, dan lapisan kantong kresek padat.
   - **Struktur Anatomi:**
     - Kepala berupa helm galon air dengan mata menyala neon merah garang.
     - Torso berotot terbuat dari jalinan botol PET padat.
     - Bahu lebar berengsel botol besar, lengan kekar berbalut selotip plastik transparan.
     - Dua kepalan tinju besar siap melontarkan pukulan palu (*hammer fist*).
     - Kaki kokoh menjejak aspal.

2. **Monster 2: "Kardus-Brawler" / Boxer-Carton (Kategori Kertas/Kardus)**
   - **Konsep:** Petarung bertopeng kardus bergelombang (*heavy corrugated fiberboard*) dengan armor lipatan kardus keras.
   - **Struktur Anatomi:**
     - Kepala bertopeng kardus lipat dengan bukaan mata segitiga garang dan gigi zigzag.
     - Bahu bersendi lipatan kardus tebal yang terangkat tinggi saat melakukan wind-up pukulan.
     - Lengan berotot silinder kertas padat, sarung tinju dibuat dari gulungan lakban cokelat tebal dengan label segel oranye.
     - Kaki bersepatu kardus dengan sol karet tebal.

3. **Monster 3: "Kaleng-Crusher" / Iron-Scrap (Kategori Logam/B3)**
   - **Konsep:** Brawler mekanikal yang tersusun dari drum minyak penyok, kaleng minuman soda gepeng, dan kabel baja.
   - **Struktur Anatomi:**
     - Tubuh drum silinder tebal dengan pelat dada berkarat.
     - Lengan hidrolik pipa logam berpegas.
     - Kepalan tinju dari blok timah/kaleng padat yang menghasilkan suara benturan logam berat saat mendarat.

---

## 3. ART DIRECTION BIBLE (PEDOMAN VISUAL KONSISTEN)

Agar semua aset buatan baru serasi dengan aset rumah Figma yang sudah ada, seluruh proses produksi wajib mematuhi pedoman berikut:

```
               [ SUMBER CAHAYA MATAHARI: KIRI-ATAS (45°) ]
                                    \
                                     \
                                      v
    +-----------------------------------------------------------------+
    |  ATAP 3/4 (Roof Depth 60-80px): Menerima highlight lembut       |
    +-----------------------------------------------------------------+
    |  DINDING FRONTAL (0°): Tampak depan bersih, warna pastel hangat |
    |  - Outline luar: 3-4 px Charcoal Slate (#1e2530)                |
    |  - Garis detail dalam: 1.5 - 2 px                               |
    |  - Jendela kaca: Biru langit lembut dengan strip refleksi putih |
    +-----------------------------------------------------------------+
                                      |
                                      v
        BAYANGAN JATUH LEMBUT (Drop Shadow) KE ARAH KANAN-BAWAH (35% Opacity)
```

### 3.1. Perspektif & Proyeksi
- **Elevasi Frontal 2.5D (Orthogonal $0^\circ$ Horizontal):** Dinding bangunan dan permukaan jalan menghadap lurus ke kamera pemain. Kedalaman kota tercipta melalui bidang atap miring ($30^\circ$) dan trotoar berundak (*layered depth*), bukan proyeksi isometrik miring.
- **Y-Sorting Standard:** Titik tumpu (*origin pivot*) seluruh objek vertikal diletakkan pada garis dasar lantai (*footprint* tapak kaki), memastikan pemain dapat berjalan di depan maupun di belakang objek secara alami.

### 3.2. Garis Luar (Line Art)
- **Outline Luar:** Garis tegas berbobot **3 – 4 px** menggunakan warna gelap terkurasi: `Charcoal Slate` (`#1e2530` atau `#2c3e50`). Hindari warna hitam legam mati (`#000000`).
- **Garis Detail Dalam:** Garis tipis **1.5 – 2 px** dengan warna turunan dari warna objek (misal: merah marun gelap untuk lekukan dinding terakota).

### 3.3. Palet Warna Terkurasi (Curated Palette)
| Elemen | Kode Hex Dominan | Peran Visual |
| :--- | :--- | :--- |
| **Aspal Jalan** | `#2f3640` / `#353b48` | Abu-abu gelap doff, kontras tinggi terhadap marka putih `#f5f6fa`. |
| **Beton Trotoar** | `#bdc3c7` / `#dcdde1` | Abu-abu semen bersih dengan pembatas curb `#718093`. |
| **Tactile Paving** | `#f1c40f` / `#e1b12c` | Kuning taksi cerah pemandu pedestrian (garis timbul & bintik bahaya). |
| **Dinding Salmon Rumah** | `#e77f75` / `#eb4d4b` | Merah bata pastel hangat (konsisten dengan mockup rumah acuan). |
| **Atap Genteng Terakota** | `#d35400` / `#e67e22` | Jingga terakota alami berbayangan cokelat tua. |
| **Atap Slate Toko Buku** | `#34495e` / `#2c3e50` | Biru slate elegan khas perkotaan modern. |
| **Dedaunan & Rumput** | `#2ecc71` / `#27ae60` | Hijau alami daun cerah dengan aksen semak gelap `#1e824c`. |
| **Pemain (Boxer)** | `#2ecc71` (Jersey), `#e74c3c` (Gloves), `#2c3e50` (Shorts), `#ffffff` (Tape) | Kontras tinggi, mudah dibaca siluetnya di segala latar belakang arena. |

---

## 4. DAFTAR SPRITE SHEET & ANIMASI YANG DIPERLUKAN

### 4.1. Pemilihan Teknologi: Rig 2D Skeletal vs Frame-by-Frame
- **Karakter Petinju Pemain:** **Hybrid 2D Rig Skeletal (Hierarki Node + AnimationPlayer)**.
  - *Alasan Teknis:* Dalam pertarungan Punch Hero, pemain memerlukan responsivitas instan (input dodge harus membatalkan idle seketika, block harus bisa ditahan sembarang detik). Rig skeletal dengan pemisahan organ (kaki, pinggang, torso, leher, bahu, siku, sarung tangan) menghemat memori tekstur pada perangkat Android dan memungkinkan interpolasi tween/rotasi yang luar biasa mulus pada 60 FPS tanpa loncatan frame.
- **Monster Sampah:** **Modular Multi-Part Rig + Alternate Sprite Swaps**.
  - *Alasan Teknis:* Memisahkan kepala, torso, bahu, lengan pemukul, kepalan tangan, dan kaki. Bagian wajah dan mata memiliki *sprite frame swap* (Mata Normal, Mata Marah/Telegraph, Mata Pusing/K.O.).

### 4.2. Rincian Animasi Petinju Pemain (Kamera Belakang)
| Animasi | Durasi | Jumlah Keyframe Kritis | Rincian Gerak Tubuh & Pivot |
| :--- | :---: | :---: | :--- |
| **Idle Stance** | 0.8s | 3 (Loop) | Pernapasan ritmis: Torso naik-turun 3 px, sarung tinju mengapung di depan dagu, tumit kaki kanan memantul ringan. |
| **Jab** | 0.22s | 3 | Bahu kiri mendorong ke depan, lengan bawah kiri lurus menancap ke target, torso memutar $8^\circ$ ke kanan, recovery instan ke guard. |
| **Hook** | 0.38s | 4 | Wind-up bahu kanan ke belakang, pinggang berputar $-16^\circ$, lengan kanan mengayun melengkung horizontal, berat badan condong ke kiri. |
| **Uppercut** | 0.50s | 4 | Torso dan lutut merendah 15 px (dip), dorongan vertikal eksplosif naik $+24$ px menancap ke dagu lawan, lengan bawah mengarah lurus ke atas. |
| **Block** | Hold | 2 (In/Out) | Kedua sarung tinju merapat melindungi wajah dan pelipis (*tight peek-a-boo*), kepala menunduk, bahu merapat. |
| **Dodge Kiri** | 0.35s | 3 | Pinggang menekuk ke kiri (rotasi $-18^\circ$), torso bergeser $-40$ px, kepala merunduk mengelak pukulan lawan, sarung tinju tetap menjaga tubuh. |
| **Dodge Kanan** | 0.35s | 3 | Pinggang menekuk ke kanan (rotasi $+18^\circ$), torso bergeser $+40$ px, kepala merunduk mengelak ke kanan. |
| **Hit Reaction** | 0.25s | 3 | Kepala terdorong ke belakang, torso tersentak, modulasi warna merah singkat, kembali ke kuda-kuda. |
| **Counter Hit** | 0.45s | 4 | Pukulan uppercut berdaya penuh dengan partikel percikan emas dan jeda *hit-stop* dramatis 0.05s. |
| **Knockdown** | 1.0s | 4 | Lutut goyah, torso tertekuk ke lantai, sarung tinju terkulai lemas di atas kanvas. |

### 4.3. Rincian Animasi Monster (Kamera Depan Menghadap Pemain)
| Animasi | Durasi | Ciri Visual & Telegraph Pukulan |
| :--- | :---: | :--- |
| **Idle** | 1.0s | Bernapas mengintimidasi, kepalan tangan berayun santai di depan dada. |
| **Telegraph Kiri** | 0.7s | **Bahu kiri terangkat tinggi**, kepalan kiri ditarik ke belakang, mata monster menyala oranye/merah. Memberikan jendela bagi pemain untuk **Elak ke Kanan (D)**. |
| **Telegraph Kanan** | 0.7s | **Bahu kanan terangkat tinggi**, kepalan kanan ditarik ke belakang, mata monster menyala oranye/merah. Memberikan jendela bagi pemain untuk **Elak ke Kiri (A)**. |
| **Serangan Meluncur** | 0.15s | Monster melesat maju menghantam area layar dengan kepalan tangan besar. |
| **Serangan Meleset (Vulnerable)**| 1.2s | Jika pemain berhasil dodge, monster kehilangan keseimbangan (*over-extended stumble*), tubuh miring bergoyang, mata berputar. **Jendela emas counter-attack!** |
| **Hit Reaction** | 0.25s | Kepala dan rahang monster terpelanting ke belakang, partikel serpihan sampah mencelat keluar. |
| **Knockdown / Defeat** | 1.2s | Monster berputar dan tumbang ke lantai, meledak menjadi kepulan asap halus dan menjatuhkan item sampah di aspal. |

---

## 5. REKOMENDASI WORKFLOW PEMBUATAN ASET YANG DAPAT DITERAPKAN

Agar produksi aset tidak terkendala dependensi yang rumit atau membebani memori mesin pengembang:

```
[1. Art Creation]
Master Vector Art (SVG / Hi-Res PNG)  <--- Acuan Figma Rumah & Skala Grid 128px
       |
       v
[2. Technical Processing]
Python Processor (Pure Python / SIPS) ---> Modular Slicing & Alpha Transparency
       |
       v
[3. Godot 4 Integration]
Godot Importer (Lossless / Mipmaps)   ---> Y-Sort & 2D Collision Setup
                                      ---> AnimationPlayer & State Machine
```

1. **Pembuatan Aset Master Berbasis Vektor & Skala Presisi:**
   - Dibuat dalam format SVG atau kanvas resolusi tinggi ($1024 \times 1024$ px) dengan rasio kelipatan grid standar $128$ px.
   - Menggunakan palet warna terkurasi dengan outline tegas $3-4$ px dan bayangan cel-shaded kiri-atas.
2. **Skrip Otomasi Pemrosesan (Python & macOS Tools):**
   - Menggunakan skrip Python mandiri (`buat_paket_permukaan_frontal.py`) untuk memotong modul trotoar, sudut jalan, dan ubin tekstur secara terstandar tanpa kehilangan transparansi alpha.
3. **Penyusunan Node & Y-Sort di Godot 4:**
   - Setiap aset gedung dipaketkan sebagai scene prefab (`.tscn`) modular yang sudah memiliki:
     - `Sprite2D` dengan offset Y di bagian bawah.
     - `StaticBody2D` dengan `CollisionShape2D` yang hanya menutupi tapak kaki bangunan, menyisakan trotoar bebas hambatan bagi pejalan kaki.
4. **Verifikasi Visual di Engine:**
   - Tidak ada aset yang dianggap selesai sebelum dijalankan di jendela game Godot pada resolusi normal dan mode full overview map (tombol `M`).

---

## 6. URUTAN PENGERJAAN BERDASARKAN DAMPAK VISUAL & TINGKAT KESULITAN

| Fase | Fokus Produksi | Alasan Prioritas & Dampak | Tingkat Kesulitan |
| :---: | :--- | :--- | :---: |
| **Fase 1** | **Monster Petarung Bertubuh Jelas (3 Varian) & Rig Tinju Pemain Atletik** | **Dampak: MAKSIMAL.** Mengubah pertarungan dari sekadar memukul gambar statis menjadi pertarungan tinju sejati dengan animasi telegraph bahu/lengan yang dapat dibaca. | Sedang |
| **Fase 2** | **Fasad Toko Komersial (Café, Toko Buku, Butik, Pasar) & Rumah Residensial** | **Dampak: SANGAT TINGGI.** Menghapus gedung abu-abu datar yang berulang dan menggantinya dengan deretan fasad toko hidup yang serasi dengan rumah acuan. | Sedang |
| **Fase 3** | **Jalan Modular Lengkap (Tikungan 4 Arah, Gang, Persimpangan) & Area Taman** | **Dampak: TINGGI.** Membuka eksplorasi kota yang luas dan alami, bukan sekadar jalan lingkar tunggal yang kaku. | Rendah – Sedang |
| **Fase 4** | **Street Furniture & Props Kota (Lampu, Tempat Sampah, Bangku, Mobil, Pohon Rindang)** | **Dampak: TINGGI.** Mengisi trotoar dengan detail mikro yang membuat kota terasa dihuni dan nyata. | Rendah |
| **Fase 5** | **Efek Partikel Pertarungan, Hit Sparks, & Poles UI HUD** | **Dampak: SEDANG.** Menyempurnakan umpan balik pukulan (impact bursts) dan kejelasan angka damage. | Rendah |

---

### Siap Dilanjutkan ke Tahap Eksekusi
Dengan disetujuinya rencana produksi ini, pengerjaan dapat langsung dimulai dari **Fase 1 (Desain dan Rigging Monster Bertubuh Jelas & Petinju Atletis)** secara bertahap, terintegrasi ke scene Godot yang sudah ada, dan diverifikasi visual secara nyata.
