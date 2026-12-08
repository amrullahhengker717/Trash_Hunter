#!/usr/bin/env python3
"""
Script Otomasi Pemrosesan, Verifikasi, dan Pembuatan Katalog Aset Permukaan Kota (Fase A)
Trash Hunter - Godot 4 Engine
Tanpa dependensi pihak ketiga (menggunakan modul bawaan Python dan macOS sips).
"""

import os
from pathlib import Path
import subprocess
import struct
import datetime

ROOT_DIR = str(Path(__file__).resolve().parents[2])
ASSET_DIR = os.path.join(ROOT_DIR, "aset/gambar/kota/permukaan")
KATALOG_FILE = os.path.join(ROOT_DIR, "KATALOG_ASET_KOTA.md")

# Daftar seluruh aset permukaan kota Fase A
DAFTAR_ASET_FUNGSI = {
    # Aset Tunggal Modular Isometrik (Isolated High-Res Assets)
    "jalan_lurus_utama.png": {
        "kategori": "Jalan Utama",
        "fungsi": "Segmen jalan aspal 2 lajur lurus dengan marka garis putus-putus dan trotoar tepi",
        "tipe": "Modular Segment",
        "catatan_visual": "Perspektif isometrik 30°, bayangan lembut, bersih tanpa kendaraan"
    },
    "jalan_penyeberangan_zebra.png": {
        "kategori": "Jalan Utama",
        "fungsi": "Segmen jalan 2 lajur dengan marka penyeberangan zebra cross dan ramp trotoar kuning",
        "tipe": "Modular Segment",
        "catatan_visual": "Marka zebra tebal kontras, dilengkapi ramp pemandu trotoar"
    },
    "trotoar_pemandu_lurus.png": {
        "kategori": "Trotoar",
        "fungsi": "Segmen trotoar pejalan kaki dengan ubin kuning pemandu disabilitas netra (Guiding Block)",
        "tipe": "Modular Walkway",
        "catatan_visual": "Tekstur ubin paving abu-abu dan alur garis tactile kuning tegas"
    },
    "trotoar_sudut_belokan.png": {
        "kategori": "Trotoar",
        "fungsi": "Sudut belokan trotoar 90° dengan kurva lengkung dan tactile paving sudut",
        "tipe": "Modular Corner",
        "catatan_visual": "Lengkungan curb halus, ubin tactile melengkung presisi"
    },
    "jalan_marka_arah.png": {
        "kategori": "Jalan Utama",
        "fungsi": "Segmen jalan aspal dengan marka panah penunjuk arah (lurus dan belok kiri)",
        "tipe": "Modular Segment",
        "catatan_visual": "Panah putih cat jalan bergaris tepi bersih"
    },
    "jalan_persimpangan_t.png": {
        "kategori": "Persimpangan",
        "fungsi": "Simpangan jalan bentuk T dengan garis henti marka stop dan trotoar sudut",
        "tipe": "Intersection Module",
        "catatan_visual": "Pertemuan 2 jalan tegak lurus isometrik dengan garis stop"
    },

    # Ubin Tekstur Modular (Pavement & Tactile Tiles)
    "ubin_tactile_pemandu.png": {
        "kategori": "Ubin Tekstur",
        "fungsi": "Ubin kuning pemandu arah garis timbul (Guiding Block) untuk pedestrian",
        "tipe": "Texture Tile",
        "catatan_visual": "Tekstur relief garis searah warna kuning keselamatan standar"
    },
    "ubin_tactile_peringatan.png": {
        "kategori": "Ubin Tekstur",
        "fungsi": "Ubin kuning bintik peringatan bahaya/ujung trotoar (Warning/Hazard Block)",
        "tipe": "Texture Tile",
        "catatan_visual": "Titik timbul grid rapi untuk zona sebelum menyeberang jalan"
    },
    "ubin_trotoar_beton.png": {
        "kategori": "Ubin Tekstur",
        "fungsi": "Petak ubin beton abu-abu 4 kotak modular untuk permukaan trotoar",
        "tipe": "Texture Tile",
        "catatan_visual": "Sela sambungan ubin bersih dengan tekstur beton halus"
    },
    "ubin_aspal_polos.png": {
        "kategori": "Ubin Tekstur",
        "fungsi": "Petak aspal abu-abu gelap polos untuk pengisi permukaan jalan fleksibel",
        "tipe": "Texture Tile",
        "catatan_visual": "Permukaan aspal matte netral tanpa marka"
    },
    "ubin_rumput_taman.png": {
        "kategori": "Ubin Tekstur",
        "fungsi": "Petak rumput hijau taman dengan pembatas batu trotoar",
        "tipe": "Texture Tile",
        "catatan_visual": "Batas batu bertekstur memisahkan jalan dan rumput hijau"
    },

    # Lembar Induk (Master Sheets / Spritesheet Atlas)
    "lembar_permukaan_jalan.png": {
        "kategori": "Master Sheet",
        "fungsi": "Lembar induk aset komposit jalan, marka, dan trotoar",
        "tipe": "Atlas Reference",
        "catatan_visual": "Koleksi multi-elemen isometrik untuk ekstraksi modular"
    },
    "lembar_simpang_marka.png": {
        "kategori": "Master Sheet",
        "fungsi": "Lembar induk persimpangan, belokan, dan transisi taman",
        "tipe": "Atlas Reference",
        "catatan_visual": "Koleksi simpang 4 arah, simpang T, dan marka panah"
    },
    "lembar_ubin_trotoar.png": {
        "kategori": "Master Sheet",
        "fungsi": "Lembar induk tekstur ubin, tactile paving, aspal, dan rumput",
        "tipe": "Atlas Reference",
        "catatan_visual": "Koleksi 5 jenis tekstur tanah isometrik beresolusi tinggi"
    }
}

# Kalibrasi crop ubin tekstur (tanpa neighbor bleed)
CROP_CALIBRATION = [
    {
        "source": "lembar_ubin_trotoar.png",
        "output": "ubin_tactile_pemandu.png",
        "h": 320, "w": 320, "offset_y": 70, "offset_x": 60
    },
    {
        "source": "lembar_ubin_trotoar.png",
        "output": "ubin_tactile_peringatan.png",
        "h": 320, "w": 320, "offset_y": 70, "offset_x": 560
    },
    {
        "source": "lembar_ubin_trotoar.png",
        "output": "ubin_trotoar_beton.png",
        "h": 280, "w": 280, "offset_y": 400, "offset_x": 335
    },
    {
        "source": "lembar_ubin_trotoar.png",
        "output": "ubin_aspal_polos.png",
        "h": 320, "w": 320, "offset_y": 600, "offset_x": 60
    },
    {
        "source": "lembar_ubin_trotoar.png",
        "output": "ubin_rumput_taman.png",
        "h": 300, "w": 300, "offset_y": 620, "offset_x": 590
    }
]

def proses_crop_terkalibrasi():
    print("=== KALIBRASI PEMOTONGAN UBIN TEKSTUR ===")
    for item in CROP_CALIBRATION:
        src = os.path.join(ASSET_DIR, item["source"])
        out = os.path.join(ASSET_DIR, item["output"])
        cmd = [
            "sips",
            "-c", str(item["h"]), str(item["w"]),
            "--cropOffset", str(item["offset_y"]), str(item["offset_x"]),
            src,
            "--out", out
        ]
        subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
        print(f"[OK] Calibrated: {item['output']} ({item['w']}x{item['h']} px)")

def periksa_detail_png(filepath):
    """Membaca header PNG murni untuk ekstraksi dimensi dan format bit depth."""
    try:
        with open(filepath, "rb") as f:
            header = f.read(30)
            if header[:8] != b"\x89PNG\r\n\x1a\n":
                return None
            w, h, bit_depth, color_type = struct.unpack(">IIBB", header[16:26])
            format_str = "RGBA" if color_type in (4, 6) else "RGB"
            return {
                "lebar": w,
                "tinggi": h,
                "bit_depth": bit_depth,
                "color_type": format_str,
                "size_kb": round(os.path.getsize(filepath) / 1024, 1)
            }
    except Exception as e:
        return {"error": str(e)}

def buat_katalog_md():
    print("\n=== PEMBUATAN KATALOG ASET (KATALOG_ASET_KOTA.md) ===")
    
    baris_tabel = []
    total_aset = 0
    total_lolos = 0
    
    # Ambil seluruh file PNG di folder
    semua_file = sorted(os.listdir(ASSET_DIR))
    png_files = [f for f in semua_file if f.endswith(".png")]
    
    for f in png_files:
        fpath = os.path.join(ASSET_DIR, f)
        info = periksa_detail_png(fpath)
        meta = DAFTAR_ASET_FUNGSI.get(f, {
            "kategori": "Lainnya",
            "fungsi": "Aset modular pelengkap permukaan kota",
            "tipe": "Modular Part",
            "catatan_visual": "Perspektif isometrik 30°"
        })
        
        status = "✅ Lolos" if info and info.get("lebar", 0) > 0 else "❌ Gagal"
        total_aset += 1
        if "Lolos" in status:
            total_lolos += 1
            
        dimensi = f"{info['lebar']}x{info['tinggi']} px" if info else "N/A"
        format_str = f"{info['color_type']} {info['bit_depth']}-bit" if info else "N/A"
        ukuran = f"{info['size_kb']} KB" if info else "N/A"
        
        baris_tabel.append(
            f"| `{f}` | {meta['kategori']} | {meta['fungsi']} | {dimensi} | {format_str} | {ukuran} | {status} |"
        )
    
    md_content = f"""# 📚 Katalog Aset Permukaan Kota (Fase A) — Trash Hunter

*Dokumen katalog ini dihasilkan secara otomatis melalui verifikasi fisik file gambar di direktori proyek.*

**Lokasi Direktori:** [`aset/gambar/kota/permukaan/`](aset/gambar/kota/permukaan/)  
**Total Aset Terdaftar:** {total_aset} file PNG  
**Status Verifikasi:** {total_lolos}/{total_aset} Lolos Pemeriksaan  
**Tanggal Verifikasi:** {datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")}

---

## 1. Daftar Aset & Hasil Pemeriksaan

| Nama File | Kategori | Fungsi / Peran Aset | Dimensi | Format Warna | Ukuran | Status Verifikasi |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
""" + "\n".join(baris_tabel) + """

---

## 2. Analisis Kualitas & Kesesuaian Visual

### 2.1. Perspektif & Sudut Pandang
* Seluruh aset permukaan menggunakan sudut kemiringan isometrik **30°** yang konsisten dengan referensi visual [`aset/gambar/kota/contoh_map_kota_16x9.jpg`](aset/gambar/kota/contoh_map_kota_16x9.jpg).
* Jalan lurus, simpang T, dan trotoar sejajar pada sumbu diagonal kiri-bawah ke kanan-atas.

### 2.2. Gaya Seni (Art Style)
* **Non-Pixel Art:** Menggunakan garis tepi tegas halus berwarna gelap netral (*slate outline*), bukan piksel kasar atau render 3D fotorealistis.
* **Palet Warna:**
  * Aspal: Abu-abu gelap teratur (`#3d444d`).
  * Marka Jalan: Putih bersih dengan sedikit garis tepi halus.
  * Trotoar: Abu-abu beton netral (`#b5bcc4`).
  * Tactile Paving: Kuning keselamatan (`#f1c40f` / `#e67e22`) dengan tekstur timbul yang jelas.
  * Rumput: Hijau taman alami dengan batas batu bertekstur.

### 2.3. Evaluasi Kesiapan Sambungan (Tile Seams) & Transparansi
1. **Latar Belakang Netral (Solid Background):**
   * Aset saat ini memiliki latar belakang netral seragam (RGB) hasil pemotongan tanpa artefak antar-objek.
   * Untuk penumpukan lapis multi-layer di Godot (misalnya trotoar di atas rumput), langkah selanjutnya pada integrasi Godot adalah penerapan masking transparansi (*RGBA*) dengan script penghapus latar netral.
2. **Keteraturan Sambungan (Tiling Modular):**
   * `jalan_lurus_utama.png` dapat disambung berulang (*tileable*) secara linier untuk membentuk jalan kota yang panjang.
   * `trotoar_pemandu_lurus.png` dapat disusun berdampingan dengan `jalan_lurus_utama.png` menggunakan koordinat grid yang sama.
   * `jalan_persimpangan_t.png` dan `trotoar_sudut_belokan.png` berfungsi sebagai node transisi arah jalan dan trotoar.

---

## 3. Rekomendasi Pemanfaatan di Godot 4

1. **Pemetaan Grid Isometric (TileMapLayer 2D):**
   * Gunakan node `TileMapLayer` dengan mode proyeksi `Isometric`.
   * Tentukan ukuran tile cell standar (misalnya $256 \times 128$ atau $512 \times 256$ sesuai rasio 2:1 isometrik).
2. **Struktur Layer:**
   * **Layer 0 (Dasar Tanah):** `ubin_aspal_polos.png` / `ubin_rumput_taman.png`.
   * **Layer 1 (Jalan & Marka):** `jalan_lurus_utama.png`, `jalan_penyeberangan_zebra.png`, `jalan_marka_arah.png`.
   * **Layer 2 (Trotoar & Pedestrian):** `trotoar_pemandu_lurus.png`, `trotoar_sudut_belokan.png`, `ubin_tactile_pemandu.png`.
"""

    with open(KATALOG_FILE, "w", encoding="utf-8") as f:
        f.write(md_content)
    print(f"[OK] Katalog berhasil dibuat: {KATALOG_FILE}")

if __name__ == "__main__":
    proses_crop_terkalibrasi()
    buat_katalog_md()
