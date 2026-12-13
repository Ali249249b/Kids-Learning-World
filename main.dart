import 'package:flutter/material.dart';

void main() => runApp(const KidsLearningWorldApp());

const Color navy = Color(0xFF24345B);
const Color blue = Color(0xFF55B8F2);
const Color yellow = Color(0xFFFFD45C);
const Color pink = Color(0xFFFF8FA3);
const Color green = Color(0xFF76D7B2);
const Color cream = Color(0xFFFFFBF2);

class KidsLearningWorldApp extends StatelessWidget {
  const KidsLearningWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kids Learning World',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      const LearnPage(),
      const QuizPage(),
      const ParentPage(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[selectedTab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        backgroundColor: Colors.white,
        indicatorColor: blue.withValues(alpha: .18),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'Learn'),
          NavigationDestination(icon: Icon(Icons.quiz_rounded), label: 'Quiz'),
          NavigationDestination(icon: Icon(Icons.family_restroom_rounded), label: 'Parents'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hello, Little Star! 🌟',
                      style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: navy)),
                  SizedBox(height: 4),
                  Text('آؤ کھیلیں اور سیکھیں!', style: TextStyle(fontSize: 17, color: navy)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: yellow, shape: BoxShape.circle),
              child: const Icon(Icons.face_rounded, size: 34, color: navy),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF65C5F5), Color(0xFF8BDCC8)]),
            borderRadius: BorderRadius.circular(26),
          ),
          child: const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome to', style: TextStyle(color: navy, fontSize: 16)),
                    Text('Kids Learning\\nWorld!',
                        style: TextStyle(color: navy, fontSize: 27, fontWeight: FontWeight.w900, height: 1.1)),
                    SizedBox(height: 8),
                    Text('Play • Learn • Grow', style: TextStyle(color: navy, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Text('🧸', style: TextStyle(fontSize: 72)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const SectionTitle(title: 'Let’s start learning', subtitle: 'آج کیا سیکھیں گے؟'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.16,
          children: const [
            LearningTile(emoji: '🔤', title: 'ABC & اردو', subtitle: 'Letters', color: Color(0xFFFFDCE3)),
            LearningTile(emoji: '🔢', title: 'Numbers', subtitle: 'گنتی سیکھیں', color: Color(0xFFFFE9B5)),
            LearningTile(emoji: '🐼', title: 'Animals', subtitle: 'جانور پہچانیں', color: Color(0xFFDDF4E8)),
            LearningTile(emoji: '🎨', title: 'Colors', subtitle: 'رنگ سیکھیں', color: Color(0xFFE2E8FF)),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
          child: const Row(
            children: [
              Text('⭐', style: TextStyle(fontSize: 34)),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('You are doing great!', style: TextStyle(fontWeight: FontWeight.w900, color: navy)),
                    Text('ہر روز تھوڑا سیکھیں اور ستارے کمائیں۔', style: TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const SectionTitle({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: navy)),
          Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      );
}

class LearningTile extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  const LearningTile({super.key, required this.emoji, required this.title, required this.subtitle, required this.color});

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonPage(title: title))),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 37)),
                const SizedBox(height: 7),
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: navy)),
                Text(subtitle, style: const TextStyle(color: navy, fontSize: 12)),
              ],
            ),
          ),
        ),
      );
}

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Learning Corner 📚', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: navy)),
          const Text('اپنی پسند کا سبق منتخب کریں۔'),
          const SizedBox(height: 18),
          const LearningTile(emoji: '🍎', title: 'ABC & اردو', subtitle: 'English and Urdu letters', color: Color(0xFFFFDCE3)),
          const SizedBox(height: 12),
          const LearningTile(emoji: '🔢', title: 'Numbers', subtitle: 'Count from 1 to 20', color: Color(0xFFFFE9B5)),
          const SizedBox(height: 12),
          const LearningTile(emoji: '🐶', title: 'Animals', subtitle: 'Meet friendly animals', color: Color(0xFFDDF4E8)),
          const SizedBox(height: 12),
          const LearningTile(emoji: '🌈', title: 'Colors & Shapes', subtitle: 'Learn colors and shapes', color: Color(0xFFE2E8FF)),
        ],
      );
}

class LessonPage extends StatelessWidget {
  final String title;
  const LessonPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final isLetters = title.contains('ABC') || title.contains('اردو');
    final items = isLetters
        ? const [('A', 'Apple', '🍎'), ('B', 'Ball', '⚽'), ('الف', 'انار', '🍎'), ('ب', 'بکری', '🐐')]
        : const [('1', 'One', '☝️'), ('2', 'Two', '✌️'), ('3', 'Three', '🧸'), ('4', 'Four', '🚗')];
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(title: Text(title), backgroundColor: cream),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Tap a card and say it aloud! 👆',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 14),
          ...items.map((item) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                child: Row(
                  children: [
                    Text(item.$3, style: const TextStyle(fontSize: 42)),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.$1, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: navy)),
                        Text(item.$2, style: const TextStyle(fontSize: 18, color: Colors.black54)),
                      ]),
                    ),
                    const Icon(Icons.volume_up_rounded, color: blue, size: 30),
                  ],
                ),
              )),
          const Text('Note: Audio playback will be added in the next build.',
              style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  String? answer;
  bool submitted = false;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Little Quiz 🧠', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: navy)),
          const SizedBox(height: 24),
          const Text('Which one is an apple?', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          ...['🍎 Apple', '🚗 Car', '🐱 Cat'].map((choice) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  tileColor: answer == choice ? const Color(0xFFDDF4E8) : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: Text(choice, style: const TextStyle(fontSize: 20)),
                  trailing: answer == choice ? const Icon(Icons.check_circle, color: green) : null,
                  onTap: () => setState(() { answer = choice; submitted = false; }),
                ),
              )),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: answer == null ? null : () => setState(() => submitted = true),
            child: const Text('Check Answer'),
          ),
          if (submitted)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Text(answer == '🍎 Apple' ? 'Excellent! ⭐ شاباش!' : 'Try again! دوبارہ کوشش کریں۔',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: navy)),
            ),
        ],
      ),
    );
  }
}

class ParentPage extends StatelessWidget {
  const ParentPage({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Parents Corner 👨‍👩‍👧', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: navy)),
            SizedBox(height: 14),
            Text('یہ ایپ بچوں کے لیے ابتدائی تعلیمی نمونہ ہے۔'),
            SizedBox(height: 10),
            Text('• کوئی اشتہار شامل نہیں۔'),
            Text('• بنیادی اسباق آف لائن چلیں گے۔'),
            Text('• بچوں کی ذاتی معلومات محفوظ یا جمع نہیں کی جاتیں۔'),
            SizedBox(height: 18),
            Text('مزید اسباق اگلے ورژن میں شامل کیے جائیں گے۔', style: TextStyle(color: Colors.black54)),
          ],
        ),
      );
}
