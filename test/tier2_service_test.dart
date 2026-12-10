import 'package:flutter_test/flutter_test.dart';
import 'package:microview/domain/tier2_cache_store.dart';
import 'package:microview/domain/tier2_service.dart';

/// Cache giả trong RAM — không đụng ổ đĩa/plugin (test chạy được trên CI).
class _FakeCacheStore implements Tier2CacheStore {
  final Map<String, List<int>> files = <String, List<int>>{};
  int writes = 0;
  bool failWrites = false;

  @override
  Future<String?> readPath(String fileName) async =>
      files.containsKey(fileName) ? 'cache/$fileName' : null;

  @override
  Future<String?> write(String fileName, List<int> bytes) async {
    writes++;
    if (failWrites) return null;
    files[fileName] = bytes;
    return 'cache/$fileName';
  }
}

void main() {
  group('Tier2Service — ánh xạ path ↔ URL (thuần)', () {
    test('path TIER 2 nhận diện đúng, TIER 1 thì không', () {
      expect(Tier2Service.isTier2Path('assets/tier2/biology/insects/a.webp'),
          isTrue);
      expect(Tier2Service.isTier2Path('assets/bits/biology/insects/a.webp'),
          isFalse);
      expect(Tier2Service.isTier2Path(''), isFalse);
    });

    test('path TIER 2 → URL Pages của repo, đúng tiền tố base-href', () {
      expect(
        Tier2Service.tier2Url('assets/tier2/biology/insects/a.webp'),
        'https://pabhassaracitto.github.io/microview/assets/tier2/biology/insects/a.webp',
      );
      // baseUrl khác (Pages preview/fork) vẫn ghép đúng.
      expect(
        Tier2Service.tier2Url(
          'assets/tier2/x.webp',
          baseUrl: 'https://example.org/app/',
        ),
        'https://example.org/app/assets/tier2/x.webp',
      );
    });

    test('tên file cache phẳng, giữ đuôi file', () {
      expect(
        Tier2Service.cacheFileName(
            'assets/tier2/biology/insects/bio_insect_new_001.webp'),
        'biology_insects_bio_insect_new_001.webp',
      );
    });
  });

  group('Tier2Service — tải on-demand + cache', () {
    late _FakeCacheStore cache;
    late List<String> downloads;

    Future<List<int>?> fakeDownload(String url) async {
      downloads.add(url);
      return <int>[1, 2, 3, 4];
    }

    Tier2Service build() => Tier2Service(
          downloader: fakeDownload,
          cache: cache,
        );

    setUp(() {
      cache = _FakeCacheStore();
      downloads = <String>[];
    });

    test('path TIER 1 trả nguyên path, KHÔNG tải gì', () async {
      const path = 'assets/bits/biology/insects/bio_insect_cicada_001.webp';
      final resolved = await build().resolve(path);
      expect(resolved, path);
      expect(downloads, isEmpty);
      expect(cache.writes, 0);
    });

    test('cache miss ⇒ tải đúng URL 1 lần, ghi cache, trả path cache', () async {
      const path = 'assets/tier2/biology/insects/bio_insect_new_001.webp';
      final resolved = await build().resolve(path);

      expect(resolved, 'cache/biology_insects_bio_insect_new_001.webp');
      expect(downloads, [
        'https://pabhassaracitto.github.io/microview/$path',
      ]);
      expect(cache.files.keys, ['biology_insects_bio_insect_new_001.webp']);
      expect(cache.files.values.first, [1, 2, 3, 4]);
    });

    test('cache hit ⇒ KHÔNG tải lại lần hai', () async {
      const path = 'assets/tier2/biology/insects/bio_insect_new_001.webp';
      final service = build();

      final first = await service.resolve(path);
      final second = await service.resolve(path);

      expect(first, second);
      expect(downloads.length, 1, reason: 'lần hai phải đọc cache, không tải lại');
      expect(cache.writes, 1);
    });

    test('hai lần gọi SONG SONG cùng path ⇒ chỉ 1 request (gộp in-flight)',
        () async {
      const path = 'assets/tier2/geography/countries_asia/geo_new_001.webp';
      final service = build();

      final results = await Future.wait([
        service.resolve(path),
        service.resolve(path),
      ]);

      expect(results.first, results.last);
      expect(downloads.length, 1);
    });

    test('offline + chưa cache ⇒ null (UI hiện placeholder emoji realm)',
        () async {
      final service = Tier2Service(
        downloader: (url) async => null,
        cache: cache,
      );
      expect(
        await service.resolve('assets/tier2/biology/mammals/new_001.webp'),
        isNull,
      );
      expect(cache.writes, 0, reason: 'tải thất bại thì không ghi cache rác');
    });

    test('HTTP trả rỗng ⇒ null, không ghi cache', () async {
      final service = Tier2Service(
        downloader: (url) async => <int>[],
        cache: cache,
      );
      expect(
        await service.resolve('assets/tier2/art/paintings/new_001.webp'),
        isNull,
      );
      expect(cache.writes, 0);
    });

    test('ghi cache thất bại ⇒ null (không trả URL nửa vời)', () async {
      cache.failWrites = true;
      final service = build();
      expect(
        await service.resolve('assets/tier2/music/instruments/new_001.webp'),
        isNull,
      );
      expect(downloads.length, 1);
    });

    test('path rỗng ⇒ trả rỗng, không tải', () async {
      expect(await build().resolve(''), '');
      expect(downloads, isEmpty);
    });
  });
}
