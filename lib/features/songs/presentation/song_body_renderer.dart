import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chordpro/chord_pro_renderer.dart';
import 'chordpro/song_display_settings.dart';
import 'song_toolbar.dart';

import '../domain/chordpro/parser.dart';
import '../domain/chordpro/resolve_chords.dart';

/// The single seam for rendering a song's ChordPro content.
///
/// v1 renders through [ChordProRenderer] (the ported `@hosanna/shared`
/// renderer) with the current [SongDisplaySettings]. Any future parser/renderer
/// swap happens here without touching the rest of the song feature.
///
/// Publishes the [ChordProDocument] to [songCurrentDocumentProvider] so the
/// toolbar can display the variant switcher without prop-drilling.
///
/// Transposition is passed in resolved for the current song so the first frame
/// after switching songs never renders with the previous song's transpose.
class SongBodyRenderer extends ConsumerStatefulWidget {
  const SongBodyRenderer({
    super.key,
    required this.document,
    required this.transpose,
    required this.capo,
    required this.variantId,
    this.scrollController,
    this.notes,
    this.bottomInset = 0,
    this.onYoutubeTap,
  });

  final ChordProDocument document;
  final int transpose;
  final int capo;
  final String variantId;

  /// Optional external controller for auto-scroll / programmatic scrolling.
  final ScrollController? scrollController;

  /// Optional musician notes shown in a card below the song metadata header.
  final String? notes;

  /// Extra bottom padding so floating overlays never hide the last lines.
  final double bottomInset;

  /// Opens the YouTube player from the header pill.
  final VoidCallback? onYoutubeTap;

  @override
  ConsumerState<SongBodyRenderer> createState() => _SongBodyRendererState();
}

class _SongBodyRendererState extends ConsumerState<SongBodyRenderer> {
  int _documentGeneration = 0;

  @override
  void initState() {
    super.initState();
    _publishDocument();
  }

  @override
  void didUpdateWidget(covariant SongBodyRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.document, widget.document)) {
      _publishDocument();
    }
  }

  void _publishDocument() {
    final doc = widget.document;
    final generation = ++_documentGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _documentGeneration) return;
      ref.read(songCurrentDocumentProvider.notifier).state = doc;

      final currentId = ref.read(songDisplaySettingsProvider).variantId;
      final ver = selectVersion(doc, currentId);
      final defaults = resolveVariantDefaults(
        doc.defaultVersion,
        currentId == 'default' ? null : ver,
      );
      ref
          .read(songDisplaySettingsProvider.notifier)
          .seedDirectiveDefaults(
            keyShift: defaults.transpose,
            capo: defaults.capo,
          );

      final stillExists = doc.variants.any((v) => v.id == currentId);
      if (!stillExists && currentId != 'default') {
        Future<void>(() {
          if (!mounted) return;
          ref
              .read(songDisplaySettingsProvider.notifier)
              .setVariantId('default');
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Everything but the transient auto-scroll speed affects rendering.
    final s = ref.watch(
      songDisplaySettingsProvider.select(
        (s) => (
          showChords: s.showChords,
          twoColumn: s.twoColumn,
          fontSize: s.fontSize,
          instrument: s.instrument,
          showDiagrams: s.showDiagrams,
          sectionColorBackground: s.sectionColorBackground,
          chordNotationId: s.chordNotationId,
          instrumentPreferences: s.instrumentPreferences,
        ),
      ),
    );
    return ChordProRenderer(
      document: widget.document,
      notes: widget.notes,
      showChords: s.showChords,
      transpose: widget.transpose,
      capo: widget.capo,
      twoColumn: s.twoColumn,
      fontSize: s.fontSize,
      instrument: s.instrument,
      showDiagrams: s.showDiagrams,
      sectionColorBackground: s.sectionColorBackground,
      scrollController: widget.scrollController,
      variantId: widget.variantId,
      chordNotationId: s.chordNotationId,
      instrumentPreferences: s.instrumentPreferences,
      bottomInset: widget.bottomInset,
      onKeyTap: () => showSongControlsSheet(context),
      onYoutubeTap: widget.onYoutubeTap,
    );
  }
}
