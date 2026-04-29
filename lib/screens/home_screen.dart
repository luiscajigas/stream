import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../blocs/character_stream.dart';
import '../models/character_model.dart';
import '../widgets/character_card.dart';
import '../widgets/loading_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CharacterStream _characterStream = CharacterStream();

  Timer? _autoTimer;
  StreamSubscription<Character>? _characterSub;
  bool _autoModeEnabled = false;
  bool _avoidRepeatsEnabled = true;
  bool _isLoading = false;
  Character? _currentCharacter;
  final List<Character> _history = <Character>[];
  final Set<int> _favoriteIds = <int>{};

  @override
  void initState() {
    super.initState();
    _characterStream.avoidRepeats = _avoidRepeatsEnabled;
    _characterSub = _characterStream.stream.listen((character) {
      _currentCharacter = character;
      _addToHistory(character);
    });
    _loadNextCharacter();
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _characterSub?.cancel();
    _characterStream.dispose();
    super.dispose();
  }

  Future<void> _loadNextCharacter() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      await _characterStream.emitRandomCharacter();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _toggleAutoMode() {
    setState(() => _autoModeEnabled = !_autoModeEnabled);

    if (_autoModeEnabled) {
      _autoTimer?.cancel();
      _autoTimer = Timer.periodic(_Ui.autoInterval, (_) {
        if (!mounted) return;
        _loadNextCharacter();
      });
    } else {
      _autoTimer?.cancel();
      _autoTimer = null;
    }
  }

  void _setAvoidRepeats(bool value) {
    setState(() => _avoidRepeatsEnabled = value);
    _characterStream.avoidRepeats = value;
  }

  void _addToHistory(Character character) {
    if (character.id == 0) return;

    final existingIndex = _history.indexWhere((c) => c.id == character.id);
    if (existingIndex != -1) {
      _history.removeAt(existingIndex);
    }
    _history.insert(0, character);

    if (_history.length > _Ui.maxHistoryItems) {
      _history.removeRange(_Ui.maxHistoryItems, _history.length);
    }
  }

  bool _isFavorite(Character character) => _favoriteIds.contains(character.id);

  void _toggleFavorite() {
    final character = _currentCharacter;
    if (character == null || character.id == 0) return;

    setState(() {
      if (_favoriteIds.contains(character.id)) {
        _favoriteIds.remove(character.id);
      } else {
        _favoriteIds.add(character.id);
      }
    });

    final isFavNow = _favoriteIds.contains(character.id);
    final message = isFavNow ? _Ui.addedToFavorites : _Ui.removedFromFavorites;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 900),
      ),
    );
  }

  List<Character> _favoritesList() {
    final favs = <Character>[];
    for (final c in _history) {
      if (_favoriteIds.contains(c.id)) {
        favs.add(c);
      }
    }
    return favs;
  }

  void _openCollectionSheet(_CollectionMode mode) {
    final items = switch (mode) {
      _CollectionMode.history => _history,
      _CollectionMode.favorites => _favoritesList(),
    };

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        final title = mode == _CollectionMode.favorites
            ? _Ui.favoritesTitle
            : _Ui.historyTitle;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (mode == _CollectionMode.history && _history.isNotEmpty)
                      TextButton.icon(
                        onPressed: () {
                          setState(() => _history.clear());
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text(_Ui.clear),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Text(
                      mode == _CollectionMode.favorites
                          ? _Ui.favoritesEmpty
                          : _Ui.historyEmpty,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.75),
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final character = items[index];
                        final isFav = _favoriteIds.contains(character.id);
                        return ListTile(
                          leading: _Thumb(imageUrl: character.imageUrl),
                          title: Text(character.name),
                          subtitle: Text(
                            '${character.race} • ${character.affiliation}'
                                .trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            onPressed: () {
                              setState(() {
                                if (isFav) {
                                  _favoriteIds.remove(character.id);
                                } else {
                                  _favoriteIds.add(character.id);
                                }
                              });
                            },
                            icon: Icon(
                              isFav ? Icons.star : Icons.star_border,
                              color: isFav
                                  ? Theme.of(context).colorScheme.secondary
                                  : null,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            _characterStream.emitCharacter(character);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text(_Ui.aboutTitle),
          content: Text(
            _Ui.aboutMessage,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withValues(alpha: 0.82),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(_Ui.close),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final current = _currentCharacter;
    final isFav = current != null ? _isFavorite(current) : false;

    return Scaffold(
      appBar: AppBar(
        title: const Text(_Ui.appTitle),
        actions: [
          IconButton(
            onPressed: current == null ? null : _toggleFavorite,
            tooltip: isFav ? _Ui.unfavorite : _Ui.favorite,
            icon: Icon(isFav ? Icons.star : Icons.star_border),
          ),
          IconButton(
            onPressed: _history.isEmpty
                ? null
                : () => _openCollectionSheet(_CollectionMode.history),
            tooltip: _Ui.historyTitle,
            icon: const Icon(Icons.history),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: _toggleAutoMode,
              tooltip: _autoModeEnabled
                  ? _Ui.autoModeDisable
                  : _Ui.autoModeEnable,
              icon: Icon(_autoModeEnabled ? Icons.pause : Icons.play_arrow),
            ),
          ),
        ],
      ),
      drawer: _AppDrawer(
        autoModeEnabled: _autoModeEnabled,
        onToggleAutoMode: () {
          Navigator.of(context).maybePop();
          _toggleAutoMode();
        },
        avoidRepeatsEnabled: _avoidRepeatsEnabled,
        onToggleAvoidRepeats: (value) {
          Navigator.of(context).maybePop();
          _setAvoidRepeats(value);
        },
        onNextCharacter: () {
          Navigator.of(context).maybePop();
          _loadNextCharacter();
        },
        onOpenHistory: () {
          Navigator.of(context).maybePop();
          _openCollectionSheet(_CollectionMode.history);
        },
        onOpenFavorites: () {
          Navigator.of(context).maybePop();
          _openCollectionSheet(_CollectionMode.favorites);
        },
        onAbout: () {
          Navigator.of(context).maybePop();
          _showAboutDialog();
        },
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.6, -0.8),
                  radius: 1.2,
                  colors: [
                    colors.primary.withValues(alpha: 0.18),
                    colors.surface.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      _autoModeEnabled ? Icons.autorenew : Icons.bolt,
                      color: _autoModeEnabled
                          ? colors.primary
                          : colors.secondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _autoModeEnabled ? _Ui.autoModeOn : _Ui.autoModeOff,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurface.withValues(alpha: 0.75),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_avoidRepeatsEnabled)
                      _TagChip(
                        icon: Icons.filter_alt,
                        label: _Ui.noRepeats,
                        color: colors.secondary,
                      ),
                    const SizedBox(width: 8),
                    if (current != null && isFav)
                      _TagChip(
                        icon: Icons.star,
                        label: _Ui.favChip,
                        color: colors.secondary,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: StreamBuilder<Character>(
                    stream: _characterStream.stream,
                    builder: (context, snapshot) {
                      Widget content;

                      if (snapshot.hasError) {
                        content = _ErrorState(onRetry: _loadNextCharacter);
                      } else if (snapshot.hasData) {
                        final character = snapshot.data!;
                        content = AnimatedSwitcher(
                          duration: _Ui.switchDuration,
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: CharacterCard(
                            key: ValueKey<int>(character.id),
                            character: character,
                          ),
                        );
                      } else {
                        content = const LoadingWidget();
                      }

                      return Stack(
                        children: [
                          Positioned.fill(child: content),
                          if (_isLoading)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: colors.surface.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const LoadingWidget(),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _loadNextCharacter,
                    icon: const Icon(Icons.catching_pokemon),
                    label: const Text(_Ui.nextCharacter),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _Ui.autoHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off, size: 48, color: colors.secondary),
            const SizedBox(height: 12),
            Text(
              _Ui.errorTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _Ui.errorMessage,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text(_Ui.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.autoModeEnabled,
    required this.onToggleAutoMode,
    required this.avoidRepeatsEnabled,
    required this.onToggleAvoidRepeats,
    required this.onNextCharacter,
    required this.onOpenHistory,
    required this.onOpenFavorites,
    required this.onAbout,
  });

  final bool autoModeEnabled;
  final VoidCallback onToggleAutoMode;
  final bool avoidRepeatsEnabled;
  final ValueChanged<bool> onToggleAvoidRepeats;
  final VoidCallback onNextCharacter;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenFavorites;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primary.withValues(alpha: 0.25),
                    colors.secondary.withValues(alpha: 0.10),
                    colors.surface,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.bolt, color: colors.secondary),
                  const SizedBox(height: 10),
                  Text(
                    _Ui.appTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _Ui.drawerSubtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.catching_pokemon),
              title: const Text(_Ui.nextCharacter),
              onTap: onNextCharacter,
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text(_Ui.historyTitle),
              onTap: onOpenHistory,
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text(_Ui.favoritesTitle),
              onTap: onOpenFavorites,
            ),
            SwitchListTile(
              secondary: Icon(
                autoModeEnabled ? Icons.autorenew : Icons.schedule,
                color: autoModeEnabled ? colors.primary : null,
              ),
              title: const Text(_Ui.autoModeMenu),
              subtitle: Text(
                autoModeEnabled ? _Ui.autoEvery4s : _Ui.autoDisabled,
              ),
              value: autoModeEnabled,
              onChanged: (_) => onToggleAutoMode(),
            ),
            SwitchListTile(
              secondary: Icon(
                avoidRepeatsEnabled ? Icons.filter_alt : Icons.filter_alt_off,
                color: avoidRepeatsEnabled ? colors.secondary : null,
              ),
              title: const Text(_Ui.noRepeatsTitle),
              subtitle: Text(
                avoidRepeatsEnabled ? _Ui.noRepeatsOn : _Ui.noRepeatsOff,
              ),
              value: avoidRepeatsEnabled,
              onChanged: onToggleAvoidRepeats,
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text(_Ui.aboutTitle),
              onTap: onAbout,
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.7)),
        color: colors.surface.withValues(alpha: 0.35),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.85),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 44,
        height: 44,
        child: DecoratedBox(
          decoration: BoxDecoration(color: colors.surfaceContainerHighest),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (context, _) => const SizedBox.shrink(),
            errorWidget: (context, url, error) => Icon(
              Icons.broken_image,
              color: colors.onSurface.withValues(alpha: 0.75),
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}

enum _CollectionMode { history, favorites }

class _Ui {
  const _Ui();

  static const String appTitle = 'Dragon Ball Character Explorer';
  static const String nextCharacter = 'Siguiente personaje';
  static const String retry = 'Reintentar';
  static const String errorTitle = 'No se pudo cargar el personaje';
  static const String errorMessage = 'Revisa tu conexión e inténtalo de nuevo.';
  static const String autoHint =
      'Activa el modo automático para recibir un personaje nuevo cada 4 segundos.';

  static const String autoModeOn = 'Modo automático activado';
  static const String autoModeOff = 'Modo manual';
  static const String autoModeEnable = 'Activar modo automático';
  static const String autoModeDisable = 'Desactivar modo automático';
  static const String autoModeMenu = 'Modo automático';
  static const String autoEvery4s = 'Cada 4 segundos';
  static const String autoDisabled = 'Desactivado';
  static const String noRepeats = 'Sin repetir';
  static const String noRepeatsTitle = 'Evitar repetidos';
  static const String noRepeatsOn = 'Reduce personajes repetidos';
  static const String noRepeatsOff = 'Puede repetir personajes';
  static const String favChip = 'Favorito';
  static const String favorite = 'Agregar a favoritos';
  static const String unfavorite = 'Quitar de favoritos';
  static const String favoritesTitle = 'Favoritos';
  static const String historyTitle = 'Historial';
  static const String historyEmpty = 'Aún no hay historial.';
  static const String favoritesEmpty = 'Aún no tienes favoritos.';
  static const String clear = 'Limpiar';
  static const String addedToFavorites = 'Agregado a favoritos';
  static const String removedFromFavorites = 'Quitado de favoritos';
  static const String aboutTitle = 'Acerca de';
  static const String aboutMessage =
      'Explora personajes de Dragon Ball de forma aleatoria usando StreamController para manejar el flujo de datos.\n\nFuente: https://dragonball-api.com/api/characters';
  static const String close = 'Cerrar';
  static const String drawerSubtitle = 'Menú y controles rápidos';

  static const Duration switchDuration = Duration(milliseconds: 350);
  static const Duration autoInterval = Duration(seconds: 4);
  static const int maxHistoryItems = 25;
}
