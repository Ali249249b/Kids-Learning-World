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

// Speaks the word and shows it large in a pop-up.
void showBigWord(
  BuildContext context,
  String emoji,
  String word,
  String language,
) {
  speakWord(word, language);
  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.white,
      child: InkWell(
        onTap: () => Navigator.pop(dialogContext),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 120)),
              const SizedBox(height: 16),
              Text(
                word,
                textAlign: TextAlign.center,
                textDirection:
                    language == 'ur-PK' ? TextDirection.rtl : TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF30234D),
                ),
              ),
              const SizedBox(height: 12),
              IconButton(
                iconSize: 44,
                onPressed: () => speakWord(word, language),
                icon: const Icon(Icons.volume_up),
              ),
              const Text(
                'Tap to close | بند کرنے کے لیے دبائیں',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    ),
  );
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
              Text(
                category.emoji,
                style: const TextStyle(fontSize: 34),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 9),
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
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          Text(
            category.urdu,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          ...category.items.map(
            (item) => Card(
              elevation: 0,
              color: category.color.withOpacity(0.65),
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => showBigWord(
                        context,
                        item.emoji,
                        _isUrduPage ? item.urdu : item.english,
                        _isUrduPage ? 'ur-PK' : 'en-US',
                      ),
                      child: Text(
                        item.emoji,
                        style: const TextStyle(fontSize: 42),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () => showBigWord(
                              context,
                              item.emoji,
                              item.english,
                              'en-US',
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Text(
                                item.english,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => showBigWord(
                              context,
                              item.emoji,
                              item.urdu,
                              'ur-PK',
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Text(
                                item.urdu,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(fontSize: 17),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Play pronunciation',
                      onPressed: () => speakWord(
                        _isUrduPage ? item.urdu : item.english,
                        _isUrduPage ? 'ur-PK' : 'en-US',
                      ),
                      icon: const Icon(Icons.volume_up),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
