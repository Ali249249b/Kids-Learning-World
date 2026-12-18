import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_tts/flutter_tts.dart';

import '../data/audio_files.dart';
import '../models/learning_item.dart';

/// Language codes used for speech.
const kUrdu = 'ur-PK';
const kEnglish = 'en-US';

/// A piece of text that is read aloud in one language.
class SpeechPart {
  const SpeechPart(this.text, this.language);

  final String text;
  final String language;
}

// Shared engines. They are private to this file; everything else goes
// through the functions below.
final FlutterTts _tts = FlutterTts();
final AudioPlayer _player = AudioPlayer();
bool _ttsReady = false;

// Raised each time new audio starts (or is stopped), so an older sequence
// stops by itself.
int _audioTurn = 0;

// Word key -> asset path of its recording, or null when there is none.
// Looking a file up is slow, so each answer is remembered.
final Map<String, String?> _recordingCache = {};

Future<String?> _findRecording(String key) async {
  if (_recordingCache.containsKey(key)) return _recordingCache[key];
  String? found;
  final name = audioFiles[key];
  if (name != null) {
    for (final ext in const ['mp3', 'm4a', 'wav']) {
      try {
        await rootBundle.load('assets/audio/$name.$ext');
        found = 'audio/$name.$ext';
        break;
      } catch (_) {
        // Try the next file type.
      }
    }
  }
  return _recordingCache[key] = found;
}

Future<void> _playAsset(String path) async {
  final done = _player.onPlayerComplete.first;
  await _player.play(AssetSource(path));
  await done.timeout(const Duration(seconds: 8), onTimeout: () {});
}

Future<void> _prepareTts() async {
  if (_ttsReady) return;
  await _tts.awaitSpeakCompletion(true);
  await _tts.setSpeechRate(0.35);
  await _tts.setVolume(1.0);
  _ttsReady = true;
}

// Uses the recording in assets/audio, otherwise the phone's voice.
Future<void> _sayOne(SpeechPart part) async {
  final recording =
      await _findRecording('${part.language.substring(0, 2)}:${part.text}');
  if (recording != null) {
    await _playAsset(recording);
    return;
  }
  await _prepareTts();
  await _tts.setLanguage(part.language);
  await _tts.speak(part.text);
}

/// Plays the parts one after another.
///
/// Returns false if other audio interrupted it.
Future<bool> playSequence(List<SpeechPart> parts) async {
  final turn = ++_audioTurn;
  try {
    await _tts.stop();
    await _player.stop();
    for (final part in parts) {
      if (turn != _audioTurn) return false;
      await _sayOne(part);
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
  } catch (e) {
    debugPrint('Audio error: $e');
  }
  return turn == _audioTurn;
}

/// Reads one word aloud.
Future<bool> speakWord(String word, String language) =>
    playSequence([SpeechPart(word, language)]);

/// Stops everything that is playing and cancels any sequence in progress.
Future<void> stopAudio() async {
  _audioTurn++;
  try {
    await _player.stop();
    await _tts.stop();
  } catch (e) {
    debugPrint('Audio stop error: $e');
  }
}

/// What is read aloud for a word. On the English alphabet page the English
/// voice says the English part and the Urdu voice only the meaning.
List<SpeechPart> wordParts(LearningItem item) {
  if (item.english.isEmpty) {
    return [SpeechPart(item.urdu, kUrdu)];
  }
  return [
    SpeechPart(item.english, kEnglish),
    if (item.urdu.contains(' - '))
      SpeechPart(item.urdu.split(' - ').last, kUrdu),
  ];
}
