import '../../modules/ar/astorya_ar.dart';
import '../../modules/webar/webar.dart';
import 'story_subtitles.dart';

/// Sumber data semua cerita, satu konfigurasi per halaman (1-12).
///
/// Modul AR ([AstoryaArView]) sengaja TETAP generik: satu widget + satu
/// controller dipakai semua halaman. Yang berbeda antar halaman hanya data
/// di file ini (marker, video, VO, BGM, subtitle), jadi menambah halaman
/// baru = menambah satu `ArStoryConfig` di sini, bukan membuat layar baru.
///
/// Dua cara memakai [AstoryaArView]:
///
/// ```dart
/// // Satu halaman (marker tunggal):
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (_) => AstoryaArView(config: StoryConfigs.page2)),
/// );
///
/// // SEMUA halaman sekaligus (12 marker aktif - scan halaman apa pun
/// // langsung tampil adegannya; media fisik = navigasi):
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (_) => AstoryaArView(configs: StoryConfigs.all)),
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
  //
  // Nama file mengikuti mapping urutan baru:
  //   marker a4_N.jpg <-> video pgN.mp4 <-> VO pageN-english.* <-> SRT pageN
  //
  // `modelVideoRotation: 180` + `modelVideoMirrored: true` dipakai semua
  // halaman: rotasi menyamakan sudut video terhadap kertas cetak, sedangkan
  // mirror membalik sumbu-X agar video tidak tampak kecerminan (konten
  // kebalik kiri-kanan). Ubah per halaman bila hasilnya masih kurang pas.

  /// Halaman 1 - marker A4 `a4_1.jpg`.
  static final ArStoryConfig page1 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_1.jpg',
    voiceoverUrl: 'assets/audio/vo/page1-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg1.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true, // audio video dibisukan, suara dari Voiceover.
    videoLoop: true,
    subtitles: StorySubtitles.page1,
  );

  /// Halaman 2 - marker A4 `a4_2.jpg`.
  static final ArStoryConfig page2 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_2.jpg',
    voiceoverUrl: 'assets/audio/vo/page2-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg2.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page2,
  );

  /// Halaman 3 - marker A4 `a4_3.jpg`.
  static final ArStoryConfig page3 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_3.jpg',
    voiceoverUrl: 'assets/audio/vo/page3-english.mp3',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg3.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page3,
  );

  /// Halaman 4 - marker A4 `a4_4.jpg`.
  static final ArStoryConfig page4 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_4.jpg',
    voiceoverUrl: 'assets/audio/vo/page4-english.mp3',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg4.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page4,
  );

  /// Halaman 5 - marker A4 `a4_5.jpg`.
  static final ArStoryConfig page5 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_5.jpg',
    voiceoverUrl: 'assets/audio/vo/page5-english.mp3',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg5.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page5,
  );

  /// Halaman 6 - marker A4 `a4_6.jpg`.
  static final ArStoryConfig page6 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_6.jpg',
    voiceoverUrl: 'assets/audio/vo/page6-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg6.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page6,
  );

  /// Halaman 7 - marker A4 `a4_7.jpg`.
  static final ArStoryConfig page7 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_7.jpg',
    voiceoverUrl: 'assets/audio/vo/page7-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg7.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page7,
  );

  /// Halaman 8 - marker A4 `a4_8.jpg`.
  static final ArStoryConfig page8 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_8.jpg',
    voiceoverUrl: 'assets/audio/vo/page8-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg8.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page8,
  );

  /// Halaman 9 - marker A4 `a4_9.jpg`.
  static final ArStoryConfig page9 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_9.jpg',
    voiceoverUrl: 'assets/audio/vo/page9-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg9.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page9,
  );

  /// Halaman 10 - marker A4 `a4_10.jpg`.
  static final ArStoryConfig page10 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_10.jpg',
    voiceoverUrl: 'assets/audio/vo/page10-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg10.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page10,
  );

  /// Halaman 11 - marker A4 `a4_11.jpg` (sumber pg11fin).
  static final ArStoryConfig page11 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_11.jpg',
    voiceoverUrl: 'assets/audio/vo/page11-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg11.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page11,
  );

  /// Halaman 12 - marker A4 `a4_12.jpg` (sumber pg10 -> urutan baru).
  static final ArStoryConfig page12 = ArStoryConfig(
    markerImagePath: 'assets/markers/a4_12.jpg',
    voiceoverUrl: 'assets/audio/vo/page12-english.wav',
    bgmUrl: bgm,
    modelPath: plane,
    modelVideoPath: 'assets/videos/pg12.mp4',
    modelVideoRotation: 180,
    modelVideoMirrored: true,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page12,
  );

  // -------------------------------------------------------- multi-marker ---

  /// Semua halaman, urut 1-12. Dipakai mode multi-marker: seluruh marker
  /// didaftarkan dalam satu sesi AR, dan `onImageDetected(imageName)`
  /// dipakai untuk berpindah halaman (media fisik = navigasi).
  static final List<ArStoryConfig> all = <ArStoryConfig>[
    page1,
    page2,
    page3,
    page4,
    page5,
    page6,
    page7,
    page8,
    page9,
    page10,
    page11,
    page12,
  ];

  /// Cari index halaman dari `imageName` yang dikirim native
  /// (nama file marker tanpa ekstensi, mis. `a4_5`). `-1` bila tidak dikenal.
  static int indexOfMarker(String imageName) =>
      all.indexWhere((c) => c.markerImageName == imageName);

  // ------------------------------------------------------- varian uji coba ---

  /// Video overlay halaman 1 TANPA audio (VO & BGM sengaja dikosongkan).
  /// Berguna buat test murni video/marker tanpa ribet nyiapin suara.
  static final ArStoryConfig videoOnly = ArStoryConfig(
    markerImagePath: page1.markerImagePath,
    // voiceoverUrl & bgmUrl tidak diisi -> cerita tetap jalan (hening).
    videoPath: page1.modelVideoPath,
    videoWidthFraction: 0.82,
    videoMuted: true,
    videoLoop: true,
    subtitles: StorySubtitles.page1,
  );

  /// Plane 3D mentah (tanpa video) + VO & BGM.
  static final ArStoryConfig modelOnly = ArStoryConfig(
    markerImagePath: page1.markerImagePath,
    voiceoverUrl: page1.voiceoverUrl,
    bgmUrl: bgm,
    modelPath: plane,
    modelScale: 1.0,
    modelLift: 0.02,
    subtitles: StorySubtitles.page1,
  );

  /// Mode WebAR (MindAR di WebView) untuk halaman 1.
  ///
  /// `assets/webar/targets.mind` masih hanya berisi marker halaman lama;
  /// bila ingin WebAR multi-marker, compile ulang targets.mind dengan
  /// `a4_1..a4_12` lalu buat `WebArConfig` baru di sini.
  static final WebArConfig webAr = WebArConfig(story: page1);
}
