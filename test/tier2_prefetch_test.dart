import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:microview/domain/tier2_cache_store.dart';
import 'package:microview/domain/tier2_prefetch_service.dart';
import 'package:microview/domain/tier2_service.dart';

/// Cache giả trong RAM — không đụng ổ đĩa/plugin (test chạy được trên CI).
class _FakeCacheStore implements Tier2CacheStore {
  final Map<String, List<int>> files = <String, List<int>>{};
  int writes = 0;

  @override
  Future<String?> readPath(String fileName) async =>
      files.containsKey(fileName) ? 'cache/$fileName' : null;

  @override
  Future<String?> write(String fileName, List<int> bytes) async {
    writes++;
    files[fileName] = bytes;
    return 'cache/$fileName';
  }
}

void main() {
  group('Tier2PrefetchService', () {
    late _FakeCacheStore cache;
    late List<String> downloads;
    late Future<List<int>?> Function(String url) fakeDownload;

    Tier2Service buildService() => Tier2Service(
          downloader: fakeDownload,
          cache: cache,
        );

    Tier2PrefetchService buildPrefetch() =>
        Tier2PrefetchService(service: buildService());

    setUp(() {
      cache = _FakeCacheStore();
      downloads = <String>[];
      fakeDownload = (String url) async {
        downloads.add(url);
        return <int>[1, 2, 3];
      };
    });

    test('chỉ xử lý path tier2 (bỏ qua TIER 1 và path lạ)', () async {
      final prefetcher = buildPrefetch();

      await prefetcher.prefetch(const [
        'assets/bits/biology/insects/bio_insect_cicada_001.webp', // TIER 1
        'assets/tier2/biology/insects/bio_insect_new_001.webp', // TIER 2
        'assets/images/logo.png', // không phải tier2
        'assets/tier2/geography/countries_asia/geo_new_002.webp', // TIER 2
      ]);

      expect(downloads, [
        'https://pabhassaracitto.github.io/microview/assets/tier2/biology/insects/bio_insect_new_001.webp',
        'https://pabhassaracitto.github.io/microview/assets/tier2/geography/countries_asia/geo_new_002.webp',
      ]);
      expect(cache.writes, 2);
    });

    test('không vượt 6 ảnh mỗi lượt (chỉ 6 path tier2 đầu tiên)', () async {
      final prefetcher = buildPrefetch();
      final paths = List<String>.generate(
        10,
        (i) => 'assets/tier2/biology/insects/bio_insect_new_${i + 1}.webp',
      );

      await prefetcher.prefetch(paths);

      expect(downloads.length, 6);
      expect(downloads.first, contains('bio_insect_new_1.webp'));
      expect(downloads.last, contains('bio_insect_new_6.webp'));
      // Ảnh thứ 7+ không bị tải.
      expect(downloads.any((u) => u.contains('bio_insect_new_7.webp')), isFalse);
    });

    test('không đếm path TIER 1 vào giới hạn 6 ảnh', () async {
      final prefetcher = buildPrefetch();
      final paths = <String>[
        // 3 path TIER 1 xen kẽ — không được chiếm slot.
        'assets/bits/a.webp',
        'assets/bits/b.webp',
        'assets/bits/c.webp',
        // 7 path TIER 2 — chỉ 6 đầu được lấy.
        for (var i = 1; i <= 7; i++)
          'assets/tier2/biology/mammals/new_$i.webp',
      ];

      await prefetcher.prefetch(paths);

      expect(downloads.length, 6);
      expect(downloads.any((u) => u.contains('new_7.webp')), isFalse);
    });

    test('lỗi/offline không crash và không ném (nuốt im lặng)', () async {
      fakeDownload = (String url) async => null; // mô phỏng offline
      final prefetcher = buildPrefetch();

      // Không được ném.
      await prefetcher.prefetch(const [
        'assets/tier2/biology/insects/bio_insect_new_001.webp',
        'assets/tier2/biology/insects/bio_insect_new_002.webp',
      ]);

      // Không ghi cache rác khi tải thất bại.
      expect(cache.files, isEmpty);
      expect(cache.writes, 0);
    });

    test('downloader ném exception ⇒ nuốt im lặng, không crash', () async {
      fakeDownload = (String url) async {
        throw Exception('network boom');
      };
      final prefetcher = buildPrefetch();

      await expectLater(
        prefetcher.prefetch(const [
          'assets/tier2/biology/insects/bio_insect_new_001.webp',
        ]),
        completes,
      );
    });

    test('một ảnh lỗi không chặn các ảnh còn lại', () async {
      fakeDownload = (String url) async {
        downloads.add(url);
        if (url.contains('new_002')) {
          throw Exception('flaky');
        }
        return <int>[9, 9];
      };
      final prefetcher = buildPrefetch();

      await prefetcher.prefetch(const [
        'assets/tier2/biology/insects/bio_insect_new_001.webp',
        'assets/tier2/biology/insects/bio_insect_new_002.webp',
        'assets/tier2/biology/insects/bio_insect_new_003.webp',
      ]);

      // Ảnh 1 và 3 vẫn được tải + cache dù ảnh 2 lỗi.
      expect(downloads.length, 3); // cả 3 đều được gọi
      expect(cache.files.containsKey('biology_insects_bio_insect_new_001.webp'),
          isTrue);
      expect(cache.files.containsKey('biology_insects_bio_insect_new_002.webp'),
          isFalse);
      expect(cache.files.containsKey('biology_insects_bio_insect_new_003.webp'),
          isTrue);
    });

    test('cache hit ⇒ bỏ qua, KHÔNG tải lại', () async {
      // Gieo sẵn cache như thể đã tải trước đó.
      cache.files['biology_insects_bio_insect_new_001.webp'] = <int>[7, 7, 7];
      final prefetcher = buildPrefetch();

      await prefetcher.prefetch(const [
        'assets/tier2/biology/insects/bio_insect_new_001.webp',
      ]);

      expect(downloads, isEmpty, reason: 'đã có cache thì không tải lại');
      expect(cache.writes, 0);
    });

    test('cache hit xen lẫn miss: chỉ tải ảnh miss', () async {
      cache.files['biology_insects_bio_insect_new_001.webp'] = <int>[1];
      final prefetcher = buildPrefetch();

      await prefetcher.prefetch(const [
        'assets/tier2/biology/insects/bio_insect_new_001.webp', // hit
        'assets/tier2/biology/insects/bio_insect_new_002.webp', // miss
      ]);

      expect(downloads, [
        'https://pabhassaracitto.github.io/microview/assets/tier2/biology/insects/bio_insect_new_002.webp',
      ]);
      expect(cache.writes, 1);
    });

    test('danh sách rỗng / không có path tier2 ⇒ no-op', () async {
      final prefetcher = buildPrefetch();

      final a = await prefetcher.prefetch(const []);
      final b = await prefetcher.prefetch(const [
        'assets/bits/biology/insects/bio_insect_cicada_001.webp',
        '',
      ]);

      expect(a, 0);
      expect(b, 0);
      expect(downloads, isEmpty);
      expect(cache.writes, 0);
    });

    test('không tải trùng một path trong cùng lượt (dedupe)', () async {
      final prefetcher = buildPrefetch();

      await prefetcher.prefetch(const [
        'assets/tier2/biology/insects/bio_insect_new_001.webp',
        'assets/tier2/biology/insects/bio_insect_new_001.webp',
        'assets/tier2/biology/insects/bio_insect_new_001.webp',
      ]);

      expect(downloads.length, 1);
    });

    test('timeout mỗi ảnh ~10s ⇒ nuốt im lặng, không treo', () async {
      // Downloader treo vô hạn; prefetch phải thoát nhờ timeout.
      final completer = Completer<List<int>?>();
      fakeDownload = (String url) => completer.future;
      final prefetcher = buildPrefetch();

      // Dùng timeout ngắn để test không phải chờ 10s thật.
      await prefetcher.prefetch(
        const ['assets/tier2/biology/insects/bio_insect_new_001.webp'],
        perImageTimeout: const Duration(milliseconds: 500),
      );

      // Đến đây nghĩa là không bị treo — pass.
      // Downloader chưa trả lời nhưng prefetch đã thoát (timeout được nuốt).
      expect(completer.isCompleted, isFalse);
    });

    test('timeout một ảnh không chặn ảnh khác', () async {
      fakeDownload = (String url) async {
        if (url.contains('slow')) {
          await Completer<List<int>?>().future; // treo
        }
        return <int>[5];
      };
      final prefetcher = buildPrefetch();

      await prefetcher.prefetch(
        const [
          'assets/tier2/biology/insects/slow_001.webp',
          'assets/tier2/biology/insects/fast_002.webp',
        ],
        perImageTimeout: const Duration(milliseconds: 500),
      );

      // Ảnh fast vẫn được tải và cache dù ảnh slow timeout.
      expect(cache.files.containsKey('biology_insects_fast_002.webp'), isTrue);
    });
  });
}
