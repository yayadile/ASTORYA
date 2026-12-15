import 'dart:async';
import 'dart:math' as math;

import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:ar_flutter_plugin_plus/widgets/ar_view.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import 'controllers/astorya_ar_controller.dart';
import 'models/ar_story_config.dart';
import 'widgets/ar_fullscreen_video.dart';
import 'widgets/ar_video_overlay.dart';
import 'widgets/astorya_ar_hud.dart';

/// Halaman AR utama ASTORYA.
///
/// Menggabungkan kamera AR + image tracking marker dengan overlay HUD
/// (control bar, popup volume, subtitle, hint, tombol replay).
///
/// Dua mode pemakaian:
///
/// ```dart
/// // Satu halaman (marker tunggal):
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (_) => AstoryaArView(config: config)),
/// );
///
/// // Multi-marker: semua halaman sekaligus dalam satu sesi kamera.
/// // Scan halaman apa pun langsung tampil adegannya (media fisik =
/// // navigasi); marker baru = ganti halaman otomatis:
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (_) => AstoryaArView.all(configs: StoryConfigs.all)),
/// );
/// ```
class AstoryaArView extends StatefulWidget {
  /// Mode satu halaman: hanya [config] yang didaftarkan ke image tracking.
  const AstoryaArView({
    super.key,
    required this.config,
    this.onClose,
  }) : configs = null;

  /// Mode multi-marker: SELURUH [configs] didaftarkan dalam satu sesi AR
  /// dan semua marker aktif bersamaan. Deteksi marker berbeda otomatis
  /// berpindah ke halaman yang cocok (video + VO + subtitle ikut berganti).
  const AstoryaArView.all({
    super.key,
    required this.configs,
    this.onClose,
  }) : config = null;

  /// Konfigurasi marker / audio / subtitle / visual untuk cerita ini.
  /// `null` bila memakai [configs] (mode multi-marker).
  final ArStoryConfig? config;

  /// Daftar konfigurasi untuk mode multi-marker. Marker tiap config
  /// didaftarkan sekaligus; `null` bila memakai [config] (mode tunggal).
  final List<ArStoryConfig>? configs;

  /// Dipanggil saat user menutup layar AR.
  /// Default: `Navigator.maybePop(context)`.
  final VoidCallback? onClose;

  @override
  State<AstoryaArView> createState() => _AstoryaArViewState();
}

class _AstoryaArViewState extends State<AstoryaArView> {
  ARSessionManager? _sessionManager;
  ARObjectManager? _objectManager;
  ARNode? _visualNode;

  /// Semua halaman dalam sesi ini (mode tunggal = 1 elemen).
  late final List<ArStoryConfig> _configs;

  /// Index halaman yang sedang aktif (ikut marker yang sedang terlihat).
  int _activeIndex = 0;

  /// Config halaman aktif = [_configs][_activeIndex].
  /// Fallback aman bila daftar kosong (API salah pakai; error sudah
  /// ditampilkan lewat validate()).
  ArStoryConfig get _config => _configs.isEmpty
      ? const ArStoryConfig(markerImagePath: '')
      : _configs[_activeIndex];

  late AstoryaArController _controller;

  /// Token pembatas: tiap `_switchTo` baru membatalkan langkah async
  /// switch sebelumnya agar pergantian marker cepat tidak tumpang tindih.
  int _switchToken = 0;

  /// Debounce multi-marker: halaman kandidat yang sedang terlihat + jumlah
  /// deteksi berturut-turutnya. Mencegah pergantian halaman bolak-balik
  /// saat dua marker keburu masuk frame bersamaan (event native bergantian
  /// tiap `imageTrackingUpdateIntervalMs`).
  int? _pendingIndex;
  int _pendingCount = 0;

  /// Jumlah deteksi berturut-turut satu marker sebelum halaman benar-benar
  /// ditukar (~300 ms pada interval 100 ms) - cukup stabil tanpa terasa lambat.
  static const int _kSwitchConfirmations = 3;

  bool _sessionInitialized = false;
  bool _trackingConfigured = false;
  String? _arError;
  bool _disposed = false;

  /// Guard agar event tracking rapat tidak membuat node ganda.
  bool _nodeAddInFlight = false;

  /// Status terakhir sudut marker, untuk log transisi warp <-> flat
  /// (sekali per perubahan, bukan tiap frame).
  bool _cornersActive = false;

  /// Sudut layar marker per frame dari native, diteruskan ke
  /// [ArVideoOverlay] agar video bisa di-warp menempel pada marker.
  final ValueNotifier<ARMarkerCorners?> _markerCorners =
      ValueNotifier<ARMarkerCorners?>(null);

  @override
  void initState() {
    super.initState();

    // Kumpulkan daftar halaman: mode multi-marker (configs) atau tunggal.
    final list = widget.configs;
    if (list != null && list.isNotEmpty) {
      _configs = List<ArStoryConfig>.unmodifiable(list);
    } else if (widget.config != null) {
      _configs = <ArStoryConfig>[widget.config!];
    } else {
      // Salah pakai API (keduanya kosong) - tetap buat list agar state
      // tidak crash; errornya ditampilkan lewat HUD di bawah.
      _configs = const <ArStoryConfig>[];
    }

    String? validationError;
    if (_configs.isEmpty) {
      validationError = 'Isi config (satu halaman) atau configs (multi-marker).';
    } else {
      for (final c in _configs) {
        validationError = c.validate();
        if (validationError != null) break;
      }
    }
    if (validationError != null) {
      // Ditulis langsung (bukan lewat setState) karena masih sebelum build.
      _arError = 'Konfigurasi AR tidak valid: $validationError';
    }

    _controller = AstoryaArController(
      _configs.isEmpty ? const ArStoryConfig(markerImagePath: '') : _config,
    );
    _controller.addListener(_onControllerChanged);
    if (validationError == null) {
      unawaited(_controller.init());
    }
  }

  /// Teruskan state cerita ke video marker native (main/jeda/seek replay),
  /// sejajar dengan [ArVideoOverlay] pada mode overlay widget.
  void _onControllerChanged() {
    if (_disposed) return;
    final objects = _objectManager;
    if (objects == null || _configs.isEmpty || !_config.hasModelVideo) return;
    final c = _controller;
    final wantPlaying = c.markerDetected && c.isPlaying;
    debugPrint(
      '[ASTORYA] markerVideo wantPlaying=$wantPlaying '
      '(marker=${c.markerDetected} state=${c.state.name})',
    );
    unawaited(
      objects.setMarkerVideoPlaying(wantPlaying),
    );
    // Saat cerita diulang (replay), kembalikan video ke detik 0.
    if (c.state == ArStoryState.ready) {
      unawaited(objects.seekMarkerVideo(Duration.zero));
    }
  }

  // ============================================================ AR SESSION ==

  Future<void> _onARViewCreated(
    ARSessionManager arSessionManager,
    ARObjectManager arObjectManager,
    ARAnchorManager arAnchorManager,
    ARLocationManager arLocationManager,
  ) async {
    if (_disposed) {
      // Widget sudah dilepas ketika callback tiba - langsung rapikan agar
      // sesi kamera tidak bocor.
      unawaited(arSessionManager.dispose());
      return;
    }

    _sessionManager = arSessionManager;
    _objectManager = arObjectManager;

    // Callback dipasang SEBELUM onInitialize agar tidak kehilangan event.
    arSessionManager.onImageTrackingConfigured = _onImageTrackingConfigured;
    arSessionManager.onImageDetected = _onImageDetected;
    arSessionManager.onMarkerCorners = _onMarkerCorners;

    try {
      if (_configs.isEmpty) {
        // validate() sudah mengisi _arError - jangan init session kamera.
        return;
      }
      await arSessionManager.onInitialize(
        // Marker-only experience: tanpa plane/feature point.
        showFeaturePoints: false,
        showPlanes: false,
        showWorldOrigin: false,
        handleTaps: false,
        showAnimatedGuide: _config.showCoachingOverlay,
        autoHideCoachingOverlay: true,
        // --- Image tracking ---
        // Mode multi-marker: SEMUA marker halaman didaftarkan sekaligus,
        // jadi kamera langsung mengenali halaman mana pun yang di-scan.
        trackingImagePaths: _configs
            .map((c) => c.markerImagePath)
            .toList(growable: false),
        continuousImageTracking: _config.continuousImageTracking,
        imageTrackingUpdateIntervalMs: _config.imageTrackingUpdateIntervalMs,
        lightIntensityMultiplier: _config.lightIntensityMultiplier,
      );

      arObjectManager.onInitialize();

      // Mode "video model": siapkan video marker native (quad GL yang
      // nempel marker per-frame). Node Filament TIDAK dipakai - quad
      // diposisikan langsung dari sudut marker ARCore tiap frame.
      if (_config.hasModelVideo) {
        unawaited(_setupMarkerVideo());
      }

      if (!_disposed && mounted) {
        setState(() => _sessionInitialized = true);
      }
    } catch (e) {
      _setArError('Gagal inisialisasi AR: $e');
    }
  }

  void _onImageTrackingConfigured(bool success) {
    if (_disposed || !mounted) return;
    setState(() {
      _trackingConfigured = true;
      if (!success) {
        _arError = 'Image tracking gagal disiapkan. Pastikan path marker '
            'benar dan sudah terdaftar di bagian assets pubspec.yaml.';
      }
    });
  }

  /// Event dari native setiap kali marker terlihat oleh kamera.
  ///
  /// Dengan `continuousImageTracking: true` callback ini dipanggil berulang,
  /// sehingga: update posisi model dilakukan terus-menerus, sedangkan aksi
  /// "mulai cerita" hanya dipicu sekali (di-guard di dalam controller).
  ///
  /// Mode multi-marker: `imageName` dipakai untuk berpindah halaman -
  /// marker yang berbeda dengan halaman aktif memicu [_switchTo]
  /// (video + VO + subtitle berganti ke halaman baru).
  Future<void> _onImageDetected(
    String imageName,
    vm.Matrix4 transformation,
  ) async {
    if (_disposed || !mounted) return;

    if (_configs.length > 1) {
      final idx = _configs.indexWhere((c) => c.markerImageName == imageName);
      if (idx < 0) {
        debugPrint('[ASTORYA] marker tak dikenal diabaikan: $imageName');
        return;
      }
      if (idx == _activeIndex) {
        // Kembali ke halaman aktif -> batalkan kandidat pindah.
        _pendingIndex = null;
        _pendingCount = 0;
      } else {
        // Debounce: tunggu deteksi berturut-turut satu marker yang sama
        // agar tidak thrash saat dua marker terlihat bersamaan. Sambil
        // menunggu, cerita halaman lama TIDAK di-start (return di bawah).
        if (idx == _pendingIndex) {
          _pendingCount++;
        } else {
          _pendingIndex = idx;
          _pendingCount = 1;
        }
        final need = _config.continuousImageTracking
            ? _kSwitchConfirmations
            : 1;
        if (_pendingCount < need) return;
        _pendingIndex = null;
        _pendingCount = 0;
        debugPrint(
          '[ASTORYA] scan $imageName -> pindah ke halaman ${idx + 1}',
        );
        await _switchTo(idx);
        if (_disposed || !mounted) return;
      }
    }

    final first = !_controller.markerDetected;
    await _syncVisualToMarker(transformation);
    _controller.onMarkerDetected();
    if (first) {
      debugPrint('[ASTORYA] marker terdeteksi: $imageName (video mulai)');
    }
  }

  /// Pindah ke halaman [index] (mode multi-marker): ganti controller
  /// (VO + BGM + subtitle) dan video marker native ke halaman baru.
  ///
  /// Aman dipanggil berulang/bersamaan - langkah async dibatalkan oleh
  /// [_switchToken] bila ada pergantian marker yang lebih baru.
  Future<void> _switchTo(int index) async {
    if (_disposed || index < 0 || index >= _configs.length) return;
    if (index == _activeIndex) return;
    final token = ++_switchToken;

    // 1. Lepas halaman lama: hentikan VO/BGM lama (dispose sinkron).
    final old = _controller;
    old.removeListener(_onControllerChanged);
    old.dispose();

    // 2. Pasang controller halaman baru.
    _activeIndex = index;
    final controller = AstoryaArController(_config);
    _controller = controller;
    controller.addListener(_onControllerChanged);
    if (!mounted) return;
    setState(() {}); // HUD membaca _controller -> rebuild ke halaman baru

    // Marker halaman ini sedang terlihat -> tandai terdeteksi; cerita mulai
    // otomatis oleh init() begitu audio siap (autoStartOnMarkerDetected).
    controller.onMarkerDetected();

    // 3. Ganti video native (setupMarkerVideo melepas player lama dulu).
    await _setupMarkerVideo();
    if (_disposed || token != _switchToken) return;

    // 4. Muat VO + BGM halaman baru (autoplay dari markerDetected di atas).
    await controller.init();
    if (_disposed || token != _switchToken) return;

    // 5. Samakan state video dengan controller terkini.
    _onControllerChanged();
  }

  /// Sudut layar marker tiap frame dari native. Nilai `null` = marker hilang
  /// dari pandangan (video disembunyikan oleh [ArVideoOverlay]).
  ///
  /// Hanya menulis ke ValueNotifier (tanpa setState) karena event datang
  /// sangat rapat (~tiap frame); rebuild dibatasi pada overlay video.
  void _onMarkerCorners(ARMarkerCorners? corners) {
    if (_disposed) return;
    final active = corners != null;
    if (active != _cornersActive) {
      _cornersActive = active;
      debugPrint(
        active
            ? '[ASTORYA] sudut marker AKTIF -> video warp nempel marker'
            : '[ASTORYA] sudut marker HILANG -> video jatuh ke tengah (flat)',
      );
    }
    _markerCorners.value = corners;
  }

  /// Siapkan video marker native untuk mode "video model".
  Future<void> _setupMarkerVideo() async {
    final objects = _objectManager;
    if (objects == null || _disposed) return;
    final config = _config;
    if (!config.hasModelVideo) return; // halaman tanpa video model
    final raw = config.modelVideoPath!.trim();
    final kind = ArStoryConfig.isNetworkSource(raw)
        ? 'url'
        : _isFilePath(raw)
            ? 'file'
            : 'asset';
    final key = ArStoryConfig.normalizeAssetKey(raw);
    debugPrint('[ASTORYA] setupMarkerVideo: kind=$kind path=$key '
        'rotation=${config.modelVideoRotation} '
        'mirror=${config.modelVideoMirrored}');
    try {
      final ok = await objects.setupMarkerVideo(
        key,
        kind: kind,
        loop: config.videoLoop,
        muted: config.videoMuted,
        autoplay: _controller.markerDetected && _controller.isPlaying,
        rotation: config.modelVideoRotation,
        mirror: config.modelVideoMirrored,
      );
      debugPrint('[ASTORYA] setupMarkerVideo result: $ok');
    } catch (e) {
      debugPrint('[ASTORYA] setupMarkerVideo GAGAL: $e');
      _setArError('Video AR gagal disiapkan: $e');
    }
    if (_disposed) return;
    // Samakan dengan state terkini (mis. marker terdeteksi lebih dulu).
    _onControllerChanged();
    // Diagnostik otomatis: tanyakan status native 2x agar hasilnya
    // kelihatan di console Flutter tanpa perlu adb logcat.
    for (final delay in const [Duration(seconds: 4), Duration(seconds: 10)]) {
      Future.delayed(delay, () async {
        if (_disposed || !mounted) return;
        if (!_config.hasModelVideo) return;
        final objects = _objectManager;
        if (objects == null) return;
        final status = await objects.isMarkerVideoReady();
        if (_disposed || !mounted) return;
        debugPrint(
          '[ASTORYA] markerVideoReady (+${delay.inSeconds}s): $status',
        );
      });
    }
  }

  static bool _isFilePath(String path) {
    final p = path.trim();
    return p.startsWith('file://') ||
        p.startsWith('/') ||
        RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(p);
  }

  // ============================================================== VISUAL ====

  Future<void> _syncVisualToMarker(vm.Matrix4 markerTransform) async {
    // Mode "video model": tanpa node - video dirender native sebagai quad GL.
    if (_config.hasModelVideo) return;
    final kind = _config.visualKind;
    if (kind == ArVisualKind.none) return;

    final objects = _objectManager;
    if (objects == null) return;

    final transform = _buildNodeTransform(markerTransform);
    final existing = _visualNode;
    if (existing != null) {
      // Update transform -> listener bawaan ARObjectManager meneruskannya
      // ke native, jadi model ikut berpindah mengikuti marker.
      existing.transform = transform;
      return;
    }

    // Saat addNode masih berjalan, event tracking berikutnya (interval 100 ms)
    // jangan menambah node kedua.
    if (_nodeAddInFlight) return;

    final node = _buildNode(kind, transform);
    if (node == null) return;

    _nodeAddInFlight = true;
    try {
      final added = await objects.addNode(node);
      if (_disposed) return;
      if (added == true) {
        _visualNode = node;
      } else {
        _setArError('Gagal menambahkan objek AR ke scene.');
      }
    } finally {
      _nodeAddInFlight = false;
    }
  }

  /// Gabungkan pose marker dari native dengan skala / angkat / rotasi model.
  ///
  /// Urutan pemanggilan **penting**: `translate -> scale -> rotate` membentuk
  /// matriks `M * T * S * R`, sehingga rotasi & skala diterapkan di ruang
  /// lokal model, sementara [ArStoryConfig.modelLift] tetap dalam satuan
  /// **meter** ruang marker (tidak ikut ter-skala).
  vm.Matrix4 _buildNodeTransform(vm.Matrix4 markerTransform) {
    final config = _config;
    // Salin eksplisit: Matrix4.fromFloat64List() justru meng-alias storage
    // aslinya, sehingga transform marker bisa ikut ter-modifikasi.
    final transform = vm.Matrix4.copy(markerTransform);

    if (config.modelLift != 0) {
      transform.translateByVector3(vm.Vector3(0, 0, config.modelLift));
    }
    if (config.modelScale != 1) {
      final s = config.modelScale;
      transform.scaleByVector3(vm.Vector3(s, s, s));
    }
    if (config.modelRotationYDegrees != 0) {
      transform.rotateY(config.modelRotationYDegrees * math.pi / 180);
    }
    return transform;
  }

  ARNode? _buildNode(ArVisualKind kind, vm.Matrix4 transform) {
    final config = _config;
    switch (kind) {
      case ArVisualKind.localGlb:
        return ARNode(
          type: NodeType.localGLB,
          uri: config.modelPath!,
          transformation: transform,
        );
      case ArVisualKind.localGltf:
        return ARNode(
          type: NodeType.localGLTF2,
          uri: config.modelPath!,
          transformation: transform,
        );
      case ArVisualKind.networkGlb:
        return ARNode(
          type: NodeType.webGLB,
          uri: config.modelPath!,
          transformation: transform,
        );
      case ArVisualKind.imageOverlay:
        // Plugin ini TIDAK punya node gambar (NodeType.localPNG tidak ada),
        // jadi overlay gambar dirender sebagai widget Flutter Image di
        // build() - bukan node AR. Return null agar tidak ada node yang
        // ditambahkan ke scene.
        return null;
      case ArVisualKind.none:
        return null;
    }
  }

  void _setArError(String message) {
    if (_disposed || !mounted) return;
    setState(() => _arError = message);
  }

  /// Buka video layar penuh: native menggambar quad menutupi layar dengan
  /// player yang SAMA, jadi Voiceover/BGM terus berbunyi. Overlay Flutter
  /// transparan hanya berisi tombol tutup.
  void _openFullscreen() {
    final objects = _objectManager;
    if (_disposed || !mounted) return;
    if (!_config.hasModelVideo || objects == null) return;
    unawaited(objects.setMarkerVideoFullscreen(true));
    Navigator.of(context)
        .push<void>(
          PageRouteBuilder<void>(
            opaque: false,
            barrierDismissible: false,
            pageBuilder: (_, __, ___) => ArFullscreenVideo(
              markerDetected: _controller.markerDetected,
            ),
          ),
        )
        .then((_) async {
      // Kembalikan ke mode marker (abaikan bila view sudah dilepas).
      try {
        await objects.setMarkerVideoFullscreen(false);
      } catch (_) {}
    });
  }

  // ================================================================ BUILD ===

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.none,
          ),
          // Video overlay menempel pada marker (hanya bila config.videoPath terisi).
          // Sudut marker dari native dipakai untuk warp perspektif; bila native
          // tidak mengirim (mis. iOS), video jatuh ke overlay datar.
          if (_config.hasVideo)
            ArVideoOverlay(
              controller: _controller,
              config: _config,
              markerCorners: _markerCorners,
            ),
          // Overlay gambar 2D (bila config.overlayImagePath terisi). Dirender
          // sebagai widget Flutter Image karena plugin tak punya node gambar.
          if (_config.visualKind == ArVisualKind.imageOverlay)
            _ImageOverlay(
              controller: _controller,
              imagePath: _config.overlayImagePath!,
            ),
          AstoryaArHud(
            controller: _controller,
            isReady: _sessionInitialized && _trackingConfigured,
            arError: _arError,
            // Mode multi-marker: tunjukkan halaman yang sedang aktif agar
            // kelihatan marker mana yang sedang "dinavigasi".
            pageLabel: _configs.length > 1
                ? 'Halaman ${_activeIndex + 1} / ${_configs.length}'
                : null,
            onClose: widget.onClose ?? () => Navigator.maybePop(context),
            onFullscreen: _config.hasModelVideo ? _openFullscreen : null,
          ),
        ],
      ),
    );
  }

  // ============================================================== DISPOSE ===

  @override
  void dispose() {
    if (!_disposed) {
      _disposed = true;

      // 1. Hentikan audio dulu agar suara tidak nyangkut.
      _controller.removeListener(_onControllerChanged);
      _controller.dispose();
      _markerCorners.dispose();

      // 2. Lepas node model dari scene.
      final node = _visualNode;
      final objects = _objectManager;
      _visualNode = null;
      _objectManager = null;
      if (node != null && objects != null) {
        try {
          objects.removeNode(node);
        } catch (_) {
          // Native view sudah lepas - abaikan.
        }
      }

      // 3. Putuskan sesi AR (kamera & platform handler).
      final session = _sessionManager;
      _sessionManager = null;
      if (session != null) {
        unawaited(session.dispose());
      }
    }
    super.dispose();
  }
}

/// Overlay gambar 2D mengambang di atas marker.
///
/// Plugin AR tidak punya node gambar (NodeType.localPNG tidak ada), jadi
/// gambar dirender sebagai widget [Image] Flutter biasa di atas [ARView],
/// muncul setelah marker terdeteksi - persis seperti [ArVideoOverlay].
class _ImageOverlay extends StatelessWidget {
  const _ImageOverlay({
    required this.controller,
    required this.imagePath,
  });

  final AstoryaArController controller;

  /// Path asset gambar overlay.
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        // Tunggu marker terdeteksi baru tampilkan.
        if (!controller.markerDetected) return const SizedBox.shrink();

        return IgnorePointer(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.82,
                maxHeight: MediaQuery.sizeOf(context).height * 0.6,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  ArStoryConfig.normalizeAssetKey(imagePath),
                  // Fit biar tidak overflow, jaga rasio asli gambar.
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
