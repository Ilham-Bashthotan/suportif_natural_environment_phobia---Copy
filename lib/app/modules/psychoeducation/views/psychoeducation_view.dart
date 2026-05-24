import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/psychoeducation_controller.dart';

class PsychoeducationView extends GetView<PsychoeducationController> {
  const PsychoeducationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Memungkinkan konten meluncur di bawah area bottom
      backgroundColor: const Color(0xFFFFF9F5), // Soothing premium warm cream
      appBar: AppBar(
        title: const Text(
          'Psikoedukasi Fobia',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Obx(() {
          // Tombol back untuk kembali ke daftar modul jika sedang membaca modul
          if (controller.selectedModule != null) {
            return IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF2C4A4A)),
              onPressed: () => controller.selectModule(null),
            );
          }
          return const SizedBox.shrink();
        }),
      ),
      body: Obx(() {
        if (controller.selectedModule == null) {
          return _buildModuleList();
        } else {
          return _buildModuleDetail(controller.selectedModule!);
        }
      }),
    );
  }

  // ================= 1. LAYAR DAFTAR MODUL EDUKASI =================
  Widget _buildModuleList() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 110), // Jarak kosong bawah ekstra agar tidak tertutup navbar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pahami Ketakutan Anda',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
          ),
          const SizedBox(height: 6),
          const Text(
            'Membaca informasi ilmiah mengenai fobia membantu menurunkan tingkat kepanikan pikiran hingga 40%. Pilih modul di bawah ini (wajib baca sebelum memulai latihan paparan):',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // Render Kartu Modul
          ...controller.modules.map((module) {
            return GestureDetector(
              onTap: () => controller.selectModule(module),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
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
                    // Durasi Baca & Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2EFEF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            module['readTime'] ?? '3 Menit Baca',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5CA3A3),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Judul Modul
                    Text(
                      module['title'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C4A4A),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Cuplikan Teks
                    Text(
                      module['description'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ================= 2. LAYAR DETAIL MEMBACA MODUL =================
  Widget _buildModuleDetail(Map<String, String> module) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 110), // Jarak kosong bawah ekstra agar tidak tertutup navbar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Modul
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF5CA3A3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              module['readTime'] ?? '',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            module['title'] ?? '',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C4A4A),
            ),
          ),
          const SizedBox(height: 24),

          // SECTION 1: PENJELASAN FOBIA
          _buildDetailSection(
            title: 'PENJELASAN FOBIA',
            content: module['description'] ?? '',
            sectionColor: const Color(0xFF2C4A4A),
          ),
          const SizedBox(height: 20),

          // SECTION 2: MEKANISME REAKSI TUBUH
          _buildDetailSection(
            title: 'MEKANISME REAKSI TUBUH',
            content: module['reaction'] ?? '',
            sectionColor: const Color(0xFF5CA3A3),
          ),
          const SizedBox(height: 20),

          // SECTION 3: GEJALA FISIK YANG UMUM
          _buildDetailSection(
            title: 'GEJALA FISIK YANG UMUM',
            content: module['symptoms'] ?? '',
            sectionColor: Colors.orange[800]!,
          ),
          const SizedBox(height: 20),

          // SECTION 4: CARA MENGELOLA KECEMASAN SECARA MANDIRI
          _buildDetailSection(
            title: 'CARA MENGELOLA SECARA MANDIRI',
            content: module['management'] ?? '',
            sectionColor: Colors.teal[800]!,
            isHighlighted: true,
          ),

          const SizedBox(height: 40),

          // Tombol Selesai Membaca
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () => controller.selectModule(null),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF5CA3A3), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Selesai & Kembali ke Daftar Modul',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5CA3A3),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Helper Pembuat Section Detail Edukasi
  Widget _buildDetailSection({
    required String title,
    required String content,
    required Color sectionColor,
    bool isHighlighted = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFE2EFEF) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted ? const Color(0xFF5CA3A3) : Colors.grey.withValues(alpha: 0.12),
          width: isHighlighted ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: sectionColor,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF2C4A4A),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
