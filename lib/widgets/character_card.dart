import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/character_model.dart';
import 'loading_widget.dart';

class CharacterCard extends StatelessWidget {
  const CharacterCard({super.key, required this.character});

  final Character character;

  static const _labels = _CharacterLabels();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.35)),
      ),
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.primary.withValues(alpha: 0.10),
                        colors.secondary.withValues(alpha: 0.06),
                        colors.surface,
                      ],
                    ),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: character.imageUrl,
                    placeholder: (context, _) => const LoadingWidget(),
                    imageBuilder: (context, imageProvider) => Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image(
                        image: imageProvider,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: colors.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: Icon(Icons.broken_image, color: colors.onSurface),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _valueOrDash(character.name),
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.secondary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _InfoRow(label: _labels.race, value: character.race),
            _InfoRow(label: _labels.gender, value: character.gender),
            _InfoRow(label: _labels.ki, value: character.ki),
            _InfoRow(label: _labels.affiliation, value: character.affiliation),
          ],
        ),
      ),
    );
  }

  static String _valueOrDash(String value) {
    final v = value.trim();
    return v.isEmpty ? _labels.emptyValue : v;
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final displayed = CharacterCard._valueOrDash(value);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              displayed,
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _CharacterLabels {
  const _CharacterLabels();

  final String race = 'Raza';
  final String gender = 'Género';
  final String ki = 'Ki base';
  final String affiliation = 'Afiliación';
  final String emptyValue = '—';
}
