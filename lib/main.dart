import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const KidsLearningWorldApp());
}

// Shared text-to-speech engine.
final FlutterTts _tts = FlutterTts();

Future<void> speakWord(String word, String language) async {
  try {
    await _tts.stop();
    await _tts.setLanguage(language);
    await _tts.setSpeechRate(0.42);
    await _tts.setVolume(1.0);
    await _tts.speak(word);
  } catch (e) {
    debugPrint('Text-to-speech error: $e');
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
