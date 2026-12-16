import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_tts/flutter_tts.dart';

import 'urdu_piper_voice.dart';

void main() {
  runApp(const KidsLearningWorldApp());
}

// Shared text-to-speech engine.
final FlutterTts _tts = FlutterTts();

final AudioPlayer _player = AudioPlayer();

// Raised each time new audio starts, so an older sequence stops.
int _audioTurn = 0;

Future<void> _playAsset(String path) async {
  final done = _player.onPlayerComplete.first;
  await _player.play(AssetSource(path));
  await done.timeout(const Duration(seconds: 8), onTimeout: () {});
}

// Uses the file in assets/audio, otherwise the phone's text-to-speech.
Future<void> _sayOne(String word, String language) async {
  final name = audioFiles['${language.substring(0, 2)}:$word'];
  if (name != null) {
    for (final ext in ['mp3', 'm4a', 'wav']) {
      try {
        await rootBundle.load('assets/audio/$name.$ext');
      } catch (_) {
        continue;
      }
      await _playAsset('audio/$name.$ext');
      return;
    }
  }
  if (language.toLowerCase().startsWith('ur')) {
    try {
      if (await UrduPiperVoice.isInstalled) {
        await UrduPiperVoice.speak(word);
        return;
      }
    } catch (_) {
      // Keep the phone's built-in Urdu TTS as a safe fallback.
    }
  }
  await _tts.awaitSpeakCompletion(true);
  await _tts.setLanguage(language);
  await _tts.setSpeechRate(0.35);
  await _tts.setVolume(1.0);
  await _tts.speak(word);
}

// Plays [text, language] parts one after another.
// Returns false if other audio interrupted it.
Future<bool> playSequence(List<List<String>> parts) async {
  final turn = ++_audioTurn;
  try {
    await _tts.stop();
    await _player.stop();
    for (final part in parts) {
      if (turn != _audioTurn) return false;
      await _sayOne(part[0], part[1]);
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
  } catch (e) {
    debugPrint('Audio error: $e');
  }
  return turn == _audioTurn;
}

Future<void> speakWord(String word, String language) =>
    playSequence([
      [word, language],
    ]);

// What is read aloud for a word. On the English alphabet page the English
// voice says the English part and the Urdu voice only the meaning.
List<List<String>> wordParts(LearningItem item) {
  if (item.english.isEmpty) {
    return [
      [item.urdu, 'ur-PK'],
    ];
  }
  return [
    [item.english, 'en-US'],
    if (item.urdu.contains(' - ')) [item.urdu.split(' - ').last, 'ur-PK'],
  ];
}

// ---- Picture quiz ----
// Asks "where is ...?" and the child taps one of three pictures.
Future<void> showQuiz(
  BuildContext context,
  LearningItem answer,
  List<LearningItem> pool,
) async {
  if (!context.mounted) return;
  // Wrong choices must not show the same picture as the answer.
  final others = <String, LearningItem>{
    for (final item in pool)
      if (item.image != answer.image) item.image: item,
  }.values.toList()
    ..shuffle();
  final choices = [answer, ...others.take(2)]..shuffle();
  await showDialog<void>(
    context: context,
    builder: (_) => QuizBox(answer: answer, choices: choices),
  );
  _audioTurn++;
  await _player.stop();
  await _tts.stop();
}

class QuizBox extends StatefulWidget {
  final LearningItem answer;
  final List<LearningItem> choices;

  const QuizBox({super.key, required this.answer, required this.choices});

  @override
  State<QuizBox> createState() => _QuizBoxState();
}

class _QuizBoxState extends State<QuizBox> {
  final Set<LearningItem> wrong = {};
  bool solved = false;

  // The English alphabet asks with the object's English name.
  String get englishName => widget.answer.english.split(' for ').last;

  String get urduName => widget.answer.urdu
      .split(' - ')
      .last
      .split(' سے ')
      .last
      .split(' میں ')
      .first;

  @override
  void initState() {
    super.initState();
    ask();
  }

  Future<void> ask() => playSequence([
        ...wordParts(widget.answer),
        ['کہاں ہے', 'ur-PK'],
      ]);

  void choose(LearningItem item) {
    if (solved) return;
    if (item == widget.answer) {
      setState(() => solved = true);
      playSequence(wordParts(item));
    } else {
      setState(() => wrong.add(item));
      ask();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$urduName کہاں ہے؟',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF01579B),
                ),
              ),
              if (widget.answer.english.isNotEmpty)
                Text(
                  'Where is $englishName?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF01579B),
                  ),
                ),
              IconButton(
                iconSize: 40,
                onPressed: ask,
                icon: const Icon(Icons.volume_up),
              ),
              Row(
                children: [
                  for (final item in widget.choices)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => choose(item),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: AspectRatio(
                            aspectRatio: 0.85,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Opacity(
                                  opacity: wrong.contains(item) ? 0.3 : 1,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: WordPicture(item: item),
                                  ),
                                ),
                                if (wrong.contains(item))
                                  const Icon(Icons.close,
                                      size: 56, color: Color(0xFFE53935)),
                                if (solved && item == widget.answer)
                                  const Icon(Icons.check_circle,
                                      size: 64, color: Color(0xFF43A047)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close | بند کریں'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Letter tracing ----
// The child draws with a finger over a large faded letter.
class TracePage extends StatefulWidget {
  final String letter;
  final bool english;

  const TracePage({super.key, required this.letter, required this.english});

  @override
  State<TracePage> createState() => _TracePageState();
}

class _TracePageState extends State<TracePage> {
  final List<List<Offset>> strokes = [];
  bool small = false;

  @override
  Widget build(BuildContext context) {
    final letter = small ? widget.letter.toLowerCase() : widget.letter;
    return Scaffold(
      appBar: AppBar(title: const Text('لکھیں | Write')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: FittedBox(
                              child: Text(
                                letter,
                                textDirection: widget.english
                                    ? TextDirection.ltr
                                    : TextDirection.rtl,
                                style: const TextStyle(
                                  fontSize: 200,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0x33000000),
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onPanStart: (d) => setState(
                                () => strokes.add([d.localPosition])),
                            onPanUpdate: (d) => setState(
                                () => strokes.last.add(d.localPosition)),
                            child: CustomPaint(
                              painter: StrokePainter(strokes),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (widget.english)
                    FilledButton(
                      onPressed: () => setState(() {
                        small = !small;
                        strokes.clear();
                      }),
                      child: Text(
                        small ? widget.letter : widget.letter.toLowerCase(),
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  FilledButton.icon(
                    onPressed: () => setState(strokes.clear),
                    icon: const Icon(Icons.delete),
                    label: const Text(
                      'صاف کریں',
                      style: TextStyle(fontSize: 22),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StrokePainter extends CustomPainter {
  final List<List<Offset>> strokes;

  StrokePainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFB8C00)
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  // The stroke lists change in place, so always repaint.
  @override
  bool shouldRepaint(StrokePainter oldDelegate) => true;
}

// Every word has three pictures: assets/images/<name>_1.jpg ... _3.jpg
String picturePath(String name, int number) =>
    'assets/images/${name}_$number.jpg';

// Numbers are shown by counting pictures of these objects.
const countingPictures = ['apple', 'orange', 'butterfly'];

class WordPicture extends StatelessWidget {
  final LearningItem item;
  final int number;
  final BoxFit fit;

  const WordPicture({
    super.key,
    required this.item,
    this.number = 1,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final count = int.tryParse(item.image);
    final Widget picture = count != null
        ? FittedBox(
            child: SizedBox(
              width: 200,
              height: 200,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 70,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF01579B),
                    ),
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 3,
                    runSpacing: 3,
                    children: List.generate(
                      count,
                      (_) => ClipOval(
                        child: Image.asset(
                          picturePath(countingPictures[number - 1], 1),
                          width: count > 10 ? 26 : 36,
                          height: count > 10 ? 26 : 36,
                          cacheWidth: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : Image.asset(
            picturePath(item.image, number),
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            cacheWidth: 500,
          );

    // Every learning picture enters with a gentle scale-and-fade animation.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.90, end: 1.0),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0.0, 1.0).toDouble(),
        child: Transform.scale(scale: value, child: child),
      ),
      child: picture,
    );
  }
}

// Different words opened since the last quiz.
final Set<LearningItem> _openedWords = {};

// Speaks the word and opens a large box with its three pictures.
// The quiz starts when the box of the third word is closed.
Future<void> showWordBox(
  BuildContext context,
  LearningItem item,
  List<LearningItem> pool,
) async {
  _openedWords.add(item);
  playSequence(wordParts(item));
  await showDialog<void>(
    context: context,
    builder: (_) => WordBox(item: item),
  );
  // Only words of this page are asked.
  final opened = _openedWords.where(pool.contains).toList();
  if (opened.length >= 3 && context.mounted) {
    _openedWords.clear();
    opened.shuffle();
    await showQuiz(context, opened.first, pool);
  }
}

class WordBox extends StatefulWidget {
  final LearningItem item;

  const WordBox({super.key, required this.item});

  @override
  State<WordBox> createState() => _WordBoxState();
}

class _WordBoxState extends State<WordBox> {
  int selected = 1;

  Widget wordButton(String word, String language) {
    return Card(
      color: const Color(0xFFE1F5FE),
      elevation: 0,
      child: InkWell(
        onTap: () => speakWord(word, language),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.volume_up, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  word,
                  textAlign: TextAlign.center,
                  textDirection: language == 'ur-PK'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: TextStyle(
                    fontSize: language == 'ur-PK' ? 34 : 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF01579B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: WordPicture(
                    item: item,
                    number: selected,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (item.photos > 1) Row(
                children: [
                  for (var n = 1; n <= item.photos; n++)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selected = n),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 80,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          foregroundDecoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              width: 3,
                              color: n == selected
                                  ? const Color(0xFF0288D1)
                                  : Colors.black12,
                            ),
                          ),
                          child: WordPicture(item: item, number: n),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (item.english.isNotEmpty) wordButton(item.english, 'en-US'),
              wordButton(item.urdu, 'ur-PK'),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close | بند کریں'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Letter -> last word shown (0..2), and the words seen in this round.
final Map<String, int> _lastWord = {};
final Map<String, Set<int>> _seenWords = {};
final Set<String> _finishedLetters = {};

const letterColors = [
  Color(0xFFE53935),
  Color(0xFFFB8C00),
  Color(0xFF43A047),
  Color(0xFF00897B),
  Color(0xFF1E88E5),
  Color(0xFF8E24AA),
  Color(0xFFD81B60),
];

String letterOf(LearningItem item) {
  if (item.english.isNotEmpty) return item.english[0];
  final words = item.urdu.split(' ');
  // "گھوڑا میں ڑ" ends with its letter, "ا سے اونٹ" starts with it.
  return item.urdu.contains(' میں ') ? words.last : words.first;
}

class LetterTile extends StatefulWidget {
  final List<LearningItem> words;
  final Color color;

  const LetterTile({super.key, required this.words, required this.color});

  @override
  State<LetterTile> createState() => _LetterTileState();
}

class _LetterTileState extends State<LetterTile> {
  Future<void> open() async {
    await showDialog<void>(
      context: context,
      builder: (_) => LetterBox(words: widget.words),
    );
    _audioTurn++;
    await _player.stop();
    await _tts.stop();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.words.first;
    final letter = letterOf(first);
    final english = first.english.isNotEmpty;
    return Material(
      color: widget.color,
      elevation: 4,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FittedBox(
                  child: Text(
                    english ? '$letter ${letter.toLowerCase()}' : letter,
                    textDirection:
                        english ? TextDirection.ltr : TextDirection.rtl,
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            if (_finishedLetters.contains(letter))
              const Positioned(
                top: 6,
                right: 6,
                child: Icon(Icons.star, color: Color(0xFFFFEB3B), size: 26),
              ),
          ],
        ),
      ),
    );
  }
}

// Each tap shows the next of the three words of a letter.
class LetterBox extends StatefulWidget {
  final List<LearningItem> words;

  const LetterBox({super.key, required this.words});

  @override
  State<LetterBox> createState() => _LetterBoxState();
}

class _LetterBoxState extends State<LetterBox> {
  late final String letter = letterOf(widget.words.first);
  late int index;

  @override
  void initState() {
    super.initState();
    index = ((_lastWord[letter] ?? -1) + 1) % widget.words.length;
    show();
  }

  Future<void> show() async {
    final seen = _seenWords.putIfAbsent(letter, () => <int>{});
    _lastWord[letter] = index;
    seen.add(index);
    if (seen.length == widget.words.length) _finishedLetters.add(letter);
    await playSequence(wordParts(widget.words[index]));
  }

  void write() {
    _audioTurn++;
    _player.stop();
    _tts.stop();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TracePage(
          letter: letter,
          english: widget.words.first.english.isNotEmpty,
        ),
      ),
    );
  }

  void quiz() {
    // Choices come from the whole alphabet of this page.
    final pool = categories
        .firstWhere((c) => c.items.contains(widget.words.first))
        .items;
    showQuiz(context, widget.words[index], pool);
  }

  void next() {
    setState(() => index = (index + 1) % widget.words.length);
    show();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.words[index];
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: next,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: WordPicture(
                      key: ValueKey(index),
                      item: item,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (item.english.isNotEmpty)
                Text(
                  item.english,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF01579B),
                  ),
                ),
              Text(
                item.english.isEmpty
                    ? item.urdu
                    : item.urdu.split(' - ').last,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF01579B),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.words.length; i++)
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.circle,
                        size: 16,
                        color: i == index
                            ? const Color(0xFFFB8C00)
                            : Colors.black12,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  IconButton.filledTonal(
                    iconSize: 34,
                    onPressed: () => playSequence(wordParts(item)),
                    icon: const Icon(Icons.volume_up),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: next,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF43A047),
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: const Text(
                        'Next | اگلی تصویر',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: write,
                      icon: const Icon(Icons.edit),
                      label: const Text('لکھیں',
                          style: TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: quiz,
                      icon: const Icon(Icons.quiz),
                      label: const Text('کوئز',
                          style: TextStyle(fontSize: 22)),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close | بند کریں'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Picture credits')),
      body: FutureBuilder<String>(
        future: rootBundle.loadString('assets/images/credits.json'),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox();
          final credits = jsonDecode(snapshot.data!) as List<dynamic>;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: credits.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'Pictures from Wikimedia Commons, resized (some cropped).',
                  ),
                );
              }
              final c = credits[index - 1] as Map<String, dynamic>;
              return ListTile(
                title: Text(c['title'] as String),
                subtitle: SelectableText(
                  '${c['author']} · ${c['license']}\n${c['url']}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class KidsLearningWorldApp extends StatelessWidget {
  const KidsLearningWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kids Learning World',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087E8B),
          brightness: Brightness.light,
          surface: const Color(0xFFF7FBFC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F8FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF3F8FA),
          foregroundColor: Color(0xFF12343B),
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shadowColor: Color(0x160B3440),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(22)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class LearningItem {
  final String image; // picture name in assets/images, or the number
  final String english; // empty in the Urdu alphabet
  final String urdu;
  final int photos;

  const LearningItem(this.image, this.english, this.urdu, [this.photos = 3]);
}

class LearningCategory {
  final String emoji;
  final String english;
  final String urdu;
  final Color color;
  final List<LearningItem> items;

  const LearningCategory({
    required this.emoji,
    required this.english,
    required this.urdu,
    required this.color,
    required this.items,
  });
}

const categories = <LearningCategory>[
  LearningCategory(
    emoji: '🔤',
    english: 'English Alphabet',
    urdu: 'انگریزی حروف',
    color: Color(0xFFB3E5FC),
    items: [
      LearningItem('apple', 'A for Apple', 'A سے Apple - سیب', 1),
      LearningItem('aunt', 'A for Aunt', 'A سے Aunt - آنٹی', 1),
      LearningItem('apron', 'A for Apron', 'A سے Apron - ایپرن', 1),
      LearningItem('ball', 'B for Ball', 'B سے Ball - گیند', 1),
      LearningItem('banana', 'B for Banana', 'B سے Banana - کیلا', 1),
      LearningItem('bus', 'B for Bus', 'B سے Bus - بس', 1),
      LearningItem('cat', 'C for Cat', 'C سے Cat - بلی', 1),
      LearningItem('cup', 'C for Cup', 'C سے Cup - کپ', 1),
      LearningItem('car', 'C for Car', 'C سے Car - کار', 1),
      LearningItem('dog', 'D for Dog', 'D سے Dog - کتا', 1),
      LearningItem('duck', 'D for Duck', 'D سے Duck - بطخ', 1),
      LearningItem('door', 'D for Door', 'D سے Door - دروازہ', 1),
      LearningItem('egg', 'E for Egg', 'E سے Egg - انڈا', 1),
      LearningItem('elephant', 'E for Elephant', 'E سے Elephant - ہاتھی', 1),
      LearningItem('eye', 'E for Eye', 'E سے Eye - آنکھ', 1),
      LearningItem('fish', 'F for Fish', 'F سے Fish - مچھلی', 1),
      LearningItem('frog', 'F for Frog', 'F سے Frog - مینڈک', 1),
      LearningItem('flower', 'F for Flower', 'F سے Flower - پھول', 1),
      LearningItem('grapes', 'G for Grapes', 'G سے Grapes - انگور', 1),
      LearningItem('goat', 'G for Goat', 'G سے Goat - بکری', 1),
      LearningItem('giraffe', 'G for Giraffe', 'G سے Giraffe - زرافہ', 1),
      LearningItem('house', 'H for House', 'H سے House - گھر', 1),
      LearningItem('hen', 'H for Hen', 'H سے Hen - مرغی', 1),
      LearningItem('horse', 'H for Horse', 'H سے Horse - گھوڑا', 1),
      LearningItem('icecream', 'I for Ice cream', 'I سے Ice cream - آئس کریم', 1),
      LearningItem('igloo', 'I for Igloo', 'I سے Igloo - برف کا گھر', 1),
      LearningItem('iron', 'I for Iron', 'I سے Iron - استری', 1),
      LearningItem('juice', 'J for Juice', 'J سے Juice - جوس', 1),
      LearningItem('jug', 'J for Jug', 'J سے Jug - جگ', 1),
      LearningItem('jeep', 'J for Jeep', 'J سے Jeep - جیپ', 1),
      LearningItem('kite', 'K for Kite', 'K سے Kite - پتنگ', 1),
      LearningItem('key', 'K for Key', 'K سے Key - چابی', 1),
      LearningItem('kangaroo', 'K for Kangaroo', 'K سے Kangaroo - کینگرو', 1),
      LearningItem('lion', 'L for Lion', 'L سے Lion - شیر', 1),
      LearningItem('lemon', 'L for Lemon', 'L سے Lemon - لیموں', 1),
      LearningItem('lock', 'L for Lock', 'L سے Lock - تالا', 1),
      LearningItem('mango', 'M for Mango', 'M سے Mango - آم', 1),
      LearningItem('monkey', 'M for Monkey', 'M سے Monkey - بندر', 1),
      LearningItem('moon', 'M for Moon', 'M سے Moon - چاند', 1),
      LearningItem('nose', 'N for Nose', 'N سے Nose - ناک', 1),
      LearningItem('nest', 'N for Nest', 'N سے Nest - گھونسلا', 1),
      LearningItem('net', 'N for Net', 'N سے Net - جال', 1),
      LearningItem('orange', 'O for Orange', 'O سے Orange - مالٹا', 1),
      LearningItem('owl', 'O for Owl', 'O سے Owl - الو', 1),
      LearningItem('onion', 'O for Onion', 'O سے Onion - پیاز', 1),
      LearningItem('parrot', 'P for Parrot', 'P سے Parrot - طوطا', 1),
      LearningItem('peacock', 'P for Peacock', 'P سے Peacock - مور', 1),
      LearningItem('pen', 'P for Pen', 'P سے Pen - قلم', 1),
      LearningItem('queen', 'Q for Queen', 'Q سے Queen - ملکہ', 1),
      LearningItem('quail', 'Q for Quail', 'Q سے Quail - بٹیر', 1),
      LearningItem('quilt', 'Q for Quilt', 'Q سے Quilt - رضائی', 1),
      LearningItem('rabbit', 'R for Rabbit', 'R سے Rabbit - خرگوش', 1),
      LearningItem('red', 'R for Rose', 'R سے Rose - گلاب', 1),
      LearningItem('ring', 'R for Ring', 'R سے Ring - انگوٹھی', 1),
      LearningItem('sun', 'S for Sun', 'S سے Sun - سورج', 1),
      LearningItem('star', 'S for Star', 'S سے Star - ستارہ', 1),
      LearningItem('ship', 'S for Ship', 'S سے Ship - بحری جہاز', 1),
      LearningItem('tree', 'T for Tree', 'T سے Tree - درخت', 1),
      LearningItem('tiger', 'T for Tiger', 'T سے Tiger - باگھ', 1),
      LearningItem('train', 'T for Train', 'T سے Train - ریل گاڑی', 1),
      LearningItem('umbrella', 'U for Umbrella', 'U سے Umbrella - چھتری', 1),
      LearningItem('uncle', 'U for Uncle', 'U سے Uncle - انکل', 1),
      LearningItem('unicycle', 'U for Unicycle', 'U سے Unicycle - ایک پہیہ سائیکل', 1),
      LearningItem('van', 'V for Van', 'V سے Van - وین', 1),
      LearningItem('violin', 'V for Violin', 'V سے Violin - وائلن', 1),
      LearningItem('vegetables', 'V for Vegetables', 'V سے Vegetables - سبزیاں', 1),
      LearningItem('watch', 'W for Watch', 'W سے Watch - گھڑی', 1),
      LearningItem('watermelon', 'W for Watermelon', 'W سے Watermelon - تربوز', 1),
      LearningItem('circle', 'W for Wheel', 'W سے Wheel - پہیہ', 1),
      LearningItem('xylophone', 'X for Xylophone', 'X سے Xylophone - زائلوفون', 1),
      LearningItem('xray', 'X for X-ray', 'X سے X-ray - ایکسرے', 1),
      LearningItem('fox', 'X for Fox', 'X سے Fox - لومڑی', 1),
      LearningItem('yak', 'Y for Yak', 'Y سے Yak - یاک', 1),
      LearningItem('yacht', 'Y for Yacht', 'Y سے Yacht - کشتی', 1),
      LearningItem('yellow', 'Y for Yellow', 'Y سے Yellow - پیلا', 1),
      LearningItem('zebra', 'Z for Zebra', 'Z سے Zebra - زیبرا', 1),
      LearningItem('zoo', 'Z for Zoo', 'Z سے Zoo - چڑیا گھر', 1),
      LearningItem('zero', 'Z for Zero', 'Z سے Zero - صفر', 1),
    ],
  ),
  LearningCategory(
    emoji: 'ا ب پ',
    english: 'Urdu Alphabet',
    urdu: 'اردو حروف تہجی',
    color: Color(0xFFFFCCBC),
    items: [
      LearningItem('mango', '', 'آ سے آم', 1),
      LearningItem('potato', '', 'آ سے آلو', 1),
      LearningItem('eye', '', 'آ سے آنکھ', 1),
      LearningItem('camel', '', 'ا سے اونٹ', 1),
      LearningItem('pomegranate', '', 'ا سے انار', 1),
      LearningItem('egg', '', 'ا سے انڈا', 1),
      LearningItem('duck', '', 'ب سے بطخ', 1),
      LearningItem('cat', '', 'ب سے بلی', 1),
      LearningItem('goat', '', 'ب سے بکری', 1),
      LearningItem('mountain', '', 'پ سے پہاڑ', 1),
      LearningItem('kite', '', 'پ سے پتنگ', 1),
      LearningItem('fan', '', 'پ سے پنکھا', 1),
      LearningItem('butterfly', '', 'ت سے تتلی', 1),
      LearningItem('watermelon', '', 'ت سے تربوز', 1),
      LearningItem('lock', '', 'ت سے تالا', 1),
      LearningItem('tomato', '', 'ٹ سے ٹماٹر', 1),
      LearningItem('cap', '', 'ٹ سے ٹوپی', 1),
      LearningItem('truck', '', 'ٹ سے ٹرک', 1),
      LearningItem('fruit', '', 'ث سے ثمر', 1),
      LearningItem('bull', '', 'ث سے ثور', 1),
      LearningItem('fox', '', 'ث سے ثعلب', 1),
      LearningItem('airplane', '', 'ج سے جہاز', 1),
      LearningItem('shoe', '', 'ج سے جوتا', 1),
      LearningItem('jug', '', 'ج سے جگ', 1),
      LearningItem('moon', '', 'چ سے چاند', 1),
      LearningItem('sparrow', '', 'چ سے چڑیا', 1),
      LearningItem('key', '', 'چ سے چابی', 1),
      LearningItem('halwa', '', 'ح سے حلوہ', 1),
      LearningItem('pool', '', 'ح سے حوض', 1),
      LearningItem('haleem', '', 'ح سے حلیم', 1),
      LearningItem('rabbit', '', 'خ سے خرگوش', 1),
      LearningItem('melon', '', 'خ سے خربوزہ', 1),
      LearningItem('apricot', '', 'خ سے خوبانی', 1),
      LearningItem('door', '', 'د سے دروازہ', 1),
      LearningItem('tree', '', 'د سے درخت', 1),
      LearningItem('oldwoman', '', 'د سے دادی', 1),
      LearningItem('box', '', 'ڈ سے ڈبہ', 1),
      LearningItem('drum', '', 'ڈ سے ڈھول', 1),
      LearningItem('doctor', '', 'ڈ سے ڈاکٹر', 1),
      LearningItem('particle', '', 'ذ سے ذرہ', 1),
      LearningItem('reading', '', 'ذ سے ذہین', 1),
      LearningItem('lunch', '', 'ذ سے ذائقہ', 1),
      LearningItem('train', '', 'ر سے ریل', 1),
      LearningItem('roti', '', 'ر سے روٹی', 1),
      LearningItem('bear', '', 'ر سے ریچھ', 1),
      LearningItem('horse', '', 'گھوڑا میں ڑ', 1),
      LearningItem('mountain', '', 'پہاڑ میں ڑ', 1),
      LearningItem('broom', '', 'جھاڑو میں ڑ', 1),
      LearningItem('giraffe', '', 'ز سے زرافہ', 1),
      LearningItem('zebra', '', 'ز سے زیبرا', 1),
      LearningItem('tree', '', 'ز سے زمین', 1),
      LearningItem('hail', '', 'ژ سے ژالہ', 1),
      LearningItem('python', '', 'اژدہا میں ژ', 1),
      LearningItem('television', '', 'ٹیلی ویژن میں ژ', 1),
      LearningItem('apple', '', 'س سے سیب', 1),
      LearningItem('sun', '', 'س سے سورج', 1),
      LearningItem('bicycle', '', 'س سے سائیکل', 1),
      LearningItem('lion', '', 'ش سے شیر', 1),
      LearningItem('turnip', '', 'ش سے شلجم', 1),
      LearningItem('honey', '', 'ش سے شہد', 1),
      LearningItem('soap', '', 'ص سے صابن', 1),
      LearningItem('trunk', '', 'ص سے صندوق', 1),
      LearningItem('sun', '', 'ص سے صبح', 1),
      LearningItem('oldman', '', 'ض سے ضعیف', 1),
      LearningItem('oldwoman', '', 'ض سے ضعیفہ', 1),
      LearningItem('feast', '', 'ض سے ضیافت', 1),
      LearningItem('parrot', '', 'ط سے طوطا', 1),
      LearningItem('saucer', '', 'ط سے طشتری', 1),
      LearningItem('airplane', '', 'ط سے طیارہ', 1),
      LearningItem('utensils', '', 'ظ سے ظروف', 1),
      LearningItem('bowl', '', 'ظ سے ظرف', 1),
      LearningItem('lunch', '', 'ظ سے ظہرانہ', 1),
      LearningItem('glasses', '', 'ع سے عینک', 1),
      LearningItem('eagle', '', 'ع سے عقاب', 1),
      LearningItem('perfume', '', 'ع سے عطر', 1),
      LearningItem('balloon', '', 'غ سے غبارہ', 1),
      LearningItem('cave', '', 'غ سے غار', 1),
      LearningItem('carpet', '', 'غ سے غالیچہ', 1),
      LearningItem('dove', '', 'ف سے فاختہ', 1),
      LearningItem('fountain', '', 'ف سے فوارہ', 1),
      LearningItem('chandelier', '', 'ف سے فانوس', 1),
      LearningItem('pen', '', 'ق سے قلم', 1),
      LearningItem('scissors', '', 'ق سے قینچی', 1),
      LearningItem('shirt', '', 'ق سے قمیض', 1),
      LearningItem('book', '', 'ک سے کتاب', 1),
      LearningItem('dog', '', 'ک سے کتا', 1),
      LearningItem('chair', '', 'ک سے کرسی', 1),
      LearningItem('cow', '', 'گ سے گائے', 1),
      LearningItem('carrot', '', 'گ سے گاجر', 1),
      LearningItem('red', '', 'گ سے گلاب', 1),
      LearningItem('lemon', '', 'ل سے لیموں', 1),
      LearningItem('laddu', '', 'ل سے لڈو', 1),
      LearningItem('top', '', 'ل سے لٹو', 1),
      LearningItem('fish', '', 'م سے مچھلی', 1),
      LearningItem('peacock', '', 'م سے مور', 1),
      LearningItem('hen', '', 'م سے مرغی', 1),
      LearningItem('coconut', '', 'ن سے ناریل', 1),
      LearningItem('boat', '', 'ن سے ناؤ', 1),
      LearningItem('nose', '', 'ن سے ناک', 1),
      LearningItem('page', '', 'و سے ورق', 1),
      LearningItem('van', '', 'و سے وین', 1),
      LearningItem('uniform', '', 'و سے وردی', 1),
      LearningItem('elephant', '', 'ہ سے ہاتھی', 1),
      LearningItem('deer', '', 'ہ سے ہرن', 1),
      LearningItem('airplane', '', 'ہ سے ہوائی جہاز', 1),
      LearningItem('clock', '', 'گھڑی میں ھ', 1),
      LearningItem('house', '', 'گھر میں ھ', 1),
      LearningItem('flower', '', 'پھول میں ھ', 1),
      LearningItem('mic', '', 'مائیک میں ء', 1),
      LearningItem('tea', '', 'چائے میں ء', 1),
      LearningItem('cow', '', 'گائے میں ء', 1),
      LearningItem('rickshaw', '', 'ی سے یکہ', 1),
      LearningItem('yak', '', 'ی سے یاک', 1),
      LearningItem('soup', '', 'ی سے یخنی', 1),
      LearningItem('banana', '', 'کیلے میں ے', 1),
      LearningItem('egg', '', 'انڈے میں ے', 1),
      LearningItem('star', '', 'تارے میں ے', 1),
    ],
  ),
  LearningCategory(
    emoji: '🔢',
    english: 'Numbers',
    urdu: 'گنتی',
    color: Color(0xFFC8E6C9),
    items: [
      LearningItem('1', 'One', 'ایک'),
      LearningItem('2', 'Two', 'دو'),
      LearningItem('3', 'Three', 'تین'),
      LearningItem('4', 'Four', 'چار'),
      LearningItem('5', 'Five', 'پانچ'),
      LearningItem('6', 'Six', 'چھ'),
      LearningItem('7', 'Seven', 'سات'),
      LearningItem('8', 'Eight', 'آٹھ'),
      LearningItem('9', 'Nine', 'نو'),
      LearningItem('10', 'Ten', 'دس'),
      LearningItem('11', 'Eleven', 'گیارہ'),
      LearningItem('12', 'Twelve', 'بارہ'),
      LearningItem('13', 'Thirteen', 'تیرہ'),
      LearningItem('14', 'Fourteen', 'چودہ'),
      LearningItem('15', 'Fifteen', 'پندرہ'),
      LearningItem('16', 'Sixteen', 'سولہ'),
      LearningItem('17', 'Seventeen', 'سترہ'),
      LearningItem('18', 'Eighteen', 'اٹھارہ'),
      LearningItem('19', 'Nineteen', 'انیس'),
      LearningItem('20', 'Twenty', 'بیس'),
    ],
  ),
  LearningCategory(
    emoji: '🎨',
    english: 'Colors & Shapes',
    urdu: 'رنگ اور اشکال',
    color: Color(0xFFFFECB3),
    items: [
      LearningItem('red', 'Red', 'لال'),
      LearningItem('blue', 'Blue', 'نیلا'),
      LearningItem('green', 'Green', 'سبز'),
      LearningItem('yellow', 'Yellow', 'پیلا'),
      LearningItem('square', 'Square', 'مربع'),
      LearningItem('triangle', 'Triangle', 'مثلث'),
      LearningItem('circle', 'Circle', 'دائرہ'),
      LearningItem('star', 'Star', 'ستارہ'),
    ],
  ),
  LearningCategory(
    emoji: '🐾',
    english: 'Pet Animals',
    urdu: 'پالتو جانور',
    color: Color(0xFFF8BBD0),
    items: [
      LearningItem('cat', 'Cat', 'بلی'),
      LearningItem('dog', 'Dog', 'کتا'),
      LearningItem('rabbit', 'Rabbit', 'خرگوش'),
      LearningItem('parrot', 'Parrot', 'طوطا'),
      LearningItem('pigeon', 'Pigeon', 'کبوتر'),
      LearningItem('bird', 'Bird', 'پرندہ'),
      LearningItem('hen', 'Hen', 'مرغی'),
      LearningItem('duck', 'Duck', 'بطخ'),
      LearningItem('goat', 'Goat', 'بکری'),
      LearningItem('sheep', 'Sheep', 'بھیڑ'),
      LearningItem('cow', 'Cow', 'گائے'),
      LearningItem('buffalo', 'Buffalo', 'بھینس'),
      LearningItem('horse', 'Horse', 'گھوڑا'),
      LearningItem('donkey', 'Donkey', 'گدھا'),
      LearningItem('camel', 'Camel', 'اونٹ'),
      LearningItem('fish', 'Fish', 'مچھلی'),
    ],
  ),
  LearningCategory(
    emoji: '🦁',
    english: 'Wild Animals',
    urdu: 'جنگلی جانور',
    color: Color(0xFFDCEDC8),
    items: [
      LearningItem('lion', 'Lion', 'شیر'),
      LearningItem('tiger', 'Tiger', 'باگھ'),
      LearningItem('elephant', 'Elephant', 'ہاتھی'),
      LearningItem('giraffe', 'Giraffe', 'زرافہ'),
      LearningItem('zebra', 'Zebra', 'زیبرا'),
      LearningItem('bear', 'Bear', 'ریچھ'),
      LearningItem('monkey', 'Monkey', 'بندر'),
      LearningItem('wolf', 'Wolf', 'بھیڑیا'),
      LearningItem('fox', 'Fox', 'لومڑی'),
      LearningItem('deer', 'Deer', 'ہرن'),
      LearningItem('crocodile', 'Crocodile', 'مگرمچھ'),
      LearningItem('snake', 'Snake', 'سانپ'),
      LearningItem('panda', 'Panda', 'پانڈا'),
      LearningItem('kangaroo', 'Kangaroo', 'کینگرو'),
      LearningItem('peacock', 'Peacock', 'مور'),
    ],
  ),
  LearningCategory(
    emoji: '🍎',
    english: 'Fruits & Vegetables',
    urdu: 'پھل اور سبزیاں',
    color: Color(0xFFFFE0B2),
    items: [
      LearningItem('apple', 'Apple', 'سیب'),
      LearningItem('banana', 'Banana', 'کیلا'),
      LearningItem('orange', 'Orange', 'مالٹا'),
      LearningItem('grapes', 'Grapes', 'انگور'),
      LearningItem('mango', 'Mango', 'آم'),
      LearningItem('watermelon', 'Watermelon', 'تربوز'),
      LearningItem('melon', 'Melon', 'خربوزہ'),
      LearningItem('strawberry', 'Strawberry', 'سٹرابیری'),
      LearningItem('guava', 'Guava', 'امرود'),
      LearningItem('pomegranate', 'Pomegranate', 'انار'),
      LearningItem('papaya', 'Papaya', 'پپیتا'),
      LearningItem('pineapple', 'Pineapple', 'انناس'),
      LearningItem('peach', 'Peach', 'آڑو'),
      LearningItem('cherry', 'Cherry', 'چیری'),
      LearningItem('pear', 'Pear', 'ناشپاتی'),
      LearningItem('lemon', 'Lemon', 'لیموں'),
      LearningItem('coconut', 'Coconut', 'ناریل'),
      LearningItem('carrot', 'Carrot', 'گاجر'),
      LearningItem('potato', 'Potato', 'آلو'),
      LearningItem('tomato', 'Tomato', 'ٹماٹر'),
      LearningItem('cucumber', 'Cucumber', 'کھیرا'),
      LearningItem('onion', 'Onion', 'پیاز'),
      LearningItem('brinjal', 'Brinjal', 'بینگن'),
      LearningItem('cauliflower', 'Cauliflower', 'پھول گوبھی'),
      LearningItem('cabbage', 'Cabbage', 'بند گوبھی'),
      LearningItem('peas', 'Peas', 'مٹر'),
      LearningItem('spinach', 'Spinach', 'پالک'),
      LearningItem('okra', 'Okra', 'بھنڈی'),
      LearningItem('pumpkin', 'Pumpkin', 'کدو'),
      LearningItem('radish', 'Radish', 'مولی'),
      LearningItem('capsicum', 'Capsicum', 'شملہ مرچ'),
      LearningItem('garlic', 'Garlic', 'لہسن'),
      LearningItem('turnip', 'Turnip', 'شلجم'),
    ],
  ),
];

Future<void> _showUrduVoiceDialog(BuildContext context) async {
  var installed = await UrduPiperVoice.isInstalled;
  var downloading = false;
  var progress = 0.0;
  String? error;
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('اردو خاتون کی آواز'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Aegis پاکستانی اردو کی آف لائن خاتون آواز ہے۔ پہلی بار تقریباً 64 MB ڈاؤن لوڈ ہوگا۔',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            if (downloading) LinearProgressIndicator(value: progress > 0 ? progress : null),
            if (downloading) Text('${(progress * 100).toStringAsFixed(0)}%'),
            if (installed) const Text('آواز انسٹال ہے۔'),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: downloading ? null : () => Navigator.pop(dialogContext),
            child: const Text('بند کریں'),
          ),
          TextButton(
            onPressed: downloading ? null : () async {
              try {
                await UrduPiperVoice.speak('السلام علیکم، خوش آمدید۔');
              } catch (e) {
                setDialogState(() => error = 'آواز چل نہیں سکی: $e');
              }
            },
            child: const Text('آواز آزمائیں'),
          ),
          FilledButton(
            onPressed: downloading || installed ? null : () async {
              setDialogState(() { downloading = true; error = null; progress = 0; });
              try {
                await UrduPiperVoice.install(onProgress: (received, total) {
                  if (total > 0) setDialogState(() => progress = received / total);
                });
                setDialogState(() { installed = true; downloading = false; });
              } catch (e) {
                setDialogState(() { downloading = false; error = 'ڈاؤن لوڈ مکمل نہیں ہوا۔ انٹرنیٹ چیک کرکے دوبارہ کوشش کریں۔\\nتفصیل: $e'; });
              }
            },
            child: Text(installed ? 'انسٹال ہو گئی' : 'آواز ڈاؤن لوڈ کریں'),
          ),
        ],
      ),
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 25,
                      backgroundColor: Color(0xFFFFE082),
                      child: Text('🧒', style: TextStyle(fontSize: 27)),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kids Learning World',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF01579B),
                            ),
                          ),
                          Text(
                            'Learn • Play • Grow',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'اردو خاتون کی آواز',
                      onPressed: () => _showUrduVoiceDialog(context),
                      icon: const Icon(Icons.record_voice_over),
                    ),
                    IconButton(
                      onPressed: () => showAboutDialog(
                        context: context,
                        applicationName: 'Kids Learning World',
                        applicationVersion: '1.0.0',
                        children: const [
                          Text('A fun bilingual learning app for children.'),
                          Text('بچوں کے لیے اردو اور انگریزی کی تعلیمی ایپ۔'),
                          CreditsButton(),
                        ],
                      ),
                      icon: const Icon(Icons.info_outline),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF7043), Color(0xFFFFB300)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🌈 Welcome, Little Learner!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Explore a happy world of learning.',
                        style: TextStyle(color: Colors.white, fontSize: 15),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'آؤ! کھیل کھیل میں نئی باتیں سیکھیں۔',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: Colors.white, fontSize: 17),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Choose What to Learn | سیکھنے کے لیے منتخب کریں',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF01579B),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 13,
                  crossAxisSpacing: 13,
                  childAspectRatio: 1.12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final category = categories[index];
                    return CategoryCard(
                      category: category,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryPage(category: category),
                        ),
                      ),
                    );
                  },
                  childCount: categories.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 22),
                child: Center(
                  child: Text(
                    'Made for curious little minds 💜',
                    style: TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget categoryPicture(LearningCategory category) {
  const pictures = {
    'English Alphabet': 'apple',
    'Colors & Shapes': 'red',
    'Pet Animals': 'cat',
    'Wild Animals': 'lion',
    'Fruits & Vegetables': 'fruit',
  };
  final name = pictures[category.english];
  if (name == null) {
    return Text(
      category.english == 'Numbers' ? '123' : 'ا ب پ',
      style: const TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: Color(0xFF01579B),
      ),
    );
  }
  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.asset(
      picturePath(name, 1),
      width: 70,
      height: 70,
      cacheWidth: 220,
      fit: BoxFit.cover,
    ),
  );
}

class CategoryCard extends StatelessWidget {
  final LearningCategory category;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shadowColor: const Color(0x180B3440),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: category.color.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.88, end: 1.0),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeOutBack,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: categoryPicture(category),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 9),
              Text(
                category.english,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Color(0xFF24464D),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                category.urdu,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF12343B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryPage extends StatelessWidget {
  final LearningCategory category;

  const CategoryPage({super.key, required this.category});

  bool get _isUrduPage => category.english == 'Urdu Alphabet';
  bool get _isAlphabet => category.english.endsWith('Alphabet');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.english),
      ),
      // The Urdu alphabet starts from the right.
      body: Directionality(
        textDirection: _isUrduPage ? TextDirection.rtl : TextDirection.ltr,
        child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
              child: Text(
                category.urdu,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              10,
              10,
              10,
              16 + MediaQuery.of(context).padding.bottom,
            ),
            sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _isAlphabet ? 3 : 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: _isAlphabet ? 1 : 0.74,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (!_isAlphabet) {
                      return WordTile(
                        item: category.items[index],
                        color: category.color,
                        pool: category.items,
                      );
                    }
                    // Three words belong to each letter.
                    return LetterTile(
                      words: category.items.sublist(index * 3, index * 3 + 3),
                      color: letterColors[index % letterColors.length],
                    );
                  },
                  childCount: _isAlphabet
                      ? category.items.length ~/ 3
                      : category.items.length,
                ),
              ),
          ),
        ],
      ),
      ),
    );
  }
}

class WordTile extends StatelessWidget {
  final LearningItem item;
  final Color color;
  final List<LearningItem> pool;

  const WordTile({
    super.key,
    required this.item,
    required this.color,
    required this.pool,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Colors.black12, width: 1.5),
      ),
      child: InkWell(
        onTap: () => showWordBox(context, item, pool),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: WordPicture(item: item),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 58,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      if (item.english.isNotEmpty)
                        Text(
                          item.english,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      Text(
                        item.urdu,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: item.english.isEmpty ? 24 : 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreditsButton extends StatelessWidget {
  const CreditsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreditsPage()),
      ),
      child: const Text('Picture credits | تصاویر کا حوالہ'),
    );
  }
}

// Word -> recording file name (without extension).
const audioFiles = <String, String>{
  'en:A for Apple': 'en_001',
  'ur:سیب': 'ur_001',
  'en:A for Aunt': 'en_002',
  'ur:آنٹی': 'ur_002',
  'en:A for Apron': 'en_003',
  'ur:ایپرن': 'ur_003',
  'en:B for Ball': 'en_004',
  'ur:گیند': 'ur_004',
  'en:B for Banana': 'en_005',
  'ur:کیلا': 'ur_005',
  'en:B for Bus': 'en_006',
  'ur:بس': 'ur_006',
  'en:C for Cat': 'en_007',
  'ur:بلی': 'ur_007',
  'en:C for Cup': 'en_008',
  'ur:کپ': 'ur_008',
  'en:C for Car': 'en_009',
  'ur:کار': 'ur_009',
  'en:D for Dog': 'en_010',
  'ur:کتا': 'ur_010',
  'en:D for Duck': 'en_011',
  'ur:بطخ': 'ur_011',
  'en:D for Door': 'en_012',
  'ur:دروازہ': 'ur_012',
  'en:E for Egg': 'en_013',
  'ur:انڈا': 'ur_013',
  'en:E for Elephant': 'en_014',
  'ur:ہاتھی': 'ur_014',
  'en:E for Eye': 'en_015',
  'ur:آنکھ': 'ur_015',
  'en:F for Fish': 'en_016',
  'ur:مچھلی': 'ur_016',
  'en:F for Frog': 'en_017',
  'ur:مینڈک': 'ur_017',
  'en:F for Flower': 'en_018',
  'ur:پھول': 'ur_018',
  'en:G for Grapes': 'en_019',
  'ur:انگور': 'ur_019',
  'en:G for Goat': 'en_020',
  'ur:بکری': 'ur_020',
  'en:G for Giraffe': 'en_021',
  'ur:زرافہ': 'ur_021',
  'en:H for House': 'en_022',
  'ur:گھر': 'ur_022',
  'en:H for Hen': 'en_023',
  'ur:مرغی': 'ur_023',
  'en:H for Horse': 'en_024',
  'ur:گھوڑا': 'ur_024',
  'en:I for Ice cream': 'en_025',
  'ur:آئس کریم': 'ur_025',
  'en:I for Igloo': 'en_026',
  'ur:برف کا گھر': 'ur_026',
  'en:I for Iron': 'en_027',
  'ur:استری': 'ur_027',
  'en:J for Juice': 'en_028',
  'ur:جوس': 'ur_028',
  'en:J for Jug': 'en_029',
  'ur:جگ': 'ur_029',
  'en:J for Jeep': 'en_030',
  'ur:جیپ': 'ur_030',
  'en:K for Kite': 'en_031',
  'ur:پتنگ': 'ur_031',
  'en:K for Key': 'en_032',
  'ur:چابی': 'ur_032',
  'en:K for Kangaroo': 'en_033',
  'ur:کینگرو': 'ur_033',
  'en:L for Lion': 'en_034',
  'ur:شیر': 'ur_034',
  'en:L for Lemon': 'en_035',
  'ur:لیموں': 'ur_035',
  'en:L for Lock': 'en_036',
  'ur:تالا': 'ur_036',
  'en:M for Mango': 'en_037',
  'ur:آم': 'ur_037',
  'en:M for Monkey': 'en_038',
  'ur:بندر': 'ur_038',
  'en:M for Moon': 'en_039',
  'ur:چاند': 'ur_039',
  'en:N for Nose': 'en_040',
  'ur:ناک': 'ur_040',
  'en:N for Nest': 'en_041',
  'ur:گھونسلا': 'ur_041',
  'en:N for Net': 'en_042',
  'ur:جال': 'ur_042',
  'en:O for Orange': 'en_043',
  'ur:مالٹا': 'ur_043',
  'en:O for Owl': 'en_044',
  'ur:الو': 'ur_044',
  'en:O for Onion': 'en_045',
  'ur:پیاز': 'ur_045',
  'en:P for Parrot': 'en_046',
  'ur:طوطا': 'ur_046',
  'en:P for Peacock': 'en_047',
  'ur:مور': 'ur_047',
  'en:P for Pen': 'en_048',
  'ur:قلم': 'ur_048',
  'en:Q for Queen': 'en_049',
  'ur:ملکہ': 'ur_049',
  'en:Q for Quail': 'en_050',
  'ur:بٹیر': 'ur_050',
  'en:Q for Quilt': 'en_051',
  'ur:رضائی': 'ur_051',
  'en:R for Rabbit': 'en_052',
  'ur:خرگوش': 'ur_052',
  'en:R for Rose': 'en_053',
  'ur:گلاب': 'ur_053',
  'en:R for Ring': 'en_054',
  'ur:انگوٹھی': 'ur_054',
  'en:S for Sun': 'en_055',
  'ur:سورج': 'ur_055',
  'en:S for Star': 'en_056',
  'ur:ستارہ': 'ur_056',
  'en:S for Ship': 'en_057',
  'ur:بحری جہاز': 'ur_057',
  'en:T for Tree': 'en_058',
  'ur:درخت': 'ur_058',
  'en:T for Tiger': 'en_059',
  'ur:باگھ': 'ur_059',
  'en:T for Train': 'en_060',
  'ur:ریل گاڑی': 'ur_060',
  'en:U for Umbrella': 'en_061',
  'ur:چھتری': 'ur_061',
  'en:U for Uncle': 'en_062',
  'ur:انکل': 'ur_062',
  'en:U for Unicycle': 'en_063',
  'ur:ایک پہیہ سائیکل': 'ur_063',
  'en:V for Van': 'en_064',
  'ur:وین': 'ur_064',
  'en:V for Violin': 'en_065',
  'ur:وائلن': 'ur_065',
  'en:V for Vegetables': 'en_066',
  'ur:سبزیاں': 'ur_066',
  'en:W for Watch': 'en_067',
  'ur:گھڑی': 'ur_067',
  'en:W for Watermelon': 'en_068',
  'ur:تربوز': 'ur_068',
  'en:W for Wheel': 'en_069',
  'ur:پہیہ': 'ur_069',
  'en:X for Xylophone': 'en_070',
  'ur:زائلوفون': 'ur_070',
  'en:X for X-ray': 'en_071',
  'ur:ایکسرے': 'ur_071',
  'en:X for Fox': 'en_072',
  'ur:لومڑی': 'ur_072',
  'en:Y for Yak': 'en_073',
  'ur:یاک': 'ur_073',
  'en:Y for Yacht': 'en_074',
  'ur:کشتی': 'ur_074',
  'en:Y for Yellow': 'en_075',
  'ur:پیلا': 'ur_075',
  'en:Z for Zebra': 'en_076',
  'ur:زیبرا': 'ur_076',
  'en:Z for Zoo': 'en_077',
  'ur:چڑیا گھر': 'ur_077',
  'en:Z for Zero': 'en_078',
  'ur:صفر': 'ur_078',
  'ur:آ سے آم': 'ur_079',
  'ur:آ سے آلو': 'ur_080',
  'ur:آ سے آنکھ': 'ur_081',
  'ur:ا سے اونٹ': 'ur_082',
  'ur:ا سے انار': 'ur_083',
  'ur:ا سے انڈا': 'ur_084',
  'ur:ب سے بطخ': 'ur_085',
  'ur:ب سے بلی': 'ur_086',
  'ur:ب سے بکری': 'ur_087',
  'ur:پ سے پہاڑ': 'ur_088',
  'ur:پ سے پتنگ': 'ur_089',
  'ur:پ سے پنکھا': 'ur_090',
  'ur:ت سے تتلی': 'ur_091',
  'ur:ت سے تربوز': 'ur_092',
  'ur:ت سے تالا': 'ur_093',
  'ur:ٹ سے ٹماٹر': 'ur_094',
  'ur:ٹ سے ٹوپی': 'ur_095',
  'ur:ٹ سے ٹرک': 'ur_096',
  'ur:ث سے ثمر': 'ur_097',
  'ur:ث سے ثور': 'ur_098',
  'ur:ث سے ثعلب': 'ur_099',
  'ur:ج سے جہاز': 'ur_100',
  'ur:ج سے جوتا': 'ur_101',
  'ur:ج سے جگ': 'ur_102',
  'ur:چ سے چاند': 'ur_103',
  'ur:چ سے چڑیا': 'ur_104',
  'ur:چ سے چابی': 'ur_105',
  'ur:ح سے حلوہ': 'ur_106',
  'ur:ح سے حوض': 'ur_107',
  'ur:ح سے حلیم': 'ur_108',
  'ur:خ سے خرگوش': 'ur_109',
  'ur:خ سے خربوزہ': 'ur_110',
  'ur:خ سے خوبانی': 'ur_111',
  'ur:د سے دروازہ': 'ur_112',
  'ur:د سے درخت': 'ur_113',
  'ur:د سے دادی': 'ur_114',
  'ur:ڈ سے ڈبہ': 'ur_115',
  'ur:ڈ سے ڈھول': 'ur_116',
  'ur:ڈ سے ڈاکٹر': 'ur_117',
  'ur:ذ سے ذرہ': 'ur_118',
  'ur:ذ سے ذہین': 'ur_119',
  'ur:ذ سے ذائقہ': 'ur_120',
  'ur:ر سے ریل': 'ur_121',
  'ur:ر سے روٹی': 'ur_122',
  'ur:ر سے ریچھ': 'ur_123',
  'ur:گھوڑا میں ڑ': 'ur_124',
  'ur:پہاڑ میں ڑ': 'ur_125',
  'ur:جھاڑو میں ڑ': 'ur_126',
  'ur:ز سے زرافہ': 'ur_127',
  'ur:ز سے زیبرا': 'ur_128',
  'ur:ز سے زمین': 'ur_129',
  'ur:ژ سے ژالہ': 'ur_130',
  'ur:اژدہا میں ژ': 'ur_131',
  'ur:ٹیلی ویژن میں ژ': 'ur_132',
  'ur:س سے سیب': 'ur_133',
  'ur:س سے سورج': 'ur_134',
  'ur:س سے سائیکل': 'ur_135',
  'ur:ش سے شیر': 'ur_136',
  'ur:ش سے شلجم': 'ur_137',
  'ur:ش سے شہد': 'ur_138',
  'ur:ص سے صابن': 'ur_139',
  'ur:ص سے صندوق': 'ur_140',
  'ur:ص سے صبح': 'ur_141',
  'ur:ض سے ضعیف': 'ur_142',
  'ur:ض سے ضعیفہ': 'ur_143',
  'ur:ض سے ضیافت': 'ur_144',
  'ur:ط سے طوطا': 'ur_145',
  'ur:ط سے طشتری': 'ur_146',
  'ur:ط سے طیارہ': 'ur_147',
  'ur:ظ سے ظروف': 'ur_148',
  'ur:ظ سے ظرف': 'ur_149',
  'ur:ظ سے ظہرانہ': 'ur_150',
  'ur:ع سے عینک': 'ur_151',
  'ur:ع سے عقاب': 'ur_152',
  'ur:ع سے عطر': 'ur_153',
  'ur:غ سے غبارہ': 'ur_154',
  'ur:غ سے غار': 'ur_155',
  'ur:غ سے غالیچہ': 'ur_156',
  'ur:ف سے فاختہ': 'ur_157',
  'ur:ف سے فوارہ': 'ur_158',
  'ur:ف سے فانوس': 'ur_159',
  'ur:ق سے قلم': 'ur_160',
  'ur:ق سے قینچی': 'ur_161',
  'ur:ق سے قمیض': 'ur_162',
  'ur:ک سے کتاب': 'ur_163',
  'ur:ک سے کتا': 'ur_164',
  'ur:ک سے کرسی': 'ur_165',
  'ur:گ سے گائے': 'ur_166',
  'ur:گ سے گاجر': 'ur_167',
  'ur:گ سے گلاب': 'ur_168',
  'ur:ل سے لیموں': 'ur_169',
  'ur:ل سے لڈو': 'ur_170',
  'ur:ل سے لٹو': 'ur_171',
  'ur:م سے مچھلی': 'ur_172',
  'ur:م سے مور': 'ur_173',
  'ur:م سے مرغی': 'ur_174',
  'ur:ن سے ناریل': 'ur_175',
  'ur:ن سے ناؤ': 'ur_176',
  'ur:ن سے ناک': 'ur_177',
  'ur:و سے ورق': 'ur_178',
  'ur:و سے وین': 'ur_179',
  'ur:و سے وردی': 'ur_180',
  'ur:ہ سے ہاتھی': 'ur_181',
  'ur:ہ سے ہرن': 'ur_182',
  'ur:ہ سے ہوائی جہاز': 'ur_183',
  'ur:گھڑی میں ھ': 'ur_184',
  'ur:گھر میں ھ': 'ur_185',
  'ur:پھول میں ھ': 'ur_186',
  'ur:مائیک میں ء': 'ur_187',
  'ur:چائے میں ء': 'ur_188',
  'ur:گائے میں ء': 'ur_189',
  'ur:ی سے یکہ': 'ur_190',
  'ur:ی سے یاک': 'ur_191',
  'ur:ی سے یخنی': 'ur_192',
  'ur:کیلے میں ے': 'ur_193',
  'ur:انڈے میں ے': 'ur_194',
  'ur:تارے میں ے': 'ur_195',
  'en:One': 'en_079',
  'ur:ایک': 'ur_196',
  'en:Two': 'en_080',
  'ur:دو': 'ur_197',
  'en:Three': 'en_081',
  'ur:تین': 'ur_198',
  'en:Four': 'en_082',
  'ur:چار': 'ur_199',
  'en:Five': 'en_083',
  'ur:پانچ': 'ur_200',
  'en:Six': 'en_084',
  'ur:چھ': 'ur_201',
  'en:Seven': 'en_085',
  'ur:سات': 'ur_202',
  'en:Eight': 'en_086',
  'ur:آٹھ': 'ur_203',
  'en:Nine': 'en_087',
  'ur:نو': 'ur_204',
  'en:Ten': 'en_088',
  'ur:دس': 'ur_205',
  'en:Eleven': 'en_089',
  'ur:گیارہ': 'ur_206',
  'en:Twelve': 'en_090',
  'ur:بارہ': 'ur_207',
  'en:Thirteen': 'en_091',
  'ur:تیرہ': 'ur_208',
  'en:Fourteen': 'en_092',
  'ur:چودہ': 'ur_209',
  'en:Fifteen': 'en_093',
  'ur:پندرہ': 'ur_210',
  'en:Sixteen': 'en_094',
  'ur:سولہ': 'ur_211',
  'en:Seventeen': 'en_095',
  'ur:سترہ': 'ur_212',
  'en:Eighteen': 'en_096',
  'ur:اٹھارہ': 'ur_213',
  'en:Nineteen': 'en_097',
  'ur:انیس': 'ur_214',
  'en:Twenty': 'en_098',
  'ur:بیس': 'ur_215',
  'en:Red': 'en_099',
  'ur:لال': 'ur_216',
  'en:Blue': 'en_100',
  'ur:نیلا': 'ur_217',
  'en:Green': 'en_101',
  'ur:سبز': 'ur_218',
  'en:Yellow': 'en_102',
  'en:Square': 'en_103',
  'ur:مربع': 'ur_219',
  'en:Triangle': 'en_104',
  'ur:مثلث': 'ur_220',
  'en:Circle': 'en_105',
  'ur:دائرہ': 'ur_221',
  'en:Star': 'en_106',
  'en:Cat': 'en_107',
  'en:Dog': 'en_108',
  'en:Rabbit': 'en_109',
  'en:Parrot': 'en_110',
  'en:Pigeon': 'en_111',
  'ur:کبوتر': 'ur_222',
  'en:Bird': 'en_112',
  'ur:پرندہ': 'ur_223',
  'en:Hen': 'en_113',
  'en:Duck': 'en_114',
  'en:Goat': 'en_115',
  'en:Sheep': 'en_116',
  'ur:بھیڑ': 'ur_224',
  'en:Cow': 'en_117',
  'ur:گائے': 'ur_225',
  'en:Buffalo': 'en_118',
  'ur:بھینس': 'ur_226',
  'en:Horse': 'en_119',
  'en:Donkey': 'en_120',
  'ur:گدھا': 'ur_227',
  'en:Camel': 'en_121',
  'ur:اونٹ': 'ur_228',
  'en:Fish': 'en_122',
  'en:Lion': 'en_123',
  'en:Tiger': 'en_124',
  'en:Elephant': 'en_125',
  'en:Giraffe': 'en_126',
  'en:Zebra': 'en_127',
  'en:Bear': 'en_128',
  'ur:ریچھ': 'ur_229',
  'en:Monkey': 'en_129',
  'en:Wolf': 'en_130',
  'ur:بھیڑیا': 'ur_230',
  'en:Fox': 'en_131',
  'en:Deer': 'en_132',
  'ur:ہرن': 'ur_231',
  'en:Crocodile': 'en_133',
  'ur:مگرمچھ': 'ur_232',
  'en:Snake': 'en_134',
  'ur:سانپ': 'ur_233',
  'en:Panda': 'en_135',
  'ur:پانڈا': 'ur_234',
  'en:Kangaroo': 'en_136',
  'en:Peacock': 'en_137',
  'en:Apple': 'en_138',
  'en:Banana': 'en_139',
  'en:Orange': 'en_140',
  'en:Grapes': 'en_141',
  'en:Mango': 'en_142',
  'en:Watermelon': 'en_143',
  'en:Melon': 'en_144',
  'ur:خربوزہ': 'ur_235',
  'en:Strawberry': 'en_145',
  'ur:سٹرابیری': 'ur_236',
  'en:Guava': 'en_146',
  'ur:امرود': 'ur_237',
  'en:Pomegranate': 'en_147',
  'ur:انار': 'ur_238',
  'en:Papaya': 'en_148',
  'ur:پپیتا': 'ur_239',
  'en:Pineapple': 'en_149',
  'ur:انناس': 'ur_240',
  'en:Peach': 'en_150',
  'ur:آڑو': 'ur_241',
  'en:Cherry': 'en_151',
  'ur:چیری': 'ur_242',
  'en:Pear': 'en_152',
  'ur:ناشپاتی': 'ur_243',
  'en:Lemon': 'en_153',
  'en:Coconut': 'en_154',
  'ur:ناریل': 'ur_244',
  'en:Carrot': 'en_155',
  'ur:گاجر': 'ur_245',
  'en:Potato': 'en_156',
  'ur:آلو': 'ur_246',
  'en:Tomato': 'en_157',
  'ur:ٹماٹر': 'ur_247',
  'en:Cucumber': 'en_158',
  'ur:کھیرا': 'ur_248',
  'en:Onion': 'en_159',
  'en:Brinjal': 'en_160',
  'ur:بینگن': 'ur_249',
  'en:Cauliflower': 'en_161',
  'ur:پھول گوبھی': 'ur_250',
  'en:Cabbage': 'en_162',
  'ur:بند گوبھی': 'ur_251',
  'en:Peas': 'en_163',
  'ur:مٹر': 'ur_252',
  'en:Spinach': 'en_164',
  'ur:پالک': 'ur_253',
  'en:Okra': 'en_165',
  'ur:بھنڈی': 'ur_254',
  'en:Pumpkin': 'en_166',
  'ur:کدو': 'ur_255',
  'en:Radish': 'en_167',
  'ur:مولی': 'ur_256',
  'en:Capsicum': 'en_168',
  'ur:شملہ مرچ': 'ur_257',
  'en:Garlic': 'en_169',
  'ur:لہسن': 'ur_258',
  'en:Turnip': 'en_170',
  'ur:شلجم': 'ur_259',
  'ur:کہاں ہے': 'ur_261',
};
