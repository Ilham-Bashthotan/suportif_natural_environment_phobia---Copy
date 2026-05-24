<p align="center">
  <img src="screenshots/.." alt="Suportif Logo" width="120"/>
</p>

<h1 align="center">Suportif (Natural Environment Phobia Support)</h1>

<p align="center">
  Aplikasi pendukung terapi mandiri berbasis Flutter untuk membantu meredakan kecemasan dan mengatasi fobia lingkungan alam (Natural Environment Phobia).
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Android-green?style=flat-square&logo=android" alt="Platform"/>
  <img src="https://img.shields.io/badge/Language-Dart-blue?style=flat-square&logo=dart" alt="Language"/>
  <img src="https://img.shields.io/badge/UI-Flutter%20Material%203-teal?style=flat-square&logo=flutter" alt="UI"/>
  <img src="https://img.shields.io/badge/Local%20Database-Hive-orange?style=flat-square" alt="Local Database"/>
  <img src="https://img.shields.io/badge/State%20Management-GetX-lightblue?style=flat-square" alt="State Management"/>
  <img src="https://img.shields.io/badge/Min%20SDK-21-brightgreen?style=flat-square" alt="Min SDK"/>
</p>

---

## Daftar Isi

- [Deskripsi Aplikasi](#deskripsi-aplikasi)
- [Fitur Utama](#fitur-utama)
- [Teknologi yang Digunakan](#teknologi-yang-digunakan)
- [Screenshot Aplikasi](#screenshot-aplikasi)
- [Cara Menjalankan Aplikasi](#cara-menjalankan-aplikasi)
- [Download APK](#download-apk)

---

## Deskripsi Aplikasi

**Suportif** adalah aplikasi terapi mandiri (supportive self-therapy tool) yang dirancang khusus untuk mendampingi penderita fobia lingkungan alam (seperti fobia ketinggian/acrophobia, fobia air/aquaphobia, fobia hutan/hylophobia, dan lainnya).

Melalui perpaduan psikoedukasi ilmiah, visualisasi desensitisasi interaktif 360 derajat, latihan pernapasan taktis darurat, dan pencatatan grafik kemajuan kecemasan, aplikasi ini menjadi asisten pemulihan kesehatan mental yang aman, intuitif, dan selalu siap sedia di saku Anda.

### Tujuan Pembuatan

Aplikasi ini dibuat dengan tujuan:

1. **Edukasi Ilmiah Terarah:** Membantu pengguna mengenali gejala fisik dan mekanisme alami tubuh saat dihadapkan dengan fobia melalui modul psikoedukasi terstruktur.
2. **Terapi Paparan Mandiri yang Aman:** Menyediakan media latihan paparan fobia (_exposure therapy_) berbasis visualisasi foto 3D 360° interaktif menggunakan sensor giroskop yang aman dan dapat dikontrol penuh oleh pengguna.
3. **Pereda Kepanikan Instan:** Menyediakan alat darurat (_Panic Mode_) yang membimbing pernapasan taktis (Box Breathing & Pola 4-7-8) melalui suara pemandu lokal dan denyut aura visual untuk menstabilkan detak jantung saat serangan kecemasan melanda.
4. **Pemantauan Perkembangan Kesehatan & Gating Premium:** Membantu pengguna memantau penurunan tingkat kecemasan fobia secara persisten melalui grafik statistik riwayat sesi latihan (dengan filter glassmorphism premium bagi pengguna gratis sebagai bagian dari strategi freemium).
5. **Kontrol Privasi & Akses Offline Mutlak:** Semua data latihan tersimpan secara aman di database lokal (_Hive_) tanpa otentikasi eksternal. Pengguna memegang kendali penuh atas datanya dengan opsi **Hapus Seluruh Data Aplikasi** secara permanen langsung dari menu Akun, menjamin privasi mutlak dan fungsionalitas luring penuh di lokasi alam terbuka.

---

## Fitur Utama

| No  | Fitur                               | Deskripsi                                                                                                                                                                              |
| --- | ----------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | **Beranda (Dashboard)**             | Pusat navigasi utama yang bersih dan modern, menyajikan ringkasan singkat progres, pintasan cepat ke modul terapi, serta tombol darurat Panic Mode.                                    |
| 2   | **Modul Psikoedukasi**              | Pembelajaran fobia ilmiah terstruktur (Penjelasan, Gejala Fisik, Reaksi Tubuh, dan Manajemen Mandiri) dengan visualisasi kartu bacaan bebas tanda kurung siku yang minimalis.          |
| 3   | **Latihan Paparan 360°**            | Simulasi terapi desensitisasi menggunakan media 360° interaktif yang digerakkan giroskop/sentuhan. Pengguna mengevaluasi tingkat kecemasan (skala SUDS) sebelum dan sesudah sesi.      |
| 4   | **Mode Panik (Tactical Breathing)** | Panduan pernapasan darurat (Box Breathing & Pernapasan 4-7-8) dengan **tombol suara aktif/senyap reaktif di AppBar** serta denyut aura pernapasan bebas overflow di semua jenis layar. |
| 5   | **Pelacakan Progres**               | Statistik lengkap riwayat sesi latihan per fobia, penurunan rata-rata skala kecemasan, dan visualisasi grafik garis progres yang interaktif menggunakan `fl_chart`.                    |
| 6   | **Navigasi Pintar & Responsif**     | Sistem navigasi bawah (_Bottom Navigation Bar_) yang otomatis tersembunyi pada halaman detail modul atau layar latihan untuk memaksimalkan fokus visual pengguna.                      |
| 7   | **Fitur Akun & Premium Gating**     | Bottom sheet profil estetik dengan lencana premium, opsi Hapus Data Aplikasi (konfirmasi ganda aman), pembatasan akses level 2 & 3 bagi pengguna gratis, serta efek kaca blur (glassmorphism) interaktif pada grafik progres. |
| 8   | **Splash Screen Beranimasi**        | Layar pembuka berdurasi 3 detik saat pertama kali membuka aplikasi dengan transisi masuk yang mulus (*fade, scale, slide-up*) bernuansa terakota dan calming teal.                     |

---

## Teknologi yang Digunakan

| Komponen                           | Teknologi                                           |
| ---------------------------------- | --------------------------------------------------- |
| **Bahasa Pemrograman**             | Dart                                                |
| **UI Framework**                   | Flutter (Material 3)                                |
| **Arsitektur & State Management**  | GetX (Model-View-Controller / MVC)                  |
| **Penyimpanan Lokal (Database)**   | Hive + Hive Flutter (NoSQL cepat & persisten)       |
| **Visualisasi 3D 360°**            | Panorama Viewer (Giroskop & Kontrol Sentuh)         |
| **Pemutar Audio Lokal**            | Audioplayers (Instruksi panduan suara offline)      |
| **Visualisasi Grafik & Statistik** | FL Chart (Grafik garis riwayat kecemasan responsif) |
| **Preferensi Penyimpanan**         | GetStorage / Hive Box                               |
| **Konfigurasi Android Build**      | Gradle Kotlin DSL (`build.gradle.kts`)              |

---

## Screenshot Aplikasi

### Halaman Utama & Edukasi

|             Beranda (Dashboard)              |               Daftar Modul Edukasi               |                Detail Membaca Modul                |
| :------------------------------------------: | :----------------------------------------------: | :------------------------------------------------: |
| <img src="screenshots/.." width="250"> | <img src="screenshots/.." width="250"> | <img src="screenshots/.." width="250"> |

### Terapi Paparan 360° (Exposure)

|             Pilih Fobia & Evaluasi SUDS              |                     Sesi Aktif 360°                     |                 Hasil Evaluasi Akhir                  |
| :--------------------------------------------------: | :-----------------------------------------------------: | :---------------------------------------------------: |
| <img src="screenshots/.." width="250"> | <img src="screenshots/.." width="250"> | <img src="screenshots/.." width="250"> |

### Mode Panik & Pelacakan Progres

|                  Layar Mode Panik                  |                     Riwayat Latihan                      |             Grafik Progres Penurunan Fobia             |
| :------------------------------------------------: | :------------------------------------------------------: | :----------------------------------------------------: |
| <img src="screenshots/.." width="250"> | <img src="screenshots/.." width="250"> | <img src="screenshots/.." width="250"> |

---

## Cara Menjalankan Aplikasi

### Prasyarat

- **Flutter SDK** versi 3.11.5 atau lebih baru
- **Dart SDK** versi ^3.11.5
- **Android Studio** atau **VS Code** dengan ekstensi Flutter terpasang
- Perangkat fisik Android dengan sensor giroskop (untuk Latihan 360°) atau emulator Android dengan minimum API level 21

### Langkah-langkah Setup

1. **Clone repository**

   ```bash
   git clone https://github.com/...
   cd suportif_natural_environment_phobia
   ```

2. **Bersihkan proyek dan ambil dependensi Flutter**

   ```bash
   flutter clean
   flutter pub get
   ```

3. **Jalankan generator kode Hive (jika diperlukan)**

   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Hubungkan perangkat Android fisik atau jalankan emulator**

5. **Jalankan Aplikasi**

   Klik tombol **Run** di IDE Anda atau gunakan perintah konsol berikut:

   ```bash
   flutter run
   ```

---

## Download APK

Hasil kompilasi siap instal untuk perangkat Android dapat diunduh melalui link berikut:

> **[Download Suportif APK](build/app/outputs/flutter-apk/app-release.apk)**

Atau Anda dapat merilis kompilasi APK Anda secara mandiri dengan menjalankan perintah:

```bash
flutter build apk --release
```

Hasil file APK rilis akan ditemukan pada folder root proyek: `build/app/outputs/flutter-apk/app-release.apk`.
