import 'dart:io';

import 'package:flutter_piper_tts/flutter_piper_tts.dart';
import 'package:path_provider/path_provider.dart';

/// Downloads and manages the licensed Aegis Pakistani Urdu female Piper voice.
/// The model is fetched only after the user explicitly requests installation.
class UrduPiperVoice {
  UrduPiperVoice._();

  static const String modelFile = 'ur_PK-aegis_female-medium.onnx';
  static const String configFile = '$modelFile.json';
  static const String _baseUrl =
      'https://huggingface.co/mahwizzzz/piper-voice-ur-aegis-female/resolve/main';
  static const Duration _connectionTimeout = Duration(seconds: 30);
  static const Duration _requestTimeout = Duration(minutes: 2);
  static const Duration _downloadIdleTimeout = Duration(minutes: 8);

  static PiperTTS? _engine;

  static Future<bool> get isInstalled async {
    final dir = await getApplicationSupportDirectory();
    final model = File('${dir.path}/$modelFile');
    final config = File('${dir.path}/$configFile');
    if (!await model.exists() || !await config.exists()) return false;
    // A valid model is tens of megabytes; reject partial/empty downloads.
    return await model.length() > 1024 * 1024 &&
        await config.length() > 100;
  }

  static Future<void> install({
    void Function(int received, int total)? onProgress,
  }) async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);

    // Download the small config first, then the large model. Each file is
    // written to a temporary path and replaces the old file only when valid.
    await _download(
      Uri.parse('$_baseUrl/$configFile'),
      File('${dir.path}/$configFile'),
      minimumBytes: 100,
    );
    await _download(
      Uri.parse('$_baseUrl/$modelFile'),
      File('${dir.path}/$modelFile'),
      minimumBytes: 1024 * 1024,
      onProgress: onProgress,
    );

    if (!await isInstalled) {
      throw const FileSystemException(
        'Downloaded voice files did not pass validation.',
      );
    }
  }

  static Future<void> _download(
    Uri url,
    File destination, {
    int minimumBytes = 1,
    void Function(int received, int total)? onProgress,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = _connectionTimeout
      ..idleTimeout = const Duration(seconds: 60);
    final temp = File('${destination.path}.part');

    try {
      if (await temp.exists()) await temp.delete();

      final request = await client.getUrl(url).timeout(_requestTimeout);
      request.followRedirects = true;
      request.maxRedirects = 8;

      final response = await request.close().timeout(_requestTimeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Voice server returned HTTP ${response.statusCode}',
          uri: url,
        );
      }

      final total = response.contentLength;
      var received = 0;
      final sink = temp.openWrite();
      try {
        await for (final chunk in response.timeout(_downloadIdleTimeout)) {
          sink.add(chunk);
          received += chunk.length;
          onProgress?.call(received, total);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      if (received < minimumBytes) {
        throw HttpException(
          'Voice file is too small: $received bytes.',
          uri: url,
        );
      }
      if (total > 0 && received != total) {
        throw HttpException(
          'Incomplete voice download: received $received of $total bytes.',
          uri: url,
        );
      }

      // Keep any previously valid file until the replacement is complete.
      if (await destination.exists()) await destination.delete();
      await temp.rename(destination.path);
    } on SocketException {
      if (await temp.exists()) await temp.delete();
      rethrow;
    } on HttpException {
      if (await temp.exists()) await temp.delete();
      rethrow;
    } on Exception {
      if (await temp.exists()) await temp.delete();
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  static Future<void> speak(String text) async {
    final dir = await getApplicationSupportDirectory();
    final modelPath = '${dir.path}/$modelFile';
    final configPath = '${dir.path}/$configFile';
    if (!await isInstalled) {
      throw StateError('Urdu female voice is not installed yet.');
    }
    _engine ??= await PiperTTS.create(
      modelPath: modelPath,
      configPath: configPath,
    );
    await _engine!.speak(
      text,
      phonemizerStrategy: PhonemizerStrategy.neuralWord,
    );
  }

  static Future<void> stop() async {
    await _engine?.stop();
  }

  static Future<void> dispose() async {
    await _engine?.dispose();
    _engine = null;
  }
}
