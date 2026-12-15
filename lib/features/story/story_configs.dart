import '../../modules/ar/astorya_ar.dart';
import '../../modules/webar/webar.dart';

/// Sumber data semua cerita, satu konfigurasi per halaman.
///
/// Modul AR ([AstoryaArView]) sengaja TETAP generik: satu widget + satu
/// controller dipakai semua halaman. Yang berbeda antar halaman hanya data
/// di file ini (marker, video, VO, BGM, subtitle), jadi menambah halaman
/// baru = menambah satu `ArStoryConfig` di sini, bukan membuat layar baru.
///
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (_) => AstoryaArView(config: StoryConfigs.page2)),
/// );
/// ```
abstract final class StoryConfigs {
  // ----------------------------------------------------------- aset umum ---

  /// Plane UV-mapped yang dipakai mode "video model"
  /// (native: quad GL per-frame; WebAR: tekstur meshplane.glb).
  static const String plane = 'assets/models/meshplane.glb';

  /// BGM dipakai bersama oleh semua halaman.
  static const String bgm = 'assets/audio/bgm/bgm1.mp3';

  // -------------------------------------------------------------- halaman ---

  /// Halaman 1 - marker A4 versi 1 (landscape 3508x2480).
  static const String page1Marker = 'assets/images/a4_1.png';
  static const String page1Video = 'assets/videos/pg1.mp4';
  static const String page1Voiceover = 'assets/audio/vo/page1-english.wav';

  /// Halaman 2 - marker A4 versi 2 (landscape 3508x2480).
  static const String page2Marker = 'assets/images/a4_2.png';
  static const String page2Video = 'assets/videos/pg2.mp4';

  /// Voiceover halaman 2 (durasi ±16,7 detik).
  static const String page2Voiceover = 'assets/audio/vo/page2-english.mp3';

  // ------------------------------------------------------------ subtitle ----

  /// Subtitle halaman 1, disalin dari `assets/srt/page1-english.srt`
  /// (file .srt tidak dibaca otomatis oleh app - setiap ubah .srt wajib
  /// salin ulang ke sini lalu rebuild).
  ///
  /// Sinkron ke posisi Voiceover, jadi hanya tampil pada config yang mengisi
  /// `voiceoverUrl`. Rentang waktu harus sama dengan .srt.
  static const List<SubtitleCue> page1Subtitles = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 6.0,
      id: 'Di Hutan Dendaka yang indah,\nSinta melihat kijang emas yang berkilau.',
      en: 'In the beautiful Dendaka Forest,\nSinta saw dazzling golden deer.',
    ),
    SubtitleCue(
      start: 6.0,
      end: 8.36,
      id: 'Dia meminta Rama untuk menangkapnya.',
      en: 'She asked Rama to catch it for her.',
    ),
    SubtitleCue(
      start: 8.36,
      end: 14.16,
      id: 'Demi membahagiakan istrinya, Rama masuk jauh ke dalam\n'
          'hutan gelap untuk mengejar kijang emas itu.',
      en: 'To make his wife happy, Rama went deep into\n'
          'the dark forest to chase the golden deer',
    ),
  ];

  /// Subtitle halaman 2, disalin dari `assets/srt/page2-english.srt`.
  ///
  /// Teks Indonesia masih terjemahan draf - sesuaikan bila naskah resmi
  /// berbeda, dan jaga rentang waktu tetap sama dengan .srt.
  static const List<SubtitleCue> page2Subtitles = <SubtitleCue>[
    SubtitleCue(
      start: 0.44,
      end: 4.67,
      id: 'Sebelum pergi mencari Rama, Laksmana merasa khawatir,',
      en: 'Before leaving to find Rama, Laksmana felt worry,',
    ),
    SubtitleCue(
      start: 4.68,
      end: 10.87,
      id: 'ia menggambar lingkaran pelindung magis di sekeliling Sinta.\n'
          '"Tolong tetap di dalam lingkaran ini,',
      en: 'he drew a magical protective circle around Sinta.\n'
          '"Please stay inside the circle,',
    ),
    SubtitleCue(
      start: 10.88,
      end: 16.71,
      id: 'adikku, kamu akan aman dari bahaya apa pun!"\n'
          'pesan Laksmana sebelum ia pergi.',
      en: 'sister, you will be safe from any harm!"\n'
          'Laksmana advised before he left.',
    ),
  ];

  // --------------------------------------------------------------- config ---

  /// Cerita 1: video 3D + VO + BGM - video ditempel pada plane di atas
  /// marker (native: quad GL per-frame; WebAR: tekstur meshplane.glb).
  /// Tracking beneran, bukan overlay widget.
  static final ArStoryConfig page1 = ArStoryConfig(
    markerImagePath: page1Marker,
    voiceoverUrl: page1Voiceover,
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: page1Video,
    modelVideoRotation: 180,
    videoMuted: true, // audio video dibisukan, suara dari Voiceover.
    videoLoop: true,
    subtitles: page1Subtitles,
  );

  /// Cerita 2: video 3D + VO + BGM, dengan BGM yang sama seperti halaman 1.
  ///
  /// Marker halaman 2 dicetak dengan orientasi yang sama seperti halaman 1,
  /// jadi [ArStoryConfig.modelVideoRotation] memakai 180. Bila video tampak
  /// miring/terbalik di atas kertas, ubah ke 0/90/180/270.
  static final ArStoryConfig page2 = ArStoryConfig(
    markerImagePath: page2Marker,
    voiceoverUrl: page2Voiceover,
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: page2Video,
    modelVideoRotation: 180,
    videoMuted: true,
    videoLoop: true,
    subtitles: page2Subtitles,
  );

  // ------------------------------------------------------- varian uji coba ---

  /// Video overlay halaman 1 TANPA audio (VO & BGM sengaja dikosongkan).
  /// Berguna buat test murni video/marker tanpa ribet nyiapin suara.
  static final ArStoryConfig videoOnly = ArStoryConfig(
    markerImagePath: page1Marker,
    // voiceoverUrl & bgmUrl tidak diisi -> cerita tetap jalan (hening).
    videoPath: page1Video,
    videoWidthFraction: 0.82,
    videoMuted: true,
    videoLoop: true,
    subtitles: page1Subtitles,
  );

  /// Plane 3D mentah (tanpa video) + VO & BGM.
  static final ArStoryConfig modelOnly = ArStoryConfig(
    markerImagePath: page1Marker,
    voiceoverUrl: page1Voiceover,
    bgmUrl: bgm,
    modelPath: plane,
    modelScale: 1.0,
    modelLift: 0.02,
    subtitles: page1Subtitles,
  );

  /// Mode WebAR (MindAR di WebView) untuk halaman 1.
  ///
  /// Halaman 2 belum punya varian WebAR: `assets/webar/targets.mind` masih
  /// hanya berisi marker `a4_1.png`. Setelah dikompilasi ulang dengan
  /// `a4_2.png` (dan `addAnchor(1)` ditambahkan di `index.html`), buat
  /// `WebArConfig(story: page2)` di sini.
  static final WebArConfig webAr = WebArConfig(story: page1);
}
