import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../controllers/panic_mode_controller.dart';

class PanicModeView extends GetView<PanicModeController> {
  const PanicModeView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.stopBreathing();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF9F5), // Soothing premium warm cream
        appBar: AppBar(
          title: const Text(
            'Mode Panik (Panic Mode)',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF2C4A4A)),
            onPressed: () {
              controller.stopBreathing();
              Get.back();
            },
          ),
        actions: [
          Obx(() => IconButton(
            icon: Icon(
              controller.isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: const Color(0xFF2C4A4A),
              size: 24,
            ),
            onPressed: () => controller.toggleMute(),
            tooltip: controller.isMuted ? 'Aktifkan Suara' : 'Matikan Suara',
          )),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  children: [
                    const Text(
                      'Tenangkan pikiran Anda secara perlahan menggunakan metode pernapasan taktis di bawah ini.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),

                    // TAB PEMILIHAN TEKNIK (PILLS)
                    Obx(() => Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _buildTechniqueTab('Box Breathing', controller.selectedTechnique == 'Box Breathing'),
                          _buildTechniqueTab('Pernapasan 4-7-8', controller.selectedTechnique == 'Pernapasan 4-7-8'),
                        ],
                      ),
                    )),

              const Spacer(),

                    Obx(() {
                      if (controller.selectedTechnique == 'Pernapasan 4-7-8') {
                        if (controller.videoError.isNotEmpty) {
                          return Container(
                            height: 200,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 40),
                                const SizedBox(height: 8),
                                const Text(
                                  'Gagal memuat video latihan',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C4A4A)),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  controller.videoError,
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 12),
                                TextButton.icon(
                                  onPressed: () => controller.retryVideoInit(),
                                  icon: const Icon(Icons.refresh_rounded, size: 16),
                                  label: const Text('Coba Lagi'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFF5CA3A3),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        if (!controller.rxIsVideoInitialized.value) {
                          return Container(
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5CA3A3)),
                              ),
                            ),
                          );
                        }

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: AspectRatio(
                            aspectRatio: controller.videoController!.value.aspectRatio,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                VideoPlayer(controller.videoController!),
                                // Glassmorphic/dark overlay when not active
                                if (!controller.isActive)
                                  Container(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    child: Center(
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF5CA3A3),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 36,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }

                      return _BreathingCircle(
                        isActive: controller.isActive,
                        phase: controller.currentPhase,
                        secondsRemaining: controller.phaseSeconds,
                        phaseName: controller.getPhaseNameString(),
                      );
                    }),

              const Spacer(),

                    Obx(() => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Column(
                        key: ValueKey(controller.currentPhase),
                        children: [
                          Text(
                            controller.getInstructionText(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2C4A4A),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          if (controller.isActive)
                            Text(
                              controller.selectedTechnique == 'Box Breathing'
                                  ? 'Pola: Tarik (4s) → Tahan (4s) → Hembus (4s) → Tahan (4s)'
                                  : 'Pola: Tarik (4s) → Tahan (7s) → Hembus (8s)',
                              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                            ),
                        ],
                      ),
                    )),

                    const SizedBox(height: 16),

                    Obx(() {
                      final isActive = controller.isActive;
                      return SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (isActive) {
                              controller.stopBreathing();
                            } else {
                              controller.startBreathing();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isActive ? Colors.grey[600] : const Color(0xFF5CA3A3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 3,
                          ),
                          child: Text(
                            isActive ? 'Hentikan Latihan' : 'Mulai Bernapas',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildTechniqueTab(String name, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.setTechnique(name),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF5CA3A3) : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          alignment: Alignment.center,
          child: Text(
            name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xFF2C4A4A),
            ),
          ),
        ),
      ),
    );
  }
}

class _BreathingCircle extends StatefulWidget {
  final bool isActive;
  final BreathingPhase phase;
  final int secondsRemaining;
  final String phaseName;

  const _BreathingCircle({
    required this.isActive,
    required this.phase,
    required this.secondsRemaining,
    required this.phaseName,
  });

  @override
  State<_BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<_BreathingCircle> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(covariant _BreathingCircle oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.isActive) {
      _animController.stop();
      _animController.value = 0.3;
      return;
    }

    if (oldWidget.phase != widget.phase || oldWidget.isActive != widget.isActive) {
      switch (widget.phase) {
        case BreathingPhase.inhale:
          _animController.duration = Duration(seconds: widget.secondsRemaining);
          _animController.forward(from: _animController.value);
          break;
        case BreathingPhase.hold:
        case BreathingPhase.holdPost:
          _animController.stop();
          break;
        case BreathingPhase.exhale:
          _animController.duration = Duration(seconds: widget.secondsRemaining);
          _animController.reverse(from: _animController.value);
          break;
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        final scale = _scaleAnimation.value;
        return Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 140 + (80 * scale),
                height: 140 + (80 * scale),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF5CA3A3).withValues(alpha: 0.08),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5CA3A3).withValues(alpha: 0.15),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              ),

              Container(
                width: 140 + (40 * scale),
                height: 140 + (40 * scale),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF5CA3A3).withValues(alpha: 0.12),
                  border: Border.all(
                    color: const Color(0xFF5CA3A3).withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
              ),

              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF5CA3A3).withValues(alpha: 0.85),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2C4A4A).withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.isActive ? widget.secondsRemaining.toString() : 'Ready',
                      style: TextStyle(
                        fontSize: widget.isActive ? 44 : 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (widget.isActive) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.phaseName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white70,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
