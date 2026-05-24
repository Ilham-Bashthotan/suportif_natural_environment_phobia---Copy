import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/progress_controller.dart';
import 'dart:ui';
import '../../../data/services/database_service.dart';

class ProgressView extends GetView<ProgressController> {
  const ProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFFFF9F5),
      appBar: AppBar(
        title: const Text(
          'Pelacakan Kemajuan',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110), // Jarak kosong bawah ekstra agar tidak tertutup navbar
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TOMBOL FILTER FOBIA (HORIZONTAL SCROLL LIST)
            const Text(
              'Filter Analisis',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Obx(() => Row(
                children: [
                  _buildFilterTab('Semua', controller.selectedFilter == 'Semua'),
                  _buildFilterTab('Acrophobia', controller.selectedFilter == 'Acrophobia'),
                  _buildFilterTab('Thalassophobia', controller.selectedFilter == 'Thalassophobia'),
                  _buildFilterTab('Astraphobia', controller.selectedFilter == 'Astraphobia'),
                ],
              )),
            ),

            const SizedBox(height: 24),

            // RINGKASAN STATISTIK (3 KOLOM KARTU)
            Obx(() => _buildStatisticsSummary()),

            const SizedBox(height: 24),

            // AREA GRAFIK TREN (LINE CHART)
            const Text(
              'Tren Skor SUDS (Tingkat Kecemasan)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
            ),
            const SizedBox(height: 4),
            const Text(
              'Garis oranye menunjukkan kecemasan sebelum sesi, garis hijau setelah sesi selesai.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Obx(() => _buildTrendChart()),

            const SizedBox(height: 28),

            // DAFTAR RIWAYAT LATIHAN
            const Text(
              'Riwayat Sesi Latihan',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
            ),
            const SizedBox(height: 12),
            Obx(() => _buildHistoryList()),
          ],
        ),
      ),
    );
  }

  // ================= HELPER 1: TAB FILTER FOBIA =================
  Widget _buildFilterTab(String label, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.setFilter(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5CA3A3) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF5CA3A3) : Colors.grey.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF2C4A4A),
          ),
        ),
      ),
    );
  }

  // ================= HELPER 2: PANEL STATISTIK RINGKAS =================
  Widget _buildStatisticsSummary() {
    final activeSessions = controller.getFilteredHistory();
    
    // Perhitungan dinamis
    int totalSesi = activeSessions.length;
    double avgReduction = controller.getAverageReduction();
    
    return Row(
      children: [
        // Total Sesi
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TOTAL SESI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 6),
                Text(
                  '$totalSesi Sesi',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Rata-rata Penurunan SUDS
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('PENURUNAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 6),
                Text(
                  '-${avgReduction.toStringAsFixed(1)} Poin',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF5CA3A3)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ================= HELPER 3: GRAFIK TREN (LINE CHART) =================
  Widget _buildTrendChart() {
    final dbService = Get.find<DatabaseService>();
    final sessions = controller.getFilteredHistory();
    
    if (sessions.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: const Text('Belum ada data sesi fobia ini', style: TextStyle(color: Colors.grey)),
      );
    }

    final chartWidget = Container(
      height: 220,
      padding: const EdgeInsets.only(top: 20, right: 24, left: 10, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 2,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withValues(alpha: 0.1),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < sessions.length) {
                    // Tampilkan label tanggal singkat
                    final date = sessions[index].date;
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        '${date.day}/${date.month}',
                        style: TextStyle(fontSize: 9, color: Colors.grey[600], fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 2,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      value.toInt().toString(),
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.2), width: 1.5),
              left: BorderSide(color: Colors.grey.withValues(alpha: 0.2), width: 1.5),
            ),
          ),
          minX: 0,
          maxX: (sessions.length - 1).toDouble(),
          minY: 1,
          maxY: 10,
          lineBarsData: [
            // Pre-SUDS Line (Oranye)
            LineChartBarData(
              spots: List.generate(
                sessions.length,
                (index) => FlSpot(index.toDouble(), sessions[index].sudsPre.toDouble()),
              ),
              isCurved: true,
              color: Colors.orange[700],
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: false),
            ),
            // Post-SUDS Line (Teal)
            LineChartBarData(
              spots: List.generate(
                sessions.length,
                (index) => FlSpot(index.toDouble(), sessions[index].sudsPost.toDouble()),
              ),
              isCurved: true,
              color: const Color(0xFF5CA3A3),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: false),
            ),
          ],
        ),
      ),
    );

    // Gating for Free Users: Blur visual overlay
    if (!dbService.isPremium) {
      return Stack(
        children: [
          // Blurred background chart
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ShaderMask(
              shaderCallback: (rect) {
                return LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.1), Colors.black.withValues(alpha: 0.15)],
                ).createShader(rect);
              },
              blendMode: BlendMode.dstIn,
              child: chartWidget,
            ),
          ),
          
          // Blur Glassmorphic Overlay
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
                child: Container(
                  color: Colors.white.withValues(alpha: 0.72),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        color: Color(0xFFD1553B),
                        size: 30,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Grafik Tren SUDS Terkunci',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C4A4A),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Upgrade ke Premium untuk membuka visualisasi analisis grafik tingkat kecemasan fobia Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey[600], height: 1.35),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => _simulateUpgradeFromProgress(Get.context!),
                        icon: const Icon(Icons.stars_rounded, size: 14),
                        label: const Text('Upgrade Sekarang', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD1553B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return chartWidget;
  }

  // ================= HELPER 4: DAFTAR RIWAYAT LATIHAN =================
  Widget _buildHistoryList() {
    final dbService = Get.find<DatabaseService>();
    final sessions = controller.getFilteredHistory();

    if (sessions.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 30),
        alignment: Alignment.center,
        child: const Text(
          'Belum ada riwayat sesi latihan',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Tampilkan data riwayat terbalik (dari terbaru ke terlama)
    final reversedSessions = sessions.reversed.toList();

    final listWidget = ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reversedSessions.length,
      itemBuilder: (context, index) {
        final session = reversedSessions[index];
        final sudsReduction = session.sudsPre - session.sudsPost;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.phobiaName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C4A4A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tgl: ${controller.formatDateString(session.date)} | Lvl: ${session.level} | Durasi: ${controller.formatDuration(session.durationSeconds)}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'SUDS: ${session.sudsPre} -> ${session.sudsPost}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C4A4A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Turun $sudsReduction Poin',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5CA3A3),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    // Gating for Free Users: Blur list overlay
    if (!dbService.isPremium) {
      return Stack(
        children: [
          // Blurred list
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ShaderMask(
              shaderCallback: (rect) {
                return LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.05), Colors.black.withValues(alpha: 0.08)],
                ).createShader(rect);
              },
              blendMode: BlendMode.dstIn,
              child: listWidget,
            ),
          ),
          
          // Blur overlay
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
                child: Container(
                  color: Colors.white.withValues(alpha: 0.76),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history_toggle_off_rounded,
                        color: Color(0xFFD1553B),
                        size: 30,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Log Riwayat Lengkap Terkunci',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C4A4A),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Pengguna gratis hanya dapat melihat riwayat ringkas. Upgrade ke Premium untuk log riwayat lengkap.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.35),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return listWidget;
  }

  // ==================== SIMULASI UPGRADE PREMIUM DARI PROGRESS ====================
  void _simulateUpgradeFromProgress(BuildContext context) {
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

    // Simulasi loading 1.2 detik
    Future.delayed(const Duration(milliseconds: 1200), () async {
      Get.back(); // Tutup loading dialog
      final dbService = Get.find<DatabaseService>();
      await dbService.setPremiumStatus(true); // Aktifkan premium

      // Tampilkan dialog sukses premium mewah
      Get.dialog(
        AlertDialog(
          backgroundColor: const Color(0xFFFFF9F5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
            'Selamat datang di Suportif Premium! Semua tingkat level latihan dan grafik analitik riwayat progres Anda kini telah terbuka penuh.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.45),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () {
                Get.back(); // Tutup sukses dialog
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C4A4A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                'Lanjutkan Analisis',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    });
  }
}
