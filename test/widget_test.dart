// Smoke test: pastikan halaman daftar cerita menampilkan seluruh kartu
// halaman (mode multi-marker + per halaman + varian uji coba).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astorya/features/story/story_configs.dart';
import 'package:astorya/features/story/story_list_page.dart';

void main() {
  testWidgets('StoryListPage menampilkan daftar cerita',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: StoryListPage()),
    );

    // Judul app bar.
    expect(find.text('ASTORYA'), findsOneWidget);

    // Tombol utama mode multi-marker (semua marker sekaligus).
    expect(find.text('Mulai · Semua Halaman'), findsOneWidget);

    // Kartu halaman teratas terlihat tanpa scroll.
    expect(find.text('Halaman 1'), findsOneWidget);
    expect(find.text('Halaman 2'), findsOneWidget);

    // Seluruh halaman 1-12 terdaftar di config.
    expect(StoryConfigs.all.length, 12);
    expect(StoryConfigs.indexOfMarker('a4_1'), 0);
    expect(StoryConfigs.indexOfMarker('a4_12'), 11);
    expect(StoryConfigs.indexOfMarker('a4_99'), -1);

    // Scroll sampai varian uji coba paling bawah.
    await tester.scrollUntilVisible(
      find.text('Video Saja (Tanpa Audio)'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Video Saja (Tanpa Audio)'), findsOneWidget);
    expect(find.text('Model 3D'), findsOneWidget);
    expect(find.text('WebAR (MindAR)'), findsOneWidget);
  });
}
