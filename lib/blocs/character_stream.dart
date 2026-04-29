import 'dart:async';

import '../models/character_model.dart';
import '../services/character_service.dart';

class CharacterStream {
  CharacterStream({CharacterService? service})
    : _service = service ?? CharacterService();

  final CharacterService _service;
  final StreamController<Character> _controller =
      StreamController<Character>.broadcast();
  final Set<int> _seenIds = <int>{};
  bool _avoidRepeats = true;

  Stream<Character> get stream => _controller.stream;
  Sink<Character> get sink => _controller.sink;

  bool get avoidRepeats => _avoidRepeats;
  set avoidRepeats(bool value) {
    if (_avoidRepeats == value) return;
    _avoidRepeats = value;
    _seenIds.clear();
  }

  void emitCharacter(Character character) {
    if (_avoidRepeats && character.id != 0) {
      _seenIds.add(character.id);
    }
    sink.add(character);
  }

  Future<void> emitRandomCharacter() async {
    try {
      final character = await _service.fetchRandomCharacter(
        excludedIds: _avoidRepeats ? _seenIds : null,
      );
      emitCharacter(character);
    } catch (e) {
      _controller.addError(e);
    }
  }

  void dispose() {
    _controller.close();
  }
}
