import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../../psychoeducation/views/psychoeducation_view.dart';
import '../../psychoeducation/controllers/psychoeducation_controller.dart';
import '../../exposure/views/exposure_view.dart';
import '../../exposure/controllers/exposure_controller.dart';
import '../../progress/views/progress_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  // Memeriksa apakah BottomNavigationBar & FAB harus disembunyikan (saat bukan halaman utama/tab utama)
  bool _shouldHideShell() {
    // 1. Sembunyikan jika sedang membaca modul psikoedukasi detail
    try {
      final psychoCtrl = Get.find<PsychoeducationController>();
      if (psychoCtrl.selectedModule != null) {
        return true;
      }
    } catch (_) {}

    // 2. Sembunyikan jika sedang berada pada langkah sub-proses latihan paparan (pre-suds, active, post-suds, completed)
    try {
      final exposureCtrl = Get.find<ExposureController>();
      if (exposureCtrl.rxStep.value != ExposureStep.selection) {
        return true;
      }
    } catch (_) {}

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hideShell = _shouldHideShell();
      return Scaffold(
        extendBody:
            true, // Memungkinkan konten scroll di bawah floating bottom navbar
        backgroundColor: const Color(0xFFFFF9F5), // Soothing premium warm cream
        body: IndexedStack(
          index: controller.tabIndex.value,
          children: [
            _buildHomeContent(context),
            const PsychoeducationView(),
            const ExposureView(),
            const ProgressView(),
          ],
        ),
        bottomNavigationBar: hideShell
            ? null
            : Container(
                color: Colors.transparent, // Background luar navbar transparan
                padding: const EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  20,
                ), // Memberikan jarak mengambang
                child: Container(
                  height: 66,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2C4A4A).withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFF2C4A4A).withValues(alpha: 0.04),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(0, 'Beranda', Icons.home_rounded),
                      _buildNavItem(1, 'Edukasi', Icons.menu_book_rounded),
                      _buildNavItem(2, 'Latihan', Icons.explore_rounded),
                      _buildNavItem(3, 'Progres', Icons.bar_chart_rounded),
                    ],
                  ),
                ),
              ),
        floatingActionButton: hideShell
            ? null
            : Padding(
                padding: const EdgeInsets.only(
                  bottom: 16,
                ), // Disesuaikan tingginya dengan floating navbar
                child: FloatingActionButton(
                  onPressed: () => Get.toNamed('/panic-mode'),
                  backgroundColor: const Color(
                    0xFFD1553B,
                  ), // Premium terracotta sunset to match theme
                  elevation: 6,
                  shape: const CircleBorder(),
                  child: const Icon(
                    Icons.warning_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
      );
    });
  }

  // Helper pembuat Nav Item Kustom dengan Desain Floating Pill Modern
  Widget _buildNavItem(int index, String label, IconData iconData) {
    final isSelected = controller.tabIndex.value == index;
    return GestureDetector(
      onTap: () => controller.changeTab(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE2EFEF)
              : Colors.transparent, // Soft calming teal pill background
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              iconData,
              size: 20,
              color: isSelected ? const Color(0xFF2C4A4A) : Colors.grey[500],
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C4A4A),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Tampilan halaman Beranda Utama dengan Desain Premium Minimalis
  Widget _buildHomeContent(BuildContext context) {
    return Scaffold(
      extendBody: true, // Memungkinkan konten meluncur di bawah area bottom
      backgroundColor: const Color(0xFFFFF9F5), // Soothing premium warm cream
      appBar: AppBar(
        title: const Text(
          'Serenova',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Color(0xFF2C4A4A),
            fontSize: 22,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.account_circle_rounded,
              color: Color(0xFF2C4A4A),
              size: 28,
            ),
            onPressed: () => _showAccountSheet(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom:
            false, // Menghilangkan penghalang aman bawah agar transparansi mengalir penuh
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            24,
            12,
            24,
            110,
          ), // Padding bawah ekstra agar tidak tertutup floating navbar
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AREA PENYAMBUTAN HANGAT & PRIVAT
              const Text(
                'Selamat Datang',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C4A4A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Face Fear Peacefully • Mari latih pikiran Anda secara bertahap dan tenang hari ini.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // RINGKASAN DATA STATISTIK BERWARNA PASTEL PREMIUM
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0E6), // Soft peach base
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFCDACD).withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF8B6F65,
                            ).withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TOTAL SESI',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8B6F65),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${controller.getTotalSessions()} Selesai',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C4A4A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFFE2EFEF,
                        ), // Soft calming teal base
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF5CA3A3).withValues(alpha: 0.2),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF2C4A4A,
                            ).withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'LEVEL TERBUKA',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4A6B6B),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Level ${controller.getHighestLevelOpen()} Terbuka',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C4A4A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // PINTASAN MENU UTAMA
              const Text(
                'Pilih Menu Latihan & Pembelajaran',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C4A4A),
                ),
              ),
              const SizedBox(height: 12),

              // 1. Kartu Psikoedukasis
              _buildShortcutCard(
                title: 'Modul Psikoedukasi',
                description:
                    'Membaca informasi ilmiah mengenai fobia. Wajib baca sebelum memulai latihan paparan.',
                actionLabel: 'BACA MODUL',
                onTap: () => controller.changeTab(1),
              ),
              const SizedBox(height: 24),

              // 2. Kartu Latihan Paparan 360
              _buildShortcutCard(
                title: 'Latihan Paparan 360°',
                description:
                    'Latih toleransi kecemasan Anda secara mandiri melalui visualisasi interaktif 3D 360° yang aman.',
                actionLabel: 'MULAI SESI',
                onTap: () => controller.changeTab(2),
              ),
              const SizedBox(height: 12),

              // PINTASAN PANIC MODE - DARURAT (1 KETUKAN SAJA)
              GestureDetector(
                onTap: () => Get.toNamed('/panic-mode'),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFE87E67), // Rich warm sunset terracotta
                        Color(0xFFD1553B), // Beautiful alert dark salmon
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD1553B).withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BANTUAN SEGERA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: Colors.white70,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'MODE PANIK (PANIC MODE)',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Mengalami cemas hebat saat ini? Ketuk di sini untuk panduan pernapasan penstabil denyut jantung instan tanpa koneksi internet.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white70,
                          height: 1.45,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        'KETUK UNTUK BANTUAN DARURAT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Helper pembuat pintasan modul dengan style premium
  Widget _buildShortcutCard({
    required String title,
    required String description,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C4A4A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C4A4A),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2C4A4A).withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== FITUR AKUN CUSTOM BOTTOM SHEET ====================

  // Menampilkan bottom sheet informasi akun kustom dengan estetika premium
  void _showAccountSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFFF9F5), // Soothing premium warm cream
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 42,
                height: 5,
                margin: const EdgeInsets.only(bottom: 24, top: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              // Bagian Header Profil (Dummy)
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(
                      0xFFD1553B,
                    ).withValues(alpha: 0.12),
                    child: const Icon(
                      Icons.spa_rounded, // Beautiful calming lotus emblem
                      color: Color(0xFFD1553B),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pengguna Suportif',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C4A4A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'pengguna.suportif@gmail.com',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Badge Status Keanggotaan
              Align(
                alignment: Alignment.centerLeft,
                child: Obx(
                  () => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: controller.isPremium
                          ? const Color(0xFFFFF7E6) // Calming soft gold base
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: controller.isPremium
                            ? const Color(0xFFFFC04D).withValues(alpha: 0.6)
                            : Colors.grey.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          controller.isPremium
                              ? Icons.stars_rounded
                              : Icons.person_rounded,
                          size: 14,
                          color: controller.isPremium
                              ? const Color(0xFFD4AF37)
                              : Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          controller.isPremium
                              ? 'SUNDANESE PREMIUM ⭐'
                              : 'PENGGUNA GRATIS',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: controller.isPremium
                                ? const Color(0xFFB38600)
                                : Colors.grey[600],
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 20),

              // SEKSI PREMIUM (PROMO ATAU AKTIF)
              Obx(() {
                final isPremium = controller.isPremium;
                if (!isPremium) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFE87E67), // Sunset pink/orange
                          Color(0xFFD1553B), // Terracotta orange
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD1553B).withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.stars_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'SUPORTIF PREMIUM',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Rp 75.000/bln',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Atasi Fobia & Cemas Maksimal',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sembuhkan kecemasan Anda dengan bantuan fitur teraputik terlengkap:',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.8),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildBenefitRow(
                          Icons.check_circle_rounded,
                          'Akses latihan intensitas sedang & tinggi (Level 2 & 3)',
                        ),
                        const SizedBox(height: 6),
                        _buildBenefitRow(
                          Icons.check_circle_rounded,
                          'Grafik analitik & pemantauan SUDS lengkap',
                        ),
                        const SizedBox(height: 6),
                        _buildBenefitRow(
                          Icons.check_circle_rounded,
                          'Rencana klinis offline-first mandiri',
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => _simulateUpgradeProcess(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFFD1553B),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 2,
                            ),
                            child: const Text(
                              'Aktifkan Premium Sekarang',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFC04D).withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFFFFC04D,
                          ).withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.stars_rounded,
                          color: Color(0xFFD4AF37),
                          size: 42,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Fitur Premium Aktif!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C4A4A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Terima kasih telah berlangganan. Semua level latihan dan grafik analitik progres kini dapat Anda gunakan sepuasnya.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () async {
                            await controller.togglePremium();
                            Get.snackbar(
                              'Mode Pengujian',
                              'Kembali ke status Pengguna Gratis (Free).',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: const Color(0xFF2C4A4A),
                              colorText: Colors.white,
                              borderRadius: 12,
                              margin: const EdgeInsets.all(16),
                            );
                          },
                          child: const Text(
                            'Matikan Premium (Simulasi Uji)',
                            style: TextStyle(
                              color: Color(0xFFD1553B),
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              }),

              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // OPSI RUJUKAN PROFESIONAL & LAYANAN DARURAT
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.withValues(alpha: 0.08),
                  ),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE2EFEF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.medical_services_rounded,
                      color: Color(0xFF2C4A4A),
                      size: 22,
                    ),
                  ),
                  title: const Text(
                    'Rujukan Profesional & Layanan Darurat',
                    style: TextStyle(
                      color: Color(0xFF2C4A4A),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    'Hubungi Healing 119, Into The Light, dan layanan konseling psikologi berlisensi.',
                    style: TextStyle(fontSize: 10.5, color: Colors.grey[600]),
                  ),
                  onTap: () {
                    Get.back(); // Tutup bottom sheet
                    Get.toNamed('/referral');
                  },
                ),
              ),

              const SizedBox(height: 12),

              // OPSI HAPUS DATA APLIKASI
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.withValues(alpha: 0.08),
                  ),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_forever_rounded,
                      color: Colors.redAccent,
                      size: 22,
                    ),
                  ),
                  title: const Text(
                    'Hapus Seluruh Data Aplikasi',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    'Mengatur ulang semua progres fobia & menghapus log riwayat sesi Anda.',
                    style: TextStyle(fontSize: 10.5, color: Colors.grey[600]),
                  ),
                  onTap: () => _showDeleteConfirmation(context),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Row Benefit Premium Kustom
  Widget _buildBenefitRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white, size: 14),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              color: Colors.white,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  // Menampilkan proses loading simulasi pembayaran / aktivasi premium
  void _simulateUpgradeProcess(BuildContext context) {
    Get.dialog(
      const Center(
        child: Card(
          color: Colors.white,
          shape: CircleBorder(),
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD1553B)),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    // Simulasi loading selama 1.2 detik
    Future.delayed(const Duration(milliseconds: 1200), () async {
      Get.back(); // Tutup loading dialog
      await controller.togglePremium(); // Aktifkan premium

      // Tampilkan dialog sukses premium yang mewah
      Get.dialog(
        AlertDialog(
          backgroundColor: const Color(0xFFFFF9F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Column(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF5CA3A3),
                size: 54,
              ),
              SizedBox(height: 12),
              Text(
                'Selamat! Akun Premium Aktif',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF2C4A4A),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Text(
            'Selamat datang di Suportif Premium! Akses penuh ke Level 2 & 3 untuk semua fobia dan grafik analitik lengkap kini telah terbuka secara permanen.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              height: 1.45,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () {
                Get.back(); // Tutup sukses dialog
                Get.back(); // Tutup bottom sheet
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C4A4A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Mulai Eksplorasi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    });
  }

  // Menampilkan dialog konfirmasi ganda sebelum menghapus seluruh database
  void _showDeleteConfirmation(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFFFFF9F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
            SizedBox(width: 8),
            Text(
              'Hapus Semua Data?',
              style: TextStyle(
                color: Color(0xFF2C4A4A),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(
          'Tindakan ini akan menghapus semua riwayat sesi latihan dan mengatur ulang seluruh tingkat level fobia Anda kembali ke Level 1. Tindakan ini TIDAK BISA DIBATALKAN!',
          style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(), // Batal
            child: Text(
              'Batal',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // Tutup dialog konfirmasi
              Get.back(); // Tutup bottom sheet akun

              // Tampilkan progress loading sebentar
              Get.dialog(
                const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFD1553B),
                    ),
                  ),
                ),
                barrierDismissible: false,
              );

              await Future.delayed(const Duration(milliseconds: 600));
              await controller.clearAllData();
              Get.back(); // Tutup loading

              // Tampilkan snackbar sukses
              Get.snackbar(
                'Data Dihapus',
                'Seluruh data sesi latihan & progres Anda berhasil dibersihkan!',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFFD1553B),
                colorText: Colors.white,
                borderRadius: 12,
                margin: const EdgeInsets.all(16),
                icon: const Icon(
                  Icons.delete_sweep_rounded,
                  color: Colors.white,
                ),
                duration: const Duration(seconds: 3),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text(
              'Ya, Hapus Semua',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
