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

  static PiperTTS? _engine;

  static Future<bool> get isInstalled async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/$modelFile').existsSync() &&
        File('${dir.path}/$configFile').existsSync();
  }

  static Future<void> install({
    void Function(int received, int total)? onProgress,
  }) async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    await _download(
      Uri.parse('$_baseUrl/$modelFile'),
      File('${dir.path}/$modelFile'),
      onProgress: onProgress,
    );
    await _download(
      Uri.parse('$_baseUrl/$configFile'),
      File('${dir.path}/$configFile'),
    );
  }

  static Future<void> _download(
    Uri url,
    File destination, {
    void Function(int received, int total)? onProgress,
  }) async {
    final client = HttpClient();
    final temp = File('${destination.path}.part');
    try {
      final request = await client.getUrl(url);
      request.followRedirects = true;
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Voice download failed: HTTP ${response.statusCode}');
      }
      final total = response.contentLength;
      var received = 0;
      final sink = temp.openWrite();
      try {
        await for (final chunk in response) {
          sink.add(chunk);
          received += chunk.length;
          onProgress?.call(received, total);
        }
      } finally {
        await sink.flush();
        await sink.close();
      }
      if (total > 0 && received != total) {
        throw const HttpException('Voice download was incomplete');
      }
      if (await destination.exists()) await destination.delete();
      await temp.rename(destination.path);
    } catch (_) {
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
    if (!await File(modelPath).exists() ||
        !await File(configPath).exists()) {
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
