import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import '../models/comic.dart';
import '../models/genre.dart';
import '../models/comic_chapter.dart';
import 'comic_cache_service.dart';
import '../../utils/http_client_helper.dart';

/// Comic service
/// Handles comic fetching, searching, and genre operations
class ComicService {
  static const String _baseUrl =
      'http://100.106.96.81:5076';

  // Public getter for building absolute URLs
  static String get baseUrl => _baseUrl;

  // Cache service instance
  final ComicCacheService _cacheService = ComicCacheService();

  // Create HTTP client with SSL configuration
  http.Client _createClient() {
    return IOClient(HttpClientHelper.createHttpClient());
  }

  // ==================== FETCH COMICS ====================

  /// Fetch comics by page with caching support
  Future<List<Comic>> fetchComics({
    int page = 1,
    bool forceRefresh = false,
  }) async {
    // Check cache first if not forcing refresh
    if (!forceRefresh) {
      final cached = _cacheService.getCachedComics(page);
      if (cached != null) {
        print('💾 Using cached comics for page $page');
        return cached;
      }
    }

    try {
      print('=== ComicService: Fetching comics from API, page: $page ===');
      final uri = Uri.parse('$_baseUrl/api/Comics/page?page=$page');
      print('🌐 Request URL: $uri');

      final client = _createClient();
      final response = await client.get(
        uri,
        headers: {
          'Accept': 'text/plain',
          'User-Agent': 'demo-app/1.0 (flutter)',
        },
      ).timeout(const Duration(seconds: 15));
      client.close();

      print('📡 Response status: ${response.statusCode}');
      print('📏 Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> jsonData = json.decode(response.body);
          print('📦 JSON parsed successfully');
          final parsed = ComicsResponse.fromJson(jsonData);

          print('✅ Successfully parsed ${parsed.values.length} comics');
          for (int i = 0; i < parsed.values.length && i < 3; i++) {
            print('📚 Comic ${i + 1}: ${parsed.values[i].name}');
          }

          // Cache the results
          _cacheService.setCachedComics(page, parsed.values);

          return parsed.values;
        } catch (parseError) {
          print('❌ JSON parse error: $parseError');
          print('📄 Response body preview: ${response.body.substring(
              0, response.body.length > 500 ? 500 : response.body.length)}');
          return [];
        }
      } else {
        print('❌ HTTP error: ${response.statusCode}');
        print('📄 Response body: ${response.body}');
        return [];
      }
    } on TimeoutException catch (e) {
      print('❌ Timeout error: $e');
      return [];
    } on SocketException catch (e) {
      print('❌ Socket error: $e');
      return [];
    } catch (e) {
      print('❌ Network error: $e');
      return [];
    }
  }

  /// Fetch all comics from pages 1-20
  Future<List<Comic>> fetchAllComics() async {
    try {
      print('Starting to fetch all comics from all pages...');
      final List<Comic> allComics = [];
      final Set<String> seenIds = {};

      for (int page = 1; page <= 20; page++) {
        print('Fetching page $page...');
        final List<Comic> pageComics = await fetchComics(page: page);

        for (final comic in pageComics) {
          if (!seenIds.contains(comic.comicId)) {
            allComics.add(comic);
            seenIds.add(comic.comicId);
          }
        }

        if (page < 20) {
          await Future.delayed(const Duration(milliseconds: 300));
        }
      }

      print('Total unique comics fetched: ${allComics.length}');
      return allComics;
    } catch (e) {
      print('Error fetching all comics: $e');
      return [];
    }
  }

  // ==================== SEARCH COMICS ====================

  /// Search comics by keyword
  Future<List<Comic>> searchComics(String query) async {
    try {
      print('=== ComicService: Searching comics with query: $query ===');
      if (query.isEmpty) {
        return await fetchComics(page: 1);
      }

      final uri = Uri.parse('$_baseUrl/api/Comics/search?keyword=$query');
      print('🌐 Search URL: $uri');

      final client = _createClient();
      final response = await client.get(
        uri,
        headers: {
          'Accept': 'text/plain',
          'User-Agent': 'demo-app/1.0 (flutter)',
        },
      ).timeout(const Duration(seconds: 15));
      client.close();

      print('📡 Search response status: ${response.statusCode}');
      print('📏 Search response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> jsonData = json.decode(response.body);
          print('📦 Search JSON parsed successfully');

          final ComicsResponse comicsResponse =
              ComicsResponse.fromJson(jsonData);
          print(
              '✅ Successfully parsed ${comicsResponse.values.length} search results');

          return comicsResponse.values;
        } catch (parseError) {
          print('❌ Search JSON parse error: $parseError');
          print('📄 Search response body preview: ${response.body.substring(
              0, response.body.length > 500 ? 500 : response.body.length)}');
          return [];
        }
      } else {
        print('❌ Search HTTP error: ${response.statusCode}');
        print('📄 Search response body: ${response.body}');
        return [];
      }
    } catch (e) {
      print('❌ Search network error: $e');
      return [];
    }
  }

  // ==================== COMIC DETAILS ====================

  /// Fetch comic details by ID
  Future<Comic?> fetchComicDetails(
    String comicId, {
    bool forceRefresh = false,
  }) async {
    try {
      print('=== ComicService: Fetching comic details for ID: $comicId ===');
      final uri = Uri.parse('$_baseUrl/api/Comics/$comicId');
      print('🌐 Request URL: $uri');

      final client = _createClient();
      final response = await client.get(
        uri,
        headers: {
          'Accept': 'text/plain',
          'User-Agent': 'demo-app/1.0 (flutter)',
        },
      ).timeout(const Duration(seconds: 15));
      client.close();

      print('📡 Response status: ${response.statusCode}');
      print('📏 Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> jsonData = json.decode(response.body);
          print('📦 JSON parsed successfully');
          final comic = Comic.fromJson(jsonData);
          print('✅ Successfully parsed comic: ${comic.name}');

          return comic;
        } catch (parseError) {
          print('❌ JSON parse error: $parseError');
          print('📄 Response body preview: ${response.body.substring(
              0, response.body.length > 500 ? 500 : response.body.length)}');
          return null;
        }
      } else {
        print('❌ HTTP error: ${response.statusCode}');
        print('📄 Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Network error: $e');
      return null;
    }
  }

  // ==================== GENRES ====================

  /// Fetch all genres
  Future<List<Genre>> fetchGenres() async {
    try {
      print('=== ComicService: Fetching genres from API ===');
      final uri = Uri.parse('$_baseUrl/api/Genres');
      print('🌐 Request URL: $uri');

      final client = _createClient();
      final response = await client.get(
        uri,
        headers: {
          'Accept': 'text/plain',
          'User-Agent': 'demo-app/1.0 (flutter)',
        },
      ).timeout(const Duration(seconds: 15));
      client.close();

      print('📡 Response status: ${response.statusCode}');
      print('📏 Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> jsonData = json.decode(response.body);
          print('📦 JSON parsed successfully');
          final parsed = GenresResponse.fromJson(jsonData);

          print('✅ Successfully parsed ${parsed.values.length} genres');
          for (int i = 0; i < parsed.values.length && i < 5; i++) {
            print('🎭 Genre ${i + 1}: ${parsed.values[i].name}');
          }
          return parsed.values;
        } catch (parseError) {
          print('❌ JSON parse error: $parseError');
          print('📄 Response body preview: ${response.body.substring(
              0, response.body.length > 500 ? 500 : response.body.length)}');
          return [];
        }
      } else {
        print('❌ HTTP error: ${response.statusCode}');
        print('📄 Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      print('❌ Network error: $e');
      return [];
    }
  }

  /// Fetch comics by genre ID
  Future<List<Comic>> fetchComicsByGenre(String genreId) async {
    try {
      print('=== ComicService: Fetching comics by genre ID: $genreId ===');
      final uri = Uri.parse('$_baseUrl/api/Comics/genre/$genreId');
      print('🌐 Request URL: $uri');

      final client = _createClient();
      final response = await client.get(
        uri,
        headers: {
          'Accept': 'text/plain',
          'User-Agent': 'demo-app/1.0 (flutter)',
        },
      ).timeout(const Duration(seconds: 15));
      client.close();

      print('📡 Response status: ${response.statusCode}');
      print('📏 Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> jsonData = json.decode(response.body);
          print('📦 JSON parsed successfully');
          final parsed = ComicsResponse.fromJson(jsonData);

          print('✅ Successfully parsed ${parsed.values.length} comics for genre');
          return parsed.values;
        } catch (parseError) {
          print('❌ JSON parse error: $parseError');
          print('📄 Response body preview: ${response.body.substring(
              0, response.body.length > 500 ? 500 : response.body.length)}');
          return [];
        }
      } else {
        print('❌ HTTP error: ${response.statusCode}');
        print('📄 Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      print('❌ Network error: $e');
      return [];
    }
  }

  // ==================== UTILITIES ====================

  /// Test API connectivity
  Future<bool> testApi() async {
    try {
      print('Testing API connection...');
      final List<Comic> comics = await fetchComics(page: 1);
      final bool isWorking = comics.isNotEmpty;
      print('API test result: $isWorking');
      return isWorking;
    } catch (e) {
      print('API test error: $e');
      return false;
    }
  }
}

