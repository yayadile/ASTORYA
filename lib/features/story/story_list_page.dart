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
          _StoryCard(
            title: 'Halaman 1 · Video 3D + Audio',
            subtitle: 'Marker a4_1 + pg1.mp4 + VO & BGM',
            icon: Icons.looks_one_rounded,
            onTap: () => _openStory(context, StoryConfigs.page1),
          ),
          const SizedBox(height: 12),
          _StoryCard(
            title: 'Halaman 2 · Video 3D + BGM',
            subtitle: 'Marker a4_2 + pg2.mp4 + VO & BGM',
            icon: Icons.looks_two_rounded,
            onTap: () => _openStory(context, StoryConfigs.page2),
          ),
          const SizedBox(height: 12),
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
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFF151A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF7B4BFF),
                child: Icon(icon, color: Colors.white),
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
