import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/referral_controller.dart';

class ReferralView extends GetView<ReferralController> {
  const ReferralView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F7F7),
      appBar: AppBar(
        title: const Text(
          'Rujukan Profesional',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C4A4A),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // BOX DISCLAIMER MEDIS UTAMA
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PERINGATAN MEDIS & DISCLAIMER',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.redAccent,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Aplikasi ini dirancang murni sebagai alat bantu suportif (support tool) mandiri luring dan bersifat non-diagnostik. Aplikasi ini TIDAK menggantikan peran dokter, psikolog klinis, psikiater, maupun terapi medis formal lainnya.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.red[900],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Hubungi Bantuan Darurat Segera',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C4A4A),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Jika Anda mengalami krisis mental atau pikiran melukai diri sendiri:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),

              // KARTU LAYANAN DARURAT: Layanan SEJIWA
              _buildReferralCard(
                title: 'Layanan SEJIWA (Hotline Kemenkes 119 Ext. 8)',
                subtitle: 'Layanan Darurat Kementerian Kesehatan RI',
                description:
                    'Pusat panggilan darurat resmi pertolongan pertama krisis kesehatan jiwa dan pencegahan tindakan melukai diri nasional yang bebas biaya dan diakses 24 jam.',
                actionText: 'HUBUNGI HOTLINE: 119',
                color: Colors.redAccent,
                url: 'tel:119',
              ),

              const SizedBox(height: 12),

              // KARTU RUJUKAN: Healing119
              _buildReferralCard(
                title: 'Healing 119',
                subtitle: 'Layanan Kesehatan Mental & Pencegahan Bunuh Diri',
                description:
                    'Portal resmi informasi rujukan kesehatan jiwa dan pencegahan bunuh diri nasional untuk bantuan darurat.',
                actionText: 'KUNJUNGI: HEALING119.ID',
                color: Colors.redAccent,
                url: 'https://www.healing119.id/',
              ),

              const SizedBox(height: 32),

              // TOMBOL KEMBALI KE BERANDA (PREMIUM STYLE)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => Get.offAllNamed('/home'),
                  icon: const Icon(Icons.home_rounded, color: Colors.white),
                  label: const Text(
                    'Kembali ke Beranda',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5CA3A3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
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

  // Helper pembuat kartu rujukan profesional
  Widget _buildReferralCard({
    required String title,
    required String subtitle,
    required String description,
    required String actionText,
    required Color color,
    String? url,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: InkWell(
        onTap: url != null
            ? () async {
                try {
                  final Uri uri = Uri.parse(url);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    Get.snackbar(
                      'Gagal Membuka Link',
                      'Tidak dapat membuka $url',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.redAccent,
                      colorText: Colors.white,
                    );
                  }
                } catch (e) {
                  debugPrint("Error launching url: $e");
                }
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C4A4A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    actionText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                      letterSpacing: 1,
                    ),
                  ),
                  Icon(
                    url != null && url.startsWith('tel:')
                        ? Icons.phone_in_talk_rounded
                        : Icons.open_in_new_rounded,
                    size: 14,
                    color: color,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
