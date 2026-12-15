import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'audio_map.dart';
import 'data.dart';

void main() {
  runApp(const KidsLearningWorldApp());
}

// ---------- Colours ----------
const ink = Color(0xFF17325C);
const soft = Color(0xFF5A7099);
const lineColor = Color(0xFFCFE0F5);
const background = Color(0xFFEAF4FF);
const englishColor = Color(0xFFE5484D);
const urduColor = Color(0xFF12805C);
const mathColor = Color(0xFF2F62E0);
const worldColor = Color(0xFFD97706);
const sunColor = Color(0xFFFFC933);

// ---------- Sound ----------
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
Future<void> _sayOne(String text, String language) async {
  final name = audioFiles['$language:$text'];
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
  await _tts.awaitSpeakCompletion(true);
  await _tts.setLanguage(language == 'ur' ? 'ur-PK' : 'en-US');
  await _tts.setSpeechRate(0.35);
  await _tts.setVolume(1.0);
  await _tts.speak(text);
}

// Plays [text, 'en' or 'ur'] parts one after another.
Future<void> say(List<List<String>> parts) async {
  final turn = ++_audioTurn;
  try {
    await _tts.stop();
    await _player.stop();
    for (final part in parts) {
      if (turn != _audioTurn) return;
      await _sayOne(part[0], part[1]);
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  } catch (e) {
    debugPrint('Audio error: $e');
  }
}

Future<void> stopAudio() async {
  _audioTurn++;
  await _player.stop();
  await _tts.stop();
}

// ---------- App ----------
class KidsLearningWorldApp extends StatelessWidget {
  const KidsLearningWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kids Learning World',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: mathColor),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: ink,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ---------- Shared widgets ----------
Widget picture(String name, {BoxFit fit = BoxFit.contain}) => Image.asset(
      'assets/images/$name.webp',
      fit: fit,
      cacheWidth: 384,
    );

Widget urdu(String text,
        {double size = 20, Color color = ink, TextAlign? align}) =>
    Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: align ?? TextAlign.center,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w900,
        color: color,
        height: 1.5,
      ),
    );

// A chunky toy block that sinks a little when pressed.
class Block extends StatefulWidget {
  final Color color;
  final Widget child;
  final VoidCallback onTap;
  final EdgeInsets padding;

  const Block({
    super.key,
    required this.color,
    required this.child,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
  });

  @override
  State<Block> createState() => _BlockState();
}

class _BlockState extends State<Block> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          margin: EdgeInsets.only(top: down ? 4 : 0, bottom: down ? 2 : 6),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Color.lerp(widget.color, Colors.black, 0.38)!,
                offset: Offset(0, down ? 2 : 6),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

Widget button(String label, Color color, VoidCallback onTap) => Block(
      color: color,
      onTap: onTap,
      child: urdu(label, size: 18, color: Colors.white),
    );

enum Motion { sway, hop, breathe, wiggle }

// Keeps a picture moving.
class Moving extends StatefulWidget {
  final Widget child;
  final Motion motion;

  const Moving({super.key, required this.child, this.motion = Motion.sway});

  @override
  State<Moving> createState() => _MovingState();
}

class _MovingState extends State<Moving> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      controller.stop();
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: widget.child,
      builder: (context, child) {
        final wave = sin(controller.value * 2 * pi);
        switch (widget.motion) {
          case Motion.sway:
            return Transform.rotate(angle: wave * 0.07, child: child);
          case Motion.hop:
            return Transform.translate(
              offset: Offset(0, -6 * max(0.0, wave)),
              child: child,
            );
          case Motion.breathe:
            return Transform.scale(
              scale: 1 + 0.06 * max(0.0, wave),
              child: child,
            );
          case Motion.wiggle:
            return Transform.translate(
              offset: Offset(0, -5 * max(0.0, wave)),
              child: Transform.rotate(
                angle: sin(controller.value * 4 * pi) * 0.08,
                child: child,
              ),
            );
        }
      },
    );
  }
}

// A picture that pops in and then keeps moving.
class BigPicture extends StatelessWidget {
  final String name;

  const BigPicture({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final side = min(MediaQuery.of(context).size.height * 0.34, 300.0);
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.3, end: 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.elasticOut,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: SizedBox(
          width: side,
          height: side,
          child: Moving(motion: Motion.wiggle, child: picture(name)),
        ),
      ),
    );
  }
}

Future<void> showSheet(BuildContext context, Widget child) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
      child: child,
    ),
  );
  await stopAudio();
}

class Tabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const Tabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (var i = 0; i < labels.length; i++)
            ChoiceChip(
              label: urdu(labels[i],
                  size: 16, color: i == selected ? Colors.white : ink),
              selected: i == selected,
              showCheckmark: false,
              selectedColor: ink,
              backgroundColor: Colors.white,
              onSelected: (_) => onChanged(i),
            ),
        ],
      ),
    );
  }
}

class Section extends StatelessWidget {
  final String english;
  final String title;
  final List<Widget> children;

  const Section({
    super.key,
    required this.english,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Column(
          children: [
            Text(english,
                style: const TextStyle(fontWeight: FontWeight.w900)),
            urdu(title, size: 17),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: children,
        ),
      ),
    );
  }
}

// Cards with a picture and the two names. Tapping opens it large.
class ItemGrid extends StatelessWidget {
  final List<Item> items;

  const ItemGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      childAspectRatio: 0.66,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < items.length; i++)
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                final item = items[i];
                say([
                  [item.en, 'en'],
                  [item.ur, 'ur'],
                ]);
                showSheet(context, ItemSheet(item: item));
              },
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  children: [
                    Expanded(
                      child: Moving(
                        motion: Motion.values[i % 3],
                        child: picture(items[i].img),
                      ),
                    ),
                    FittedBox(child: urdu(items[i].ur, size: 17)),
                    FittedBox(
                      child: Text(
                        items[i].en,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, color: ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class ItemSheet extends StatelessWidget {
  final Item item;

  const ItemSheet({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BigPicture(name: item.img),
        TextButton(
          onPressed: () => say([
            [item.en, 'en']
          ]),
          child: Text(
            item.en,
            style: const TextStyle(
                fontSize: 32, fontWeight: FontWeight.w900, color: ink),
          ),
        ),
        TextButton(
          onPressed: () => say([
            [item.ur, 'ur']
          ]),
          child: urdu(item.ur, size: 34),
        ),
        button('بند کریں', soft, () => Navigator.pop(context)),
      ],
    );
  }
}

// ---------- Home ----------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget subject(BuildContext context, Color color, String mark, String english,
      String subtitle, Widget page) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Block(
        color: color,
        padding: const EdgeInsets.all(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => page),
        ),
        child: Row(
          children: [
            Container(
              width: 90,
              height: 78,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0x2BFFFFFF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: FittedBox(
                child: Text(
                  mark,
                  style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    english,
                    style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: Colors.white),
                  ),
                  urdu(subtitle, size: 17, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            const Text(
              'Learning Kids World',
              style: TextStyle(
                  fontSize: 29, fontWeight: FontWeight.w900, color: ink),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: urdu('آؤ کھیل کھیل میں سیکھیں', size: 18),
            ),
            const SizedBox(height: 16),
            subject(context, englishColor, 'Aa', 'English',
                'انگریزی حروف اور الفاظ', const EnglishPage()),
            subject(context, urduColor, 'ا ب', 'Urdu', 'اردو حروفِ تہجی',
                const UrduPage()),
            subject(context, mathColor, '123', 'Maths', 'گنتی، شکلیں اور رنگ',
                const MathsPage()),
            subject(context, worldColor, 'میں', 'My World', 'میری دنیا',
                const WorldPage()),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const CreditsPage()),
              ),
              child: const Text('Picture credits'),
            ),
          ],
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
        future: rootBundle
            .loadString('assets/images/LICENSE-fluent-emoji.txt'),
        builder: (context, snapshot) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(snapshot.data ?? ''),
        ),
      ),
    );
  }
}

// ---------- Letters ----------
// Words already seen for each letter, and the last one shown.
final Map<String, Set<int>> _seen = {};
final Map<String, int> _last = {};

class LetterGrid extends StatefulWidget {
  final List<Letter> letters;
  final bool english;
  final bool small;

  const LetterGrid({
    super.key,
    required this.letters,
    required this.english,
    this.small = false,
  });

  @override
  State<LetterGrid> createState() => _LetterGridState();
}

class _LetterGridState extends State<LetterGrid> {
  Future<void> open(Letter letter) async {
    await showSheet(
      context,
      LetterSheet(letter: letter, english: widget.english),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      mainAxisSpacing: 8,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final letter in widget.letters)
          Block(
            color: widget.english ? englishColor : urduColor,
            padding: const EdgeInsets.all(4),
            onTap: () => open(letter),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: FittedBox(
                    child: Text(
                      widget.small
                          ? letter.letter.toLowerCase()
                          : letter.letter,
                      style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          color: Colors.white),
                    ),
                  ),
                ),
                if (_seen[letter.letter]?.length == letter.words.length)
                  const Align(
                    alignment: Alignment.topRight,
                    child: Icon(Icons.star, color: sunColor, size: 18),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

// Each tap shows the next word of a letter.
class LetterSheet extends StatefulWidget {
  final Letter letter;
  final bool english;

  const LetterSheet({super.key, required this.letter, required this.english});

  @override
  State<LetterSheet> createState() => _LetterSheetState();
}

class _LetterSheetState extends State<LetterSheet> {
  late int index;

  String get letter => widget.letter.letter;
  Item get word => widget.letter.words[index];

  @override
  void initState() {
    super.initState();
    index = ((_last[letter] ?? -1) + 1) % widget.letter.words.length;
    show();
  }

  void show() {
    _last[letter] = index;
    _seen.putIfAbsent(letter, () => <int>{}).add(index);
    speak();
  }

  void speak() => say(widget.english
      ? [
          ['$letter for ${word.en}', 'en'],
          [word.ur, 'ur'],
        ]
      : [
          [word.full, 'ur'],
        ]);

  void next() {
    setState(() => index = (index + 1) % widget.letter.words.length);
    show();
  }

  Widget caseLetter(String text, String label) => Column(
        children: [
          Text(text,
              style: const TextStyle(
                  fontSize: 52,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  color: englishColor)),
          urdu(label, size: 14, color: soft),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.english)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              caseLetter(letter, 'بڑا'),
              const SizedBox(width: 32),
              caseLetter(letter.toLowerCase(), 'چھوٹا'),
            ],
          ),
        GestureDetector(
          onTap: next,
          child: BigPicture(key: ValueKey(index), name: word.img),
        ),
        if (widget.english)
          Text('$letter for ${word.en}',
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w900, color: ink)),
        urdu(widget.english ? word.ur : word.full, size: 34),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.letter.words.length; i++)
              Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.circle,
                    size: 13, color: i == index ? worldColor : lineColor),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 4,
          children: [
            button('دوبارہ سنیں', mathColor, speak),
            button('اگلی تصویر', urduColor, next),
            button('لکھیں', worldColor, () {
              stopAudio();
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      TracePage(letter: letter, english: widget.english),
                ),
              );
            }),
            button('بند کریں', soft, () => Navigator.pop(context)),
          ],
        ),
      ],
    );
  }
}

// ---------- English ----------
class EnglishPage extends StatefulWidget {
  const EnglishPage({super.key});

  @override
  State<EnglishPage> createState() => _EnglishPageState();
}

class _EnglishPageState extends State<EnglishPage> {
  int tab = 0;

  List<Question> pool() => [
        for (final letter in englishLetters)
          for (final word in letter.words)
            itemQuestion(Item(word.img, word.en, word.ur)),
      ];

  @override
  Widget build(BuildContext context) {
    return Section(
      english: 'English',
      title: 'انگریزی',
      children: [
        Tabs(
          labels: const ['ABC بڑے', 'abc چھوٹے', 'بڑا چھوٹا ملائیں'],
          selected: tab,
          onChanged: (i) => setState(() => tab = i),
        ),
        if (tab == 2)
          const MatchGame()
        else ...[
          LetterGrid(
              letters: englishLetters, english: true, small: tab == 1),
          quizButton(context, englishColor, pool),
        ],
      ],
    );
  }
}

// Find the small letter that belongs to the capital letter.
class MatchGame extends StatefulWidget {
  const MatchGame({super.key});

  @override
  State<MatchGame> createState() => _MatchGameState();
}

class _MatchGameState extends State<MatchGame> {
  late String target;
  late List<String> choices;
  final Set<String> wrong = {};
  bool solved = false;

  @override
  void initState() {
    super.initState();
    deal();
  }

  void deal() {
    final all = englishLetters.map((l) => l.letter).toList()..shuffle();
    target = all.first;
    choices = all.take(3).toList()..shuffle();
    wrong.clear();
    solved = false;
  }

  Future<void> choose(String letter) async {
    if (solved) return;
    if (letter != target) {
      setState(() => wrong.add(letter));
      say([
        [letter, 'en']
      ]);
      return;
    }
    setState(() => solved = true);
    say([
      ['Capital', 'en'],
      [target, 'en'],
      ['small', 'en'],
      [target, 'en'],
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (mounted) setState(deal);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        urdu('اس بڑے حرف کا چھوٹا حرف چنیں', size: 19),
        Text(target,
            style: const TextStyle(
                fontSize: 96,
                fontWeight: FontWeight.w900,
                color: englishColor)),
        Row(
          children: [
            for (final letter in choices)
              Expanded(
                child: ChoiceBox(
                  wrong: wrong.contains(letter),
                  right: solved && letter == target,
                  onTap: () => choose(letter),
                  child: FittedBox(
                    child: Text(letter.toLowerCase(),
                        style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: ink)),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------- Urdu ----------
class UrduPage extends StatelessWidget {
  const UrduPage({super.key});

  // Letters that sit inside the word are left out of the quiz.
  List<Question> pool() => [
        for (final letter in urduLetters)
          if (!const ['ڑ', 'ژ', 'ھ', 'ء', 'ے'].contains(letter.letter))
            for (final word in letter.words)
              Question(
                key: word.ur,
                title: '${word.ur} کہاں ہے؟',
                ask: [
                  [word.ur, 'ur'],
                  ['کہاں ہے', 'ur'],
                ],
                answer: [
                  [word.ur, 'ur'],
                ],
                choice: picture(word.img),
                look: word.img,
              ),
      ];

  @override
  Widget build(BuildContext context) {
    return Section(
      english: 'Urdu',
      title: 'اردو',
      children: [
        // The Urdu alphabet starts from the right.
        const Directionality(
          textDirection: TextDirection.rtl,
          child: LetterGrid(letters: urduLetters, english: false),
        ),
        quizButton(context, urduColor, pool),
      ],
    );
  }
}

// ---------- Maths ----------
class MathsPage extends StatefulWidget {
  const MathsPage({super.key});

  @override
  State<MathsPage> createState() => _MathsPageState();
}

class _MathsPageState extends State<MathsPage> {
  int tab = 0;
  int number = 3;
  final List<int> counted = [];

  void pick(int n) {
    setState(() {
      number = n;
      counted.clear();
    });
    say([
      [numberNames[n - 1][0], 'en'],
      [numberNames[n - 1][1], 'ur'],
    ]);
  }

  void count(int apple) {
    if (counted.contains(apple)) return;
    setState(() => counted.add(apple));
    say([
      [numberNames[counted.length - 1][1], 'ur'],
    ]);
  }

  List<Question> countPool() => [
        for (var n = 1; n <= 10; n++)
          Question(
            key: '$n',
            title: '${numberNames[n - 1][1]} سیب کہاں ہیں؟',
            ask: [
              [numberNames[n - 1][1], 'ur'],
              ['سیب کہاں ہیں', 'ur'],
            ],
            answer: [
              [numberNames[n - 1][1], 'ur'],
            ],
            choice: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 2,
                runSpacing: 2,
                children: [
                  for (var i = 0; i < n; i++)
                    SizedBox(width: 22, child: picture(applePicture)),
                ],
              ),
            ),
            look: '$n',
          ),
      ];

  Widget counting() {
    return Column(
      children: [
        GridView.count(
          crossAxisCount: 5,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var n = 1; n <= numberNames.length; n++)
              Material(
                color: n == number ? mathColor : Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => pick(n),
                  child: Center(
                    child: Text('$n',
                        style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: n == number ? Colors.white : ink)),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text('$number',
                  style: const TextStyle(
                      fontSize: 76,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      color: ink)),
              Text(numberNames[number - 1][0],
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: ink)),
              urdu(numberNames[number - 1][1], size: 28),
              urdu('ہر سیب کو چھو کر گنیں', size: 16),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < number; i++)
                    GestureDetector(
                      key: ValueKey('$number-$i'),
                      onTap: () => count(i),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 350 + i * 110),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            picture(applePicture),
                            if (counted.contains(i))
                              CircleAvatar(
                                backgroundColor: const Color(0xD92F62E0),
                                child: Text('${counted.indexOf(i) + 1}',
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white)),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Section(
      english: 'Maths',
      title: 'ریاضی',
      children: [
        Tabs(
          labels: const ['گنتی', 'شکلیں', 'رنگ'],
          selected: tab,
          onChanged: (i) => setState(() {
            tab = i;
            counted.clear();
          }),
        ),
        if (tab == 0) ...[
          counting(),
          quizButton(context, mathColor, countPool),
        ] else ...[
          ItemGrid(
            key: ValueKey(tab),
            items: tab == 1 ? shapeItems : colorItems,
          ),
          quizButton(context, mathColor, () => [
                for (final item in tab == 1 ? shapeItems : colorItems)
                  itemQuestion(item),
              ]),
        ],
      ],
    );
  }
}

// ---------- My World ----------
class WorldPage extends StatefulWidget {
  const WorldPage({super.key});

  @override
  State<WorldPage> createState() => _WorldPageState();
}

class _WorldPageState extends State<WorldPage> {
  int tab = 0;

  static const lists = <List<Item>>[
    familyItems,
    [],
    flowerItems,
    fruitItems,
    vegetableItems,
    petItems,
    wildItems,
  ];

  @override
  Widget build(BuildContext context) {
    final items = tab == 0 ? const <Item>[] : lists[tab - 1];
    return Section(
      english: 'My World',
      title: 'میری دنیا',
      children: [
        Tabs(
          labels: const [
            'میرا تعارف',
            'خاندان',
            'جسم کے حصے',
            'پھول',
            'پھل',
            'سبزیاں',
            'پالتو جانور',
            'جنگلی جانور',
          ],
          selected: tab,
          onChanged: (i) {
            stopAudio();
            setState(() => tab = i);
          },
        ),
        if (tab == 0) const IntroCard(),
        if (tab == 2) const BodyParts(),
        if (items.isNotEmpty) ...[
          ItemGrid(key: ValueKey(tab), items: items),
          quizButton(context, worldColor,
              () => [for (final item in items) itemQuestion(item)]),
        ],
      ],
    );
  }
}

// The child's name, age and city, read aloud by the phone's voice.
class IntroCard extends StatefulWidget {
  const IntroCard({super.key});

  @override
  State<IntroCard> createState() => _IntroCardState();
}

class _IntroCardState extends State<IntroCard> {
  final name = TextEditingController();
  final age = TextEditingController();
  final city = TextEditingController();
  bool girl = false;
  String sentence = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final saved = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      name.text = saved.getString('name') ?? '';
      age.text = saved.getString('age') ?? '';
      city.text = saved.getString('city') ?? '';
      girl = saved.getBool('girl') ?? false;
    });
  }

  Future<void> introduce() async {
    FocusScope.of(context).unfocus();
    final parts = [
      if (name.text.trim().isNotEmpty) 'میرا نام ${name.text.trim()} ہے۔',
      if (age.text.trim().isNotEmpty) 'میری عمر ${age.text.trim()} سال ہے۔',
      if (city.text.trim().isNotEmpty)
        'میں ${city.text.trim()} میں ${girl ? 'رہتی' : 'رہتا'} ہوں۔',
    ];
    setState(() => sentence =
        parts.isEmpty ? 'پہلے اپنا نام لکھیں۔' : parts.join(' '));
    if (parts.isNotEmpty) {
      say([
        [sentence, 'ur']
      ]);
    }
    final saved = await SharedPreferences.getInstance();
    await saved.setString('name', name.text);
    await saved.setString('age', age.text);
    await saved.setString('city', city.text);
    await saved.setBool('girl', girl);
  }

  @override
  void dispose() {
    name.dispose();
    age.dispose();
    city.dispose();
    super.dispose();
  }

  Widget field(String label, TextEditingController controller,
      {TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          label: urdu(label, size: 16, color: soft),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          field('میرا نام', name),
          field('میری عمر (سال)', age, keyboard: TextInputType.number),
          field('میرا شہر', city),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: urdu('لڑکا', size: 16)),
              ButtonSegment(value: true, label: urdu('لڑکی', size: 16)),
            ],
            selected: {girl},
            onSelectionChanged: (value) =>
                setState(() => girl = value.first),
          ),
          const SizedBox(height: 14),
          button('میرا تعارف سنیں', worldColor, introduce),
          if (sentence.isNotEmpty) urdu(sentence, size: 24),
        ],
      ),
    );
  }
}

// Places of the body parts on assets/images/kid.webp, which is 200 x 330.
const bodyAreas = <String, List<Rect>>{
  'mouth': [Rect.fromLTRB(78, 94, 122, 112)],
  'nose': [Rect.fromLTRB(89, 72, 111, 93)],
  'eye': [Rect.fromLTRB(68, 56, 92, 80), Rect.fromLTRB(108, 56, 132, 80)],
  'ear': [Rect.fromLTRB(36, 54, 54, 82), Rect.fromLTRB(146, 54, 164, 82)],
  'hair': [Rect.fromLTRB(54, 14, 146, 48)],
  'head': [Rect.fromLTRB(50, 16, 150, 118)],
  'hand': [Rect.fromLTRB(16, 191, 48, 223), Rect.fromLTRB(152, 191, 184, 223)],
  'foot': [Rect.fromLTRB(52, 286, 100, 314), Rect.fromLTRB(100, 286, 148, 314)],
  'arm': [Rect.fromLTRB(24, 124, 66, 192), Rect.fromLTRB(134, 124, 176, 192)],
  'tummy': [Rect.fromLTRB(66, 118, 134, 214)],
  'leg': [Rect.fromLTRB(72, 214, 128, 288)],
};

class BodyParts extends StatefulWidget {
  const BodyParts({super.key});

  @override
  State<BodyParts> createState() => _BodyPartsState();
}

class _BodyPartsState extends State<BodyParts> {
  String? shown;
  String? target; // set while the finding game runs

  List<String> part(String id) => bodyParts.firstWhere((p) => p[0] == id);

  void ask() {
    final ids = bodyAreas.keys.where((id) => id != target).toList()..shuffle();
    setState(() {
      target = ids.first;
      shown = null;
    });
    say([
      [part(target!)[2], 'ur'],
      ['کہاں ہے', 'ur'],
    ]);
  }

  Future<void> tap(Offset point) async {
    String? found;
    for (final entry in bodyAreas.entries) {
      if (entry.value.any((r) => r.contains(point))) {
        found = entry.key;
        break;
      }
    }
    if (found == null) return;
    if (target == null) {
      setState(() => shown = found);
      say([
        [part(found)[1], 'en'],
        [part(found)[2], 'ur'],
      ]);
      return;
    }
    // Areas overlap, so any area of the asked part counts.
    if (bodyAreas[target]!.any((r) => r.contains(point))) {
      final solved = target!;
      setState(() => shown = solved);
      say([
        [part(solved)[2], 'ur']
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      if (mounted && target == solved) ask();
    } else {
      say([
        [part(target!)[2], 'ur'],
        ['کہاں ہے', 'ur'],
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = target != null
        ? '${part(target!)[2]} کہاں ہے؟'
        : shown != null
            ? part(shown!)[2]
            : 'کسی حصے کو چھوئیں';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          urdu(title, size: 30),
          Text(
            target == null && shown != null ? part(shown!)[1] : ' ',
            style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.w900, color: ink),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: AspectRatio(
                aspectRatio: 200 / 330,
                child: LayoutBuilder(
                  builder: (context, size) => GestureDetector(
                    onTapUp: (d) =>
                        tap(d.localPosition * (200 / size.maxWidth)),
                    child: CustomPaint(
                      foregroundPainter: HighlightPainter(
                          shown == null ? const [] : bodyAreas[shown]!),
                      child: picture('kid', fit: BoxFit.fill),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          button('ڈھونڈو کھیل', worldColor, ask),
        ],
      ),
    );
  }
}

class HighlightPainter extends CustomPainter {
  final List<Rect> areas;

  HighlightPainter(this.areas);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    final paint = Paint()
      ..color = sunColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    for (final area in areas) {
      canvas.drawOval(area, paint);
    }
  }

  @override
  bool shouldRepaint(HighlightPainter old) => old.areas != areas;
}

// ---------- Picture quiz ----------
class Question {
  final String key; // to avoid asking the same thing twice
  final String title;
  final String? english;
  final List<List<String>> ask;
  final List<List<String>> answer;
  final Widget choice;
  final String look; // two choices must not look the same

  const Question({
    required this.key,
    required this.title,
    this.english,
    required this.ask,
    required this.answer,
    required this.choice,
    required this.look,
  });
}

Question itemQuestion(Item item) => Question(
      key: item.en,
      title: '${item.ur} کہاں ہے؟',
      english: 'Where is ${item.en}?',
      ask: [
        [item.en, 'en'],
        [item.ur, 'ur'],
        ['کہاں ہے', 'ur'],
      ],
      answer: [
        [item.ur, 'ur'],
      ],
      choice: picture(item.img),
      look: item.img,
    );

Widget quizButton(
        BuildContext context, Color color, List<Question> Function() pool) =>
    Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Center(
        child: button(
          'تصویری کوئز کھیلیں',
          color,
          () => showSheet(context, Quiz(pool: pool())),
        ),
      ),
    );

class ChoiceBox extends StatelessWidget {
  final bool wrong;
  final bool right;
  final VoidCallback onTap;
  final Widget child;

  const ChoiceBox({
    super.key,
    required this.wrong,
    required this.right,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: wrong ? 0.35 : 1,
        child: Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(6),
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              width: right ? 7 : 4,
              color: right
                  ? urduColor
                  : wrong
                      ? englishColor
                      : lineColor,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// Five questions; a star for each one answered right the first time.
class Quiz extends StatefulWidget {
  final List<Question> pool;

  const Quiz({super.key, required this.pool});

  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  final Set<String> used = {};
  final Set<Question> wrong = {};
  late Question answer;
  late List<Question> choices;
  int number = 0;
  int score = 0;
  bool solved = false;

  @override
  void initState() {
    super.initState();
    deal();
  }

  void deal() {
    final fresh = widget.pool.where((q) => !used.contains(q.key)).toList();
    answer = (fresh.isEmpty ? [...widget.pool] : fresh..shuffle()).first;
    used.add(answer.key);
    final others = widget.pool
        .where((q) => q.key != answer.key && q.look != answer.look)
        .toList()
      ..shuffle();
    choices = [answer, ...others.take(2)]..shuffle();
    wrong.clear();
    solved = false;
    say(answer.ask);
  }

  Future<void> choose(Question choice) async {
    if (solved) return;
    if (choice != answer) {
      setState(() => wrong.add(choice));
      say(answer.ask);
      return;
    }
    setState(() {
      solved = true;
      if (wrong.isEmpty) score++;
    });
    say(answer.answer);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() {
      number++;
      if (number < 5) deal();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (number == 5) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('★' * score + '☆' * (5 - score),
              style: const TextStyle(fontSize: 46, color: sunColor)),
          urdu('پانچ میں سے $score پہلی بار درست', size: 26),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: [
              button('دوبارہ کھیلیں', mathColor, () {
                setState(() {
                  number = 0;
                  score = 0;
                  used.clear();
                  deal();
                });
              }),
              button('بند کریں', soft, () => Navigator.pop(context)),
            ],
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        urdu('سوال ${number + 1} / 5', size: 15, color: soft),
        urdu(answer.title, size: 30),
        if (answer.english != null)
          Text(answer.english!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w900, color: ink)),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final choice in choices)
              Expanded(
                child: ChoiceBox(
                  wrong: wrong.contains(choice),
                  right: solved && choice == answer,
                  onTap: () => choose(choice),
                  child: Moving(motion: Motion.breathe, child: choice.choice),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: [
            button('سوال سنیں', mathColor, () => say(answer.ask)),
            button('بند کریں', soft, () => Navigator.pop(context)),
          ],
        ),
      ],
    );
  }
}

// ---------- Letter tracing ----------
class TracePage extends StatefulWidget {
  final String letter;
  final bool english;

  const TracePage({super.key, required this.letter, required this.english});

  @override
  State<TracePage> createState() => _TracePageState();
}

// The drawing square is measured as 200 x 200 everywhere below.
class _TracePageState extends State<TracePage> {
  final List<List<Offset>> strokes = [];
  bool small = false;
  Rect? inkBox;
  int? stars;

  String get letter =>
      small ? widget.letter.toLowerCase() : widget.letter;

  @override
  void initState() {
    super.initState();
    prepare();
  }

  TextPainter textPainter(Color color) => TextPainter(
        text: TextSpan(
          text: letter,
          style: TextStyle(
              fontSize: 160, fontWeight: FontWeight.w900, color: color),
        ),
        textDirection:
            widget.english ? TextDirection.ltr : TextDirection.rtl,
      )..layout();

  Future<List<bool>> mask(void Function(Canvas) draw) async {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final image = await recorder.endRecording().toImage(200, 200);
    final data = (await image.toByteData())!;
    image.dispose();
    return List.generate(200 * 200, (i) => data.getUint8(i * 4 + 3) > 128);
  }

  // Finds where the letter's ink really is, to centre it in the square.
  Future<void> prepare() async {
    final wanted = letter;
    say([
      [widget.english ? wanted : widget.letter, widget.english ? 'en' : 'ur'],
    ]);
    final recorder = ui.PictureRecorder();
    textPainter(Colors.black)
        .paint(Canvas(recorder), const Offset(100, 100));
    final image = await recorder.endRecording().toImage(600, 600);
    final data = (await image.toByteData())!;
    image.dispose();
    var left = 600, top = 600, right = 0, bottom = 0;
    for (var y = 0; y < 600; y++) {
      for (var x = 0; x < 600; x++) {
        if (data.getUint8((y * 600 + x) * 4 + 3) > 128) {
          left = min(left, x);
          top = min(top, y);
          right = max(right, x + 1);
          bottom = max(bottom, y + 1);
        }
      }
    }
    if (!mounted || wanted != letter || right <= left) return;
    setState(() => inkBox = Rect.fromLTRB(left - 100.0, top - 100.0,
        right - 100.0, bottom - 100.0));
  }

  void drawLetter(Canvas canvas, Color color) {
    final box = inkBox!;
    final scale = min(152 / box.width, 152 / box.height);
    canvas.save();
    canvas.translate(100, 100);
    canvas.scale(scale);
    canvas.translate(-box.center.dx, -box.center.dy);
    textPainter(color).paint(canvas, Offset.zero);
    canvas.restore();
  }

  Future<void> check() async {
    if (inkBox == null) return;
    final shape = await mask((c) => drawLetter(c, Colors.black));
    final wide = await mask((c) {
      drawLetter(c, Colors.black);
      for (var a = 0; a < 8; a++) {
        c.save();
        c.translate(cos(a * pi / 4) * 9, sin(a * pi / 4) * 9);
        drawLetter(c, Colors.black);
        c.restore();
      }
    });
    final thick = await mask((c) => drawStrokes(c, strokes, 18, Colors.black));
    final thin = await mask((c) => drawStrokes(c, strokes, 3, Colors.black));
    var letterPixels = 0, covered = 0, drawn = 0, inside = 0;
    for (var i = 0; i < 200 * 200; i++) {
      if (shape[i]) {
        letterPixels++;
        if (thick[i]) covered++;
      }
      if (thin[i]) {
        drawn++;
        if (wide[i]) inside++;
      }
    }
    final c = letterPixels == 0 ? 0 : covered / letterPixels;
    final p = drawn == 0 ? 0 : inside / drawn;
    if (!mounted) return;
    setState(() => stars = c > 0.8 && p > 0.75
        ? 3
        : c > 0.6 && p > 0.55
            ? 2
            : c > 0.35 && p > 0.4
                ? 1
                : 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: urdu('انگلی سے لکھیں', size: 20)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(
                      builder: (context, size) {
                        final unit = 200 / size.maxWidth;
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: ColoredBox(
                            color: const Color(0xFFFFFDF4),
                            child: GestureDetector(
                              onPanStart: (d) => setState(() =>
                                  strokes.add([d.localPosition * unit])),
                              onPanUpdate: (d) => setState(() =>
                                  strokes.last.add(d.localPosition * unit)),
                              child: CustomPaint(
                                painter: TracePainter(this),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 62,
                child: Center(
                  child: stars == null
                      ? null
                      : stars == 0
                          ? urdu('حرف کے اوپر انگلی پھیر کر دوبارہ کوشش کریں',
                              size: 16)
                          : Text('★' * stars! + '☆' * (3 - stars!),
                              style: const TextStyle(
                                  fontSize: 42, color: sunColor)),
                ),
              ),
              Wrap(
                spacing: 10,
                children: [
                  if (widget.english)
                    button(small ? widget.letter : widget.letter.toLowerCase(),
                        englishColor, () {
                      setState(() {
                        small = !small;
                        inkBox = null;
                        stars = null;
                        strokes.clear();
                      });
                      prepare();
                    }),
                  button('جانچیں', urduColor, check),
                  button('صاف کریں', worldColor, () {
                    setState(() {
                      stars = null;
                      strokes.clear();
                    });
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void drawStrokes(
    Canvas canvas, List<List<Offset>> strokes, double width, Color color) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  for (final stroke in strokes) {
    final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
    for (final point in stroke) {
      path.lineTo(point.dx + 0.1, point.dy);
    }
    canvas.drawPath(path, paint);
  }
}

class TracePainter extends CustomPainter {
  final _TracePageState page;

  TracePainter(this.page);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    if (page.inkBox != null) {
      page.drawLetter(canvas, const Color(0xFFC9D6EA));
    }
    drawStrokes(canvas, page.strokes, 10.5, const Color(0xFFF97316));
  }

  // The stroke lists change in place, so always repaint.
  @override
  bool shouldRepaint(TracePainter old) => true;
}
