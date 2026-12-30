# Trash Hunter di Android

## Main dengan dua jempol

Pegang HP mendatar. Analog kiri mengatur arah dan kecepatan jalan di kota. Dekati sampah untuk mengambilnya. Dekati monster lalu ketuk **Tantang**.

Di ring, dorong analog ke kiri atau kanan untuk mengelak. Kembalikan ke tengah sebelum mengelak lagi ke arah yang sama. Tahan ke bawah untuk blok dan mengisi energi. Jempol kanan bisa langsung menyerang sambil jempol kiri tetap di analog.

| Gerakan di sisi kanan | Serangan |
| --- | --- |
| Ketuk | Jab |
| Geser ke kiri atau kanan | Hook |
| Geser ke atas | Uppercut |

Ketiga ikon pukulan juga bisa diketuk. Ketuk lambang di tengah bawah untuk mengganti emblem. Saat energi penuh, ketuk tombol jurus di sebelahnya.

## Memperbarui gambar, animasi, atau suara

1. Ganti berkas di folder `aset/`. Pertahankan jalur dan nama berkas jika masih memakai referensi yang sama. Untuk lembar sprite dengan ukuran atau jumlah frame baru, sesuaikan juga pemotongan frame dan animasi di Godot.
2. Naikkan `version/code` di `export_presets.cfg` untuk setiap distribusi, misalnya dari 1 ke 2. Sesuaikan `version/name` dari 0.1.0 ke 0.1.1.
3. Impor dan ekspor ulang. Perintah berikut untuk APK uji di Mac yang sudah memiliki Godot 4.7.2, template Android, JDK dan Android SDK.

```sh
cd "$HOME/Documents/trash-hunter"
godot="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$godot" --headless --import &&
"$godot" --headless --export-debug Android "$HOME/Downloads/Trash-Hunter-update.apk"
```

4. Kirim APK ke HP, buka dan pilih **Update**. Pertahankan ID aplikasi `com.amrullahhengker717.trashhunter` dan kunci penandatanganan yang sama. Jangan hapus aplikasi atau data jika ingin mempertahankan profil lokal di `user://patroli.cfg`. Jika Android menolak pembaruan, periksa ID aplikasi, sertifikat dan kode versi terlebih dahulu.

Semua aset dikemas di APK ini. Pemain tetap bisa bermain offline. Git push hanya memperbarui repositori. Pembaruan lewat Google Play memerlukan distribusi rilis tersendiri. Gunakan kunci rilis tetap sebelum membagikan versi publik. APK uji dengan sertifikat berbeda tidak bisa diperbarui langsung ke versi tersebut. Simpan kunci dan kredensial di luar repositori.

Baca [aturan pembaruan Android](https://developer.android.com/google/play/app-updates) dan [panduan ekspor Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html).

## Coba kontrol di Mac

Tambahkan `-- --sentuh` sesudah opsi Godot untuk mencoba gestur dengan mouse. Untuk pengujian otomatis dua jari, jalankan dari folder proyek setelah impor.

```sh
"$HOME/Downloads/Godot.app/Contents/MacOS/Godot" --headless --fixed-fps 60 --quit-after 1600 res://adegan/test_sentuh.tscn -- --sentuh
```

Tes berhasil bila log memuat `SENTUH_OK` tanpa kesalahan skrip.
