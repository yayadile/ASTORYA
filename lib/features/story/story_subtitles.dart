/// Subtitle semua halaman, hasil konversi otomatis dari `assets/srt/pageN-english.srt`.
///
/// File .srt TIDAK dibaca app saat runtime - teksnya di-convert ke [SubtitleCue]
/// di bawah ini. Bila .srt diubah, jalankan ulang konversi atau salin manual,
/// lalu rebuild.
///
/// CATATAN: SRT yang tersedia saat ini baru bahasa Inggris (`-english`), jadi
/// field `id` sementara diisi teks Inggris yang sama. Saat SRT Indonesia datang,
/// ganti isi `id` tiap cue dengan terjemahannya (rentang waktu tetap sama).
library;

import '../../modules/ar/models/subtitle_cue.dart';

/// Kumpulan cue subtitle per halaman (1-12).
abstract final class StorySubtitles {

  /// Halaman 1 - dari `assets/srt/page1-english.srt (3 cue).
  static const List<SubtitleCue> page1 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 11.0,
      id: 'This is Rahma, the prince of the kingdom of Ayadya, and Sinda, his kind-hearted wife.',
      en: 'This is Rahma, the prince of the kingdom of Ayadya, and Sinda, his kind-hearted wife.',
    ),
    SubtitleCue(
      start: 11.0,
      end: 17.76,
      id: 'Right now, they live far from the palace, in the beautiful Tendaka forest, together with',
      en: 'Right now, they live far from the palace, in the beautiful Tendaka forest, together with',
    ),
    SubtitleCue(
      start: 17.76,
      end: 20.56,
      id: 'Laksmanak, Ramas younger brother.',
      en: 'Laksmanak, Ramas younger brother.',
    ),
  ];

  /// Halaman 2 - dari `assets/srt/page2-english.srt (3 cue).
  static const List<SubtitleCue> page2 = <SubtitleCue>[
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
      en: 'To make his wife happy, Rama went deep into\nthe dark forest to chase the golden deer',
    ),
  ];

  /// Halaman 3 - dari `assets/srt/page3-english.srt (3 cue).
  static const List<SubtitleCue> page3 = <SubtitleCue>[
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
      en: 'he drew a magical protective circle around Sinta.\n"Please stay inside the circle,',
    ),
    SubtitleCue(
      start: 10.88,
      end: 16.71,
      id: 'adikku, kamu akan aman dari bahaya apa pun!"\n'
          'pesan Laksmana sebelum ia pergi.',
      en: 'sister, you will be safe from any harm!" Laksmana advised before he left.',
    ),
  ];

  /// Halaman 4 - dari `assets/srt/page4-english.srt (8 cue).
  static const List<SubtitleCue> page4 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 4.6,
      id: 'Suddenly an old man appeared, asking for water.',
      en: 'Suddenly an old man appeared, asking for water.',
    ),
    SubtitleCue(
      start: 4.6,
      end: 7.6,
      id: 'The kind-hearted Sinta felt peepee.',
      en: 'The kind-hearted Sinta felt peepee.',
    ),
    SubtitleCue(
      start: 7.6,
      end: 8.6,
      id: 'She said,',
      en: 'She said,',
    ),
    SubtitleCue(
      start: 8.6,
      end: 11.8,
      id: 'Wait a moment, old man, I\'ll fetch a water for you.',
      en: 'Wait a moment, old man, I\'ll fetch a water for you.',
    ),
    SubtitleCue(
      start: 11.8,
      end: 16.8,
      id: 'Sinta reached her hand outside the magical circle.',
      en: 'Sinta reached her hand outside the magical circle.',
    ),
    SubtitleCue(
      start: 16.8,
      end: 20.3,
      id: 'Instantly, the old man transformed.',
      en: 'Instantly, the old man transformed.',
    ),
    SubtitleCue(
      start: 20.3,
      end: 23.8,
      id: 'Huh, you finally stopped out, Sinta.',
      en: 'Huh, you finally stopped out, Sinta.',
    ),
    SubtitleCue(
      start: 23.8,
      end: 27.3,
      id: 'The wicked Drahwana kidnapped Sinta.',
      en: 'The wicked Drahwana kidnapped Sinta.',
    ),
  ];

  /// Halaman 5 - dari `assets/srt/page5-english.srt (2 cue).
  static const List<SubtitleCue> page5 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 7.0,
      id: 'As Rahuanna flew away with Sindha, a brave guru then named Jatau came to the rescue. Jatau fought',
      en: 'As Rahuanna flew away with Sindha, a brave guru then named Jatau came to the rescue. Jatau fought',
    ),
    SubtitleCue(
      start: 7.0,
      end: 14.0,
      id: 'bravely in the sky, but sadly his wing was injured by Rahuanna\'s sword.',
      en: 'bravely in the sky, but sadly his wing was injured by Rahuanna\'s sword.',
    ),
  ];

  /// Halaman 6 - dari `assets/srt/page6-english.srt (3 cue).
  static const List<SubtitleCue> page6 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 5.0,
      id: 'Rama and Lakshmana finally found the injured Jadai.',
      en: 'Rama and Lakshmana finally found the injured Jadai.',
    ),
    SubtitleCue(
      start: 5.0,
      end: 14.0,
      id: 'When his last friend Jadai told them that Sindha was kidnapped by Rahuana to the kingdom of Alenka,',
      en: 'When his last friend Jadai told them that Sindha was kidnapped by Rahuana to the kingdom of Alenka,',
    ),
    SubtitleCue(
      start: 14.0,
      end: 19.0,
      id: 'Rama promised to save his beloved life.',
      en: 'Rama promised to save his beloved life.',
    ),
  ];

  /// Halaman 7 - dari `assets/srt/page7-english.srt (3 cue).
  static const List<SubtitleCue> page7 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 8.0,
      id: 'On their journey, drama and luxuina met the mighty white monkey warrior, Anoman.',
      en: 'On their journey, drama and luxuina met the mighty white monkey warrior, Anoman.',
    ),
    SubtitleCue(
      start: 8.0,
      end: 10.0,
      id: 'They agreed to help each other.',
      en: 'They agreed to help each other.',
    ),
    SubtitleCue(
      start: 10.0,
      end: 18.0,
      id: 'The monkey army was also gathered to attack the kingdom of Alenka and Free Simba.',
      en: 'The monkey army was also gathered to attack the kingdom of Alenka and Free Simba.',
    ),
  ];

  /// Halaman 8 - dari `assets/srt/page8-english.srt (5 cue).
  static const List<SubtitleCue> page8 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 6.0,
      id: 'Hanuman jumped across the ocean to the Asoka Garden in Alenka.',
      en: 'Hanuman jumped across the ocean to the Asoka Garden in Alenka.',
    ),
    SubtitleCue(
      start: 6.0,
      end: 10.0,
      id: 'There, he found a sorrowful Simba.',
      en: 'There, he found a sorrowful Simba.',
    ),
    SubtitleCue(
      start: 10.0,
      end: 13.0,
      id: 'Do not lose hope, Simba.',
      en: 'Do not lose hope, Simba.',
    ),
    SubtitleCue(
      start: 13.0,
      end: 17.0,
      id: 'Rama sent me and he is coming for you.',
      en: 'Rama sent me and he is coming for you.',
    ),
    SubtitleCue(
      start: 17.0,
      end: 22.0,
      id: 'He gave her Rama\'s ring as proof that help was coming soon.',
      en: 'He gave her Rama\'s ring as proof that help was coming soon.',
    ),
  ];

  /// Halaman 9 - dari `assets/srt/page9-english.srt (3 cue).
  static const List<SubtitleCue> page9 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 7.0,
      id: 'The Monkey Army were tirelessly arranging giant stones across the ocean.',
      en: 'The Monkey Army were tirelessly arranging giant stones across the ocean.',
    ),
    SubtitleCue(
      start: 7.0,
      end: 13.0,
      id: 'They built the Situwondo Bridge, Sohrama, and his entire army could cross.',
      en: 'They built the Situwondo Bridge, Sohrama, and his entire army could cross.',
    ),
    SubtitleCue(
      start: 13.0,
      end: 17.0,
      id: 'The time for battle had arrived.',
      en: 'The time for battle had arrived.',
    ),
  ];

  /// Halaman 10 - dari `assets/srt/page10-english.srt (7 cue).
  static const List<SubtitleCue> page10 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 3.0,
      id: 'The storm raged over Al-Lenga.',
      en: 'The storm raged over Al-Lenga.',
    ),
    SubtitleCue(
      start: 3.0,
      end: 6.0,
      id: 'Rahwana leaped up from the ground,',
      en: 'Rahwana leaped up from the ground,',
    ),
    SubtitleCue(
      start: 6.0,
      end: 9.0,
      id: 'his greats were graced for the final blow.',
      en: 'his greats were graced for the final blow.',
    ),
    SubtitleCue(
      start: 9.0,
      end: 12.0,
      id: 'Rahma stood his ground,',
      en: 'Rahma stood his ground,',
    ),
    SubtitleCue(
      start: 12.0,
      end: 14.0,
      id: 'his army charging behind him,',
      en: 'his army charging behind him,',
    ),
    SubtitleCue(
      start: 14.0,
      end: 19.0,
      id: 'and aimed one glowing arrow straight up.',
      en: 'and aimed one glowing arrow straight up.',
    ),
    SubtitleCue(
      start: 20.0,
      end: 25.0,
      id: 'The arrow flew true and the giant king fell from the sky.',
      en: 'The arrow flew true and the giant king fell from the sky.',
    ),
  ];

  /// Halaman 11 - dari `assets/srt/page11-english.srt (5 cue).
  static const List<SubtitleCue> page11 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 6.0,
      id: 'The war was over, but people still wondered whether Sinta had stayed true while she was',
      en: 'The war was over, but people still wondered whether Sinta had stayed true while she was',
    ),
    SubtitleCue(
      start: 6.0,
      end: 9.0,
      id: 'held captive in Alanga.',
      en: 'held captive in Alanga.',
    ),
    SubtitleCue(
      start: 9.0,
      end: 13.0,
      id: 'Commonly and bravely, Sinta stepped into the pleasing fire.',
      en: 'Commonly and bravely, Sinta stepped into the pleasing fire.',
    ),
    SubtitleCue(
      start: 13.0,
      end: 16.0,
      id: 'The flames did not burn her.',
      en: 'The flames did not burn her.',
    ),
    SubtitleCue(
      start: 16.0,
      end: 21.0,
      id: 'Instead, they softened gently and Sinta walked up without a single burn.',
      en: 'Instead, they softened gently and Sinta walked up without a single burn.',
    ),
  ];

  /// Halaman 12 - dari `assets/srt/page12-english.srt (3 cue).
  static const List<SubtitleCue> page12 = <SubtitleCue>[
    SubtitleCue(
      start: 0.0,
      end: 6.0,
      id: 'This storm has passed and the sky above I idea is clear again.',
      en: 'This storm has passed and the sky above I idea is clear again.',
    ),
    SubtitleCue(
      start: 6.0,
      end: 16.0,
      id: 'Rama and Sinta welcome hand in hand, Lakshmana beside them, Hanaman and the monkey army following behind.',
      en: 'Rama and Sinta welcome hand in hand, Lakshmana beside them, Hanaman and the monkey army following behind.',
    ),
    SubtitleCue(
      start: 16.0,
      end: 19.0,
      id: 'Going home together.',
      en: 'Going home together.',
    ),
  ];
}
