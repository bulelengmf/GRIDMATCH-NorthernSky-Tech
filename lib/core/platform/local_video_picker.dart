import 'dart:io';

import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Hasil pemilihan file video .mp4 lokal via SAF (tanpa menyalin ke cache).
class PickedVideoFile {
  const PickedVideoFile({
    required this.uri,
    required this.name,
  });

  final String uri;
  final String name;
}

/// Hasil pembungkus picker video beserta status batal atau pesan error.
class LocalVideoPickResult {
  const LocalVideoPickResult({
    this.file,
    this.errorMessage,
    this.wasCancelled = false,
  });

  final PickedVideoFile? file;
  final String? errorMessage;
  final bool wasCancelled;
}

/// Helper SAF Android untuk memilih & memvalidasi Persistable URI video .mp4 lokal.
abstract final class LocalVideoPicker {
  static const MethodChannel _channel =
      MethodChannel('com.northernsky.gridmatch/video_picker');

  /// Membuka pemilih dokumen Android (ACTION_OPEN_DOCUMENT) khusus video/mp4.
  static Future<LocalVideoPickResult> pickMp4() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('pickMp4Uri');
      if (result == null) {
        return const LocalVideoPickResult(wasCancelled: true);
      }

      final uri = result['uri'] as String?;
      final name = (result['name'] as String?) ?? 'match_video.mp4';

      if (uri == null || uri.isEmpty) {
        return const LocalVideoPickResult(
          errorMessage:
              'Unable to access the selected video URI. Please check permissions.',
        );
      }

      // Validasi ekstensi .mp4 bila nama file memiliki ekstensi eksplisit.
      if (name.contains('.') && !name.toLowerCase().endsWith('.mp4')) {
        return const LocalVideoPickResult(
          errorMessage: 'Unsupported format. Please select an .mp4 video file.',
        );
      }

      if (!uri.startsWith('content://') && !File(uri).existsSync()) {
        return const LocalVideoPickResult(
          errorMessage: 'The selected video file could not be found or was moved.',
        );
      }

      return LocalVideoPickResult(
        file: PickedVideoFile(uri: uri, name: name),
      );
    } on PlatformException {
      return const LocalVideoPickResult(
        errorMessage:
            'Failed to open local video picker. Please check storage permissions.',
      );
    } catch (_) {
      return const LocalVideoPickResult(
        errorMessage: 'Failed to open local video picker.',
      );
    }
  }

  /// Memeriksa ulang apakah URI content:// atau path file lokal masih dapat diakses.
  static Future<bool> canAccessUri(String uri) async {
    if (uri.isEmpty) return false;
    if (!uri.startsWith('content://')) {
      return File(uri).existsSync();
    }

    try {
      final ok = await _channel.invokeMethod<bool>(
        'canAccessUri',
        {'uri': uri},
      );
      return ok ?? false;
    } on MissingPluginException {
      // Pada test runner non-Android, izinkan inisialisasi ditangani controller.
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Membuat VideoPlayerController sesuai skema content:// atau path file lokal.
  static VideoPlayerController createController(String uri) {
    if (uri.startsWith('content://')) {
      return VideoPlayerController.contentUri(Uri.parse(uri));
    }
    return VideoPlayerController.file(File(uri));
  }
}
