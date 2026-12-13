import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const KidsLearningWorldApp());
}

// Shared text-to-speech engine.
final FlutterTts _tts = FlutterTts();

final AudioPlayer _player = AudioPlayer();

// Plays the recorded file if it is in assets/audio,
// otherwise uses the phone's text-to-speech.
Future<void> speakWord(String word, String language) async {
  try {
    await _tts.stop();
    await _player.stop();

    final name = audioFiles['${language.substring(0, 2)}:$word'];
    if (name != null) {
      for (final ext in ['mp3', 'm4a', 'wav']) {
        try {
          await rootBundle.load('assets/audio/$name.$ext');
        } catch (_) {
          continue;
        }
        await _player.play(AssetSource('audio/$name.$ext'));
        return;
      }
    }

    await _tts.setLanguage(language);
    await _tts.setSpeechRate(0.42);
    await _tts.setVolume(1.0);
    await _tts.speak(word);
  } catch (e) {
    debugPrint('Audio error: $e');
  }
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
    final count = numberValues[item.emoji];
    if (count != null) {
      return FittedBox(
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
                  color: Color(0xFF30234D),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: List.generate(
                  count,
                  (_) => ClipOval(
                    child: Image.asset(
                      picturePath(countingPictures[number - 1], 1),
                      width: 36,
                      height: 36,
                      cacheWidth: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Image.asset(
      picturePath(pictureNames[item.emoji]!, number),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: 500,
    );
  }
}

// Speaks the word and opens a large box with its three pictures.
void showWordBox(BuildContext context, LearningItem item, bool urduPage) {
  speakWord(
    urduPage ? item.urdu : item.english,
    urduPage ? 'ur-PK' : 'en-US',
  );
  showDialog<void>(
    context: context,
    builder: (_) => WordBox(item: item),
  );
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
      color: const Color(0xFFF1ECFF),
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
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF30234D),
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
              Row(
                children: [
                  for (var n = 1; n <= 3; n++)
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
                                  ? const Color(0xFF7556C9)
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
              wordButton(item.english, 'en-US'),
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F5FF),
      ),
      home: const HomePage(),
    );
  }
}

class LearningItem {
  final String emoji;
  final String english;
  final String urdu;

  const LearningItem(this.emoji, this.english, this.urdu);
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
    color: Color(0xFFE2EAFE),
    items: [
      LearningItem('🍎', 'A for Apple', 'A سے Apple - سیب'),
      LearningItem('⚽', 'B for Ball', 'B سے Ball - گیند'),
      LearningItem('🐱', 'C for Cat', 'C سے Cat - بلی'),
      LearningItem('🐶', 'D for Dog', 'D سے Dog - کتا'),
      LearningItem('🥚', 'E for Egg', 'E سے Egg - انڈا'),
      LearningItem('🐟', 'F for Fish', 'F سے Fish - مچھلی'),
      LearningItem('🍇', 'G for Grapes', 'G سے Grapes - انگور'),
      LearningItem('🏠', 'H for House', 'H سے House - گھر'),
      LearningItem('🍦', 'I for Ice cream', 'I سے Ice cream - آئس کریم'),
      LearningItem('🧃', 'J for Juice', 'J سے Juice - جوس'),
      LearningItem('🪁', 'K for Kite', 'K سے Kite - پتنگ'),
      LearningItem('🦁', 'L for Lion', 'L سے Lion - شیر'),
      LearningItem('🥭', 'M for Mango', 'M سے Mango - آم'),
      LearningItem('👃', 'N for Nose', 'N سے Nose - ناک'),
      LearningItem('🍊', 'O for Orange', 'O سے Orange - مالٹا'),
      LearningItem('🦜', 'P for Parrot', 'P سے Parrot - طوطا'),
      LearningItem('👸', 'Q for Queen', 'Q سے Queen - ملکہ'),
      LearningItem('🐰', 'R for Rabbit', 'R سے Rabbit - خرگوش'),
      LearningItem('☀️', 'S for Sun', 'S سے Sun - سورج'),
      LearningItem('🌳', 'T for Tree', 'T سے Tree - درخت'),
      LearningItem('☂️', 'U for Umbrella', 'U سے Umbrella - چھتری'),
      LearningItem('🚐', 'V for Van', 'V سے Van - وین'),
      LearningItem('⌚', 'W for Watch', 'W سے Watch - گھڑی'),
      LearningItem('🎶', 'X for Xylophone', 'X سے Xylophone - زائلوفون'),
      LearningItem('🐂', 'Y for Yak', 'Y سے Yak - یاک'),
      LearningItem('🦓', 'Z for Zebra', 'Z سے Zebra - زیبرا'),
    ],
  ),
  LearningCategory(
    emoji: 'ا ب پ',
    english: 'Urdu Alphabet',
    urdu: 'اردو حروف تہجی',
    color: Color(0xFFFFE8D9),
    items: [
      LearningItem('🐫', 'Alif - Camel', 'ا سے اونٹ'),
      LearningItem('🦆', 'Bay - Duck', 'ب سے بطخ'),
      LearningItem('⛰️', 'Pay - Mountain', 'پ سے پہاڑ'),
      LearningItem('🦋', 'Tay - Butterfly', 'ت سے تتلی'),
      LearningItem('🍅', 'Ttay - Tomato', 'ٹ سے ٹماٹر'),
      LearningItem('🍑', 'Say - Fruit', 'ث سے ثمر'),
      LearningItem('✈️', 'Jeem - Airplane', 'ج سے جہاز'),
      LearningItem('🌙', 'Chay - Moon', 'چ سے چاند'),
      LearningItem('🍮', 'Hay - Halwa', 'ح سے حلوہ'),
      LearningItem('🐰', 'Khay - Rabbit', 'خ سے خرگوش'),
      LearningItem('🚪', 'Daal - Door', 'د سے دروازہ'),
      LearningItem('📦', 'Ddaal - Box', 'ڈ سے ڈبہ'),
      LearningItem('✨', 'Zaal - Particle', 'ذ سے ذرہ'),
      LearningItem('🚂', 'Ray - Train', 'ر سے ریل'),
      LearningItem('🐎', 'Rray - Horse', 'گھوڑا میں ڑ'),
      LearningItem('🦒', 'Zay - Giraffe', 'ز سے زرافہ'),
      LearningItem('🌨️', 'Zhay - Hail', 'ژ سے ژالہ'),
      LearningItem('🍎', 'Seen - Apple', 'س سے سیب'),
      LearningItem('🦁', 'Sheen - Lion', 'ش سے شیر'),
      LearningItem('🧼', 'Suad - Soap', 'ص سے صابن'),
      LearningItem('👴', 'Zuad - Old man', 'ض سے ضعیف'),
      LearningItem('🦜', 'Toay - Parrot', 'ط سے طوطا'),
      LearningItem('🍽️', 'Zoay - Utensils', 'ظ سے ظروف'),
      LearningItem('👓', 'Ain - Glasses', 'ع سے عینک'),
      LearningItem('🎈', 'Ghain - Balloon', 'غ سے غبارہ'),
      LearningItem('🕊️', 'Fay - Dove', 'ف سے فاختہ'),
      LearningItem('🖊️', 'Qaaf - Pen', 'ق سے قلم'),
      LearningItem('📖', 'Kaaf - Book', 'ک سے کتاب'),
      LearningItem('🐄', 'Gaaf - Cow', 'گ سے گائے'),
      LearningItem('🍋', 'Laam - Lemon', 'ل سے لیموں'),
      LearningItem('🐟', 'Meem - Fish', 'م سے مچھلی'),
      LearningItem('🥥', 'Noon - Coconut', 'ن سے ناریل'),
      LearningItem('📄', 'Wao - Page', 'و سے ورق'),
      LearningItem('🐘', 'Hay - Elephant', 'ہ سے ہاتھی'),
      LearningItem('⏰', 'Do Chashmi Hay - Clock', 'گھڑی میں ھ'),
      LearningItem('🎤', 'Hamza - Mic', 'مائیک میں ء'),
      LearningItem('🛺', 'Choti Yay - Rickshaw', 'ی سے یکہ'),
      LearningItem('🍌', 'Bari Yay - Bananas', 'کیلے میں ے'),
    ],
  ),
  LearningCategory(
    emoji: '🔢',
    english: 'Numbers',
    urdu: 'گنتی',
    color: Color(0xFFE0F5E9),
    items: [
      LearningItem('1️⃣', 'One', 'ایک'),
      LearningItem('2️⃣', 'Two', 'دو'),
      LearningItem('3️⃣', 'Three', 'تین'),
      LearningItem('4️⃣', 'Four', 'چار'),
      LearningItem('5️⃣', 'Five', 'پانچ'),
      LearningItem('6️⃣', 'Six', 'چھ'),
      LearningItem('7️⃣', 'Seven', 'سات'),
      LearningItem('8️⃣', 'Eight', 'آٹھ'),
      LearningItem('9️⃣', 'Nine', 'نو'),
      LearningItem('🔟', 'Ten', 'دس'),
    ],
  ),
  LearningCategory(
    emoji: '🎨',
    english: 'Colors & Shapes',
    urdu: 'رنگ اور اشکال',
    color: Color(0xFFFFF0C9),
    items: [
      LearningItem('🔴', 'Red', 'لال'),
      LearningItem('🔵', 'Blue', 'نیلا'),
      LearningItem('🟢', 'Green', 'سبز'),
      LearningItem('🟡', 'Yellow', 'پیلا'),
      LearningItem('⬛', 'Square', 'مربع'),
      LearningItem('🔺', 'Triangle', 'مثلث'),
      LearningItem('⚪', 'Circle', 'دائرہ'),
      LearningItem('⭐', 'Star', 'ستارہ'),
    ],
  ),
  LearningCategory(
    emoji: '🐾',
    english: 'Animals & Birds',
    urdu: 'جانور اور پرندے',
    color: Color(0xFFFCE1EF),
    items: [
      LearningItem('🦁', 'Lion', 'شیر'),
      LearningItem('🐘', 'Elephant', 'ہاتھی'),
      LearningItem('🐱', 'Cat', 'بلی'),
      LearningItem('🐶', 'Dog', 'کتا'),
      LearningItem('🐦', 'Bird', 'پرندہ'),
      LearningItem('🦜', 'Parrot', 'طوطا'),
      LearningItem('🦆', 'Duck', 'بطخ'),
      LearningItem('🐰', 'Rabbit', 'خرگوش'),
    ],
  ),
  LearningCategory(
    emoji: '🍎',
    english: 'Fruits & Vegetables',
    urdu: 'پھل اور سبزیاں',
    color: Color(0xFFE4F2FF),
    items: [
      LearningItem('🍎', 'Apple', 'سیب'),
      LearningItem('🍌', 'Banana', 'کیلا'),
      LearningItem('🍊', 'Orange', 'مالٹا'),
      LearningItem('🍇', 'Grapes', 'انگور'),
      LearningItem('🥕', 'Carrot', 'گاجر'),
      LearningItem('🥔', 'Potato', 'آلو'),
      LearningItem('🍅', 'Tomato', 'ٹماٹر'),
      LearningItem('🥒', 'Cucumber', 'کھیرا'),
    ],
  ),
];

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
                      backgroundColor: Color(0xFFE9DFFF),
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
                              color: Color(0xFF30234D),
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
                      colors: [Color(0xFF7556C9), Color(0xFFAA83E8)],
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
                    color: Color(0xFF30234D),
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
    'Animals & Birds': 'lion',
    'Fruits & Vegetables': 'fruit',
  };
  final name = pictures[category.english];
  if (name == null) {
    return Text(
      category.english == 'Numbers' ? '123' : 'ا ب پ',
      style: const TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: Color(0xFF30234D),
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
    return Material(
      color: category.color,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: Center(child: categoryPicture(category))),
              const SizedBox(height: 6),
              Text(
                category.english,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF30234D),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                category.urdu,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.english),
        backgroundColor: category.color,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
              child: Text(
                category.urdu,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              12,
              10,
              12,
              16 + MediaQuery.of(context).padding.bottom,
            ),
            // The Urdu alphabet starts from the right.
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.74,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = category.items[index];
                  final tile = WordTile(
                    item: item,
                    color: category.color,
                    urduPage: _isUrduPage,
                  );
                  if (!_isUrduPage) return tile;
                  // Mirror the column so that alif is on the right.
                  final mirrored = index.isEven ? index + 1 : index - 1;
                  if (mirrored >= category.items.length) return tile;
                  return WordTile(
                    item: category.items[mirrored],
                    color: category.color,
                    urduPage: true,
                  );
                },
                childCount: category.items.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WordTile extends StatelessWidget {
  final LearningItem item;
  final Color color;
  final bool urduPage;

  const WordTile({
    super.key,
    required this.item,
    required this.color,
    required this.urduPage,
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
        onTap: () => showWordBox(context, item, urduPage),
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
                      Text(
                        item.english,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        item.urdu,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(fontSize: 16),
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

// The emoji in each item is only used to find its pictures.
const pictureNames = <String, String>{
  '🍎': 'apple',
  '⚽': 'ball',
  '🐱': 'cat',
  '🐶': 'dog',
  '🥚': 'egg',
  '🐟': 'fish',
  '🍇': 'grapes',
  '🏠': 'house',
  '🍦': 'icecream',
  '🧃': 'juice',
  '🪁': 'kite',
  '🦁': 'lion',
  '🥭': 'mango',
  '👃': 'nose',
  '🍊': 'orange',
  '🦜': 'parrot',
  '👸': 'queen',
  '🐰': 'rabbit',
  '☀️': 'sun',
  '🌳': 'tree',
  '☂️': 'umbrella',
  '🚐': 'van',
  '⌚': 'watch',
  '🎶': 'xylophone',
  '🐂': 'yak',
  '🦓': 'zebra',
  '🐫': 'camel',
  '🦆': 'duck',
  '⛰️': 'mountain',
  '🦋': 'butterfly',
  '🍅': 'tomato',
  '🍑': 'fruit',
  '✈️': 'airplane',
  '🌙': 'moon',
  '🍮': 'halwa',
  '🚪': 'door',
  '📦': 'box',
  '✨': 'particle',
  '🚂': 'train',
  '🐎': 'horse',
  '🦒': 'giraffe',
  '🌨️': 'hail',
  '🧼': 'soap',
  '👴': 'oldman',
  '🍽️': 'utensils',
  '👓': 'glasses',
  '🎈': 'balloon',
  '🕊️': 'dove',
  '🖊️': 'pen',
  '📖': 'book',
  '🐄': 'cow',
  '🍋': 'lemon',
  '🥥': 'coconut',
  '📄': 'page',
  '🐘': 'elephant',
  '⏰': 'clock',
  '🎤': 'mic',
  '🛺': 'rickshaw',
  '🍌': 'banana',
  '🔴': 'red',
  '🔵': 'blue',
  '🟢': 'green',
  '🟡': 'yellow',
  '⬛': 'square',
  '🔺': 'triangle',
  '⚪': 'circle',
  '⭐': 'star',
  '🐦': 'bird',
  '🥕': 'carrot',
  '🥔': 'potato',
  '🥒': 'cucumber',
};

const numberValues = <String, int>{
  '1️⃣': 1,
  '2️⃣': 2,
  '3️⃣': 3,
  '4️⃣': 4,
  '5️⃣': 5,
  '6️⃣': 6,
  '7️⃣': 7,
  '8️⃣': 8,
  '9️⃣': 9,
  '🔟': 10,
};

// Word -> recording file name (without extension).
const audioFiles = <String, String>{
  'en:A for Apple': 'en_001',
  'ur:A سے Apple - سیب': 'ur_001',
  'en:B for Ball': 'en_002',
  'ur:B سے Ball - گیند': 'ur_002',
  'en:C for Cat': 'en_003',
  'ur:C سے Cat - بلی': 'ur_003',
  'en:D for Dog': 'en_004',
  'ur:D سے Dog - کتا': 'ur_004',
  'en:E for Egg': 'en_005',
  'ur:E سے Egg - انڈا': 'ur_005',
  'en:F for Fish': 'en_006',
  'ur:F سے Fish - مچھلی': 'ur_006',
  'en:G for Grapes': 'en_007',
  'ur:G سے Grapes - انگور': 'ur_007',
  'en:H for House': 'en_008',
  'ur:H سے House - گھر': 'ur_008',
  'en:I for Ice cream': 'en_009',
  'ur:I سے Ice cream - آئس کریم': 'ur_009',
  'en:J for Juice': 'en_010',
  'ur:J سے Juice - جوس': 'ur_010',
  'en:K for Kite': 'en_011',
  'ur:K سے Kite - پتنگ': 'ur_011',
  'en:L for Lion': 'en_012',
  'ur:L سے Lion - شیر': 'ur_012',
  'en:M for Mango': 'en_013',
  'ur:M سے Mango - آم': 'ur_013',
  'en:N for Nose': 'en_014',
  'ur:N سے Nose - ناک': 'ur_014',
  'en:O for Orange': 'en_015',
  'ur:O سے Orange - مالٹا': 'ur_015',
  'en:P for Parrot': 'en_016',
  'ur:P سے Parrot - طوطا': 'ur_016',
  'en:Q for Queen': 'en_017',
  'ur:Q سے Queen - ملکہ': 'ur_017',
  'en:R for Rabbit': 'en_018',
  'ur:R سے Rabbit - خرگوش': 'ur_018',
  'en:S for Sun': 'en_019',
  'ur:S سے Sun - سورج': 'ur_019',
  'en:T for Tree': 'en_020',
  'ur:T سے Tree - درخت': 'ur_020',
  'en:U for Umbrella': 'en_021',
  'ur:U سے Umbrella - چھتری': 'ur_021',
  'en:V for Van': 'en_022',
  'ur:V سے Van - وین': 'ur_022',
  'en:W for Watch': 'en_023',
  'ur:W سے Watch - گھڑی': 'ur_023',
  'en:X for Xylophone': 'en_024',
  'ur:X سے Xylophone - زائلوفون': 'ur_024',
  'en:Y for Yak': 'en_025',
  'ur:Y سے Yak - یاک': 'ur_025',
  'en:Z for Zebra': 'en_026',
  'ur:Z سے Zebra - زیبرا': 'ur_026',
  'ur:ا سے اونٹ': 'ur_027',
  'ur:ب سے بطخ': 'ur_028',
  'ur:پ سے پہاڑ': 'ur_029',
  'ur:ت سے تتلی': 'ur_030',
  'ur:ٹ سے ٹماٹر': 'ur_031',
  'ur:ث سے ثمر': 'ur_032',
  'ur:ج سے جہاز': 'ur_033',
  'ur:چ سے چاند': 'ur_034',
  'ur:ح سے حلوہ': 'ur_035',
  'ur:خ سے خرگوش': 'ur_036',
  'ur:د سے دروازہ': 'ur_037',
  'ur:ڈ سے ڈبہ': 'ur_038',
  'ur:ذ سے ذرہ': 'ur_039',
  'ur:ر سے ریل': 'ur_040',
  'ur:گھوڑا میں ڑ': 'ur_041',
  'ur:ز سے زرافہ': 'ur_042',
  'ur:ژ سے ژالہ': 'ur_043',
  'ur:س سے سیب': 'ur_044',
  'ur:ش سے شیر': 'ur_045',
  'ur:ص سے صابن': 'ur_046',
  'ur:ض سے ضعیف': 'ur_047',
  'ur:ط سے طوطا': 'ur_048',
  'ur:ظ سے ظروف': 'ur_049',
  'ur:ع سے عینک': 'ur_050',
  'ur:غ سے غبارہ': 'ur_051',
  'ur:ف سے فاختہ': 'ur_052',
  'ur:ق سے قلم': 'ur_053',
  'ur:ک سے کتاب': 'ur_054',
  'ur:گ سے گائے': 'ur_055',
  'ur:ل سے لیموں': 'ur_056',
  'ur:م سے مچھلی': 'ur_057',
  'ur:ن سے ناریل': 'ur_058',
  'ur:و سے ورق': 'ur_059',
  'ur:ہ سے ہاتھی': 'ur_060',
  'ur:گھڑی میں ھ': 'ur_061',
  'ur:مائیک میں ء': 'ur_062',
  'ur:ی سے یکہ': 'ur_063',
  'ur:کیلے میں ے': 'ur_064',
  'en:One': 'en_027',
  'ur:ایک': 'ur_065',
  'en:Two': 'en_028',
  'ur:دو': 'ur_066',
  'en:Three': 'en_029',
  'ur:تین': 'ur_067',
  'en:Four': 'en_030',
  'ur:چار': 'ur_068',
  'en:Five': 'en_031',
  'ur:پانچ': 'ur_069',
  'en:Six': 'en_032',
  'ur:چھ': 'ur_070',
  'en:Seven': 'en_033',
  'ur:سات': 'ur_071',
  'en:Eight': 'en_034',
  'ur:آٹھ': 'ur_072',
  'en:Nine': 'en_035',
  'ur:نو': 'ur_073',
  'en:Ten': 'en_036',
  'ur:دس': 'ur_074',
  'en:Red': 'en_037',
  'ur:لال': 'ur_075',
  'en:Blue': 'en_038',
  'ur:نیلا': 'ur_076',
  'en:Green': 'en_039',
  'ur:سبز': 'ur_077',
  'en:Yellow': 'en_040',
  'ur:پیلا': 'ur_078',
  'en:Square': 'en_041',
  'ur:مربع': 'ur_079',
  'en:Triangle': 'en_042',
  'ur:مثلث': 'ur_080',
  'en:Circle': 'en_043',
  'ur:دائرہ': 'ur_081',
  'en:Star': 'en_044',
  'ur:ستارہ': 'ur_082',
  'en:Lion': 'en_045',
  'ur:شیر': 'ur_083',
  'en:Elephant': 'en_046',
  'ur:ہاتھی': 'ur_084',
  'en:Cat': 'en_047',
  'ur:بلی': 'ur_085',
  'en:Dog': 'en_048',
  'ur:کتا': 'ur_086',
  'en:Bird': 'en_049',
  'ur:پرندہ': 'ur_087',
  'en:Parrot': 'en_050',
  'ur:طوطا': 'ur_088',
  'en:Duck': 'en_051',
  'ur:بطخ': 'ur_089',
  'en:Rabbit': 'en_052',
  'ur:خرگوش': 'ur_090',
  'en:Apple': 'en_053',
  'ur:سیب': 'ur_091',
  'en:Banana': 'en_054',
  'ur:کیلا': 'ur_092',
  'en:Orange': 'en_055',
  'ur:مالٹا': 'ur_093',
  'en:Grapes': 'en_056',
  'ur:انگور': 'ur_094',
  'en:Carrot': 'en_057',
  'ur:گاجر': 'ur_095',
  'en:Potato': 'en_058',
  'ur:آلو': 'ur_096',
  'en:Tomato': 'en_059',
  'ur:ٹماٹر': 'ur_097',
  'en:Cucumber': 'en_060',
  'ur:کھیرا': 'ur_098',
};
