import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/db/database.dart';
import '../features/services/data/service_repository.dart';
import '../features/songs/data/song_repository.dart';
import '../features/songs/domain/library_controller.dart';

/// Publishes a small offline snapshot for Android launcher widgets.
class AndroidWidgetBridge {
  AndroidWidgetBridge(this._container);

  static const _channel = MethodChannel('live.hosanna.music/widgets');
  final ProviderContainer _container;

  Future<void> refresh() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    try {
      final library = _container.read(libraryControllerProvider);
      final songs =
          _container.read(songsStreamProvider).valueOrNull ?? const <SongRow>[];
      final services =
          _container.read(servicesStreamProvider).valueOrNull ??
          const <ServiceRow>[];
      final songById = {for (final song in songs) song.id: song};
      final recent = library.recentIds
          .map((id) => songById[id])
          .whereType<SongRow>()
          .take(3)
          .map((song) => {'id': song.id, 'title': song.title})
          .toList();
      final favorites = library.favoriteIds
          .map((id) => songById[id])
          .whereType<SongRow>()
          .take(3)
          .map((song) => {'id': song.id, 'title': song.title})
          .toList();
      final service = nextUpcomingService(services);

      await _channel.invokeMethod<void>(
        'update',
        jsonEncode({
          'recent': recent,
          'favorites': favorites,
          'service': service == null
              ? null
              : {'id': service.id, 'name': service.name, 'date': service.date},
        }),
      );
    } on MissingPluginException {
      // The bridge is Android-only.
    } on PlatformException {
      // A stale widget snapshot is preferable to interrupting app startup.
    }
  }
}
