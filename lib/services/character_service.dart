import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../models/character_model.dart';

class CharacterServiceException implements Exception {
  const CharacterServiceException(this.cause);

  final Object cause;
}

class CharacterService {
  static const String _baseUrl = 'https://dragonball-api.com/api/characters';

  final http.Client _client;
  final Random _random;
  List<Character>? _cachedCharacters;

  CharacterService({http.Client? client, Random? random})
    : _client = client ?? http.Client(),
      _random = random ?? Random();

  Future<List<Character>> fetchCharacters({bool forceRefresh = false}) async {
    try {
      if (!forceRefresh && _cachedCharacters != null) {
        return _cachedCharacters!;
      }

      final response = await _client.get(Uri.parse(_baseUrl));

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Respuesta inesperada');
      }

      final items = decoded['items'];
      if (items is! List) {
        throw Exception('Sin datos de personajes');
      }

      if (items.isEmpty) {
        throw Exception('Lista vacía de personajes');
      }

      final characters = <Character>[];
      for (final item in items) {
        if (item is Map<String, dynamic>) {
          characters.add(Character.fromJson(item));
        }
      }

      if (characters.isEmpty) {
        throw Exception('Sin personajes válidos');
      }

      _cachedCharacters = characters;
      return characters;
    } catch (e) {
      throw CharacterServiceException(e);
    }
  }

  Future<Character> fetchRandomCharacter({Set<int>? excludedIds}) async {
    try {
      final characters = await fetchCharacters();

      final excluded = excludedIds ?? const <int>{};
      final candidates = excluded.isEmpty
          ? characters
          : characters.where((c) => !excluded.contains(c.id)).toList();

      final pool = candidates.isEmpty ? characters : candidates;
      return pool[_random.nextInt(pool.length)];
    } catch (e) {
      throw CharacterServiceException(e);
    }
  }
}
