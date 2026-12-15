import 'package:flutter/material.dart';

import '../../modules/ar/astorya_ar.dart';
import '../../modules/webar/webar.dart';
import 'story_configs.dart';

/// Daftar cerita ASTORYA.
///
/// Halaman ini TIDAK tahu detail AR - cukup memilih [ArStoryConfig] dari
/// [StoryConfigs] lalu me-push [AstoryaArView]. Satu widget AR dipakai
/// untuk semua halaman; konten per halaman ada di `story_configs.dart`.
class StoryListPage extends StatelessWidget {
  const StoryListPage({super.key});

  // -------------------------------------------------------------- handlers --

  /// Mode multi-marker: SEMUA halaman aktif sekaligus dalam satu sesi kamera.
  void _openAllStories(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AstoryaArView.all(configs: StoryConfigs.all),
      ),
    );
  }

  /// Mode satu halaman (marker tunggal) - dipakai untuk uji per halaman.
  void _openStory(BuildContext context, ArStoryConfig config) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AstoryaArView(config: config),
      ),
    );
  }

  void _openWebArStory(BuildContext context, WebArConfig config) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => WebArView(config: config),
      ),
    );
  }

  // ---------------------------------------------------------------- build ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ASTORYA')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Mode utama: semua marker sekaligus ---
          _StoryCard(
            title: 'Mulai · Semua Halaman',
            subtitle: '12 marker aktif bersamaan - scan halaman apa pun '
                'langsung tampil adegannya',
            icon: Icons.center_focus_strong_rounded,
            highlight: true,
            onTap: () => _openAllStories(context),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Uji per halaman',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          // --- Per halaman (1-12) ---
          for (var n = 1; n <= StoryConfigs.all.length; n++) ...[
            _StoryCard(
              pageNumber: n,
              title: 'Halaman $n',
              subtitle: _pageSubtitle(n),
              onTap: () => _openStory(context, StoryConfigs.all[n - 1]),
            ),
            const SizedBox(height: 12),
          ],
          // --- Varian uji coba ---
          _StoryCard(
            title: 'Video Saja (Tanpa Audio)',
            subtitle: 'Test murni video/marker, VO & BGM kosong',
            icon: Icons.videocam_rounded,
            onTap: () => _openStory(context, StoryConfigs.videoOnly),
          ),
          const SizedBox(height: 12),
          _StoryCard(
            title: 'Model 3D',
            subtitle: 'Marker + plane meshplane.glb mentah + VO & BGM',
            icon: Icons.temple_buddhist,
            onTap: () => _openStory(context, StoryConfigs.modelOnly),
          ),
          const SizedBox(height: 12),
          _StoryCard(
            title: 'WebAR (MindAR)',
            subtitle: 'Mode browser: video nempel marker, butuh targets.mind',
            icon: Icons.public_rounded,
            onTap: () => _openWebArStory(context, StoryConfigs.webAr),
          ),
        ],
      ),
    );
  }

  /// Subtitle kartu halaman - nama file mengikuti mapping aset final.
  static String _pageSubtitle(int n) {
    final config = StoryConfigs.all[n - 1];
    final marker = config.markerImageName;
    final video = config.modelVideoPath?.split('/').last ?? '-';
    return 'Marker $marker + $video + VO';
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon,
    this.pageNumber,
    this.highlight = false,
  });

  final String title;
  final String subtitle;
  final IconData? icon;

  /// Bila diisi, avatar menampilkan angka halaman (bukan [icon]).
  final int? pageNumber;

  /// true bila kartu ini tombol utama ("Mulai").
  final bool highlight;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: highlight ? const Color(0xFF2A1F55) : const Color(0xFF151A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: highlight
                    ? const Color(0xFF9B6BFF)
                    : const Color(0xFF7B4BFF),
                child: pageNumber != null
                    ? Text(
                        '$pageNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white54),
            ],
          ),
        ),
      ),
    );
  }
}
