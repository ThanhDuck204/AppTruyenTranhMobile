import 'package:flutter_test/flutter_test.dart';
import 'package:demo/data/repositories/comic_repository.dart';

/// Unit tests for ComicRepository
/// Run: flutter test test/repositories/comic_repository_test.dart
void main() {
  group('ComicRepository', () {
    late ComicRepository comicRepository;

    setUp(() {
      comicRepository = ComicRepository();
    });

    test('should create instance', () {
      expect(comicRepository, isNotNull);
    });

    test('getComics should return List of Comics', () async {
      final comics = await comicRepository.getComics(page: 1);
      
      expect(comics, isA<List>());
      expect(comics.isNotEmpty, true);
    });

    test('searchComics should return List', () async {
      final results = await comicRepository.searchComics('test');
      
      expect(results, isA<List>());
    });

    test('getGenres should return List', () async {
      final genres = await comicRepository.getGenres();
      
      expect(genres, isA<List>());
      expect(genres.isNotEmpty, true);
    });

    test('getCacheStats should return Map with counts', () {
      final stats = comicRepository.getCacheStats();
      
      expect(stats, isA<Map<String, int>>());
      expect(stats.containsKey('cachedPages'), true);
      expect(stats.containsKey('totalComics'), true);
    });

    test('hasCachedData should return bool', () {
      final hasCached = comicRepository.hasCachedData();
      
      expect(hasCached, isA<bool>());
    });
  });
}

