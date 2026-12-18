import 'package:flutter/material.dart';

import '../models/learning_item.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import 'app_dialog.dart';
import 'word_picture.dart';

/// Asks "where is ...?" and the child taps one of three pictures.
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
  await showPopDialog<void>(
    context,
    (_) => QuizBox(answer: answer, choices: choices),
  );
  await stopAudio();
}

class QuizBox extends StatefulWidget {
  const QuizBox({super.key, required this.answer, required this.choices});

  final LearningItem answer;
  final List<LearningItem> choices;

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

  Future<bool> ask() => playSequence([
        ...wordParts(widget.answer),
        const SpeechPart('کہاں ہے', kUrdu),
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
    return AppDialog(
      children: [
        Text(
          '$urduName کہاں ہے؟',
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: AppColors.word,
          ),
        ),
        if (widget.answer.english.isNotEmpty)
          Text(
            'Where is $englishName?',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.word,
            ),
          ),
        IconButton(
          iconSize: 40,
          tooltip: 'Listen again',
          onPressed: ask,
          icon: const Icon(Icons.volume_up),
        ),
        Row(
          children: [
            for (final item in widget.choices)
              Expanded(child: _choice(item)),
          ],
        ),
      ],
    );
  }

  Widget _choice(LearningItem item) {
    final isWrong = wrong.contains(item);
    final isRight = solved && item == widget.answer;
    return GestureDetector(
      onTap: () => choose(item),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AspectRatio(
          aspectRatio: 0.85,
          child: AnimatedScale(
            scale: isRight ? 1.08 : 1,
            duration: AppStyle.medium,
            curve: Curves.easeOutBack,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedOpacity(
                  opacity: isWrong ? 0.3 : 1,
                  duration: AppStyle.medium,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        width: 3,
                        color: isRight ? AppColors.success : Colors.transparent,
                      ),
                    ),
                    child: WordPicture(item: item),
                  ),
                ),
                if (isWrong)
                  const _PopIcon(
                    icon: Icons.close,
                    size: 56,
                    color: AppColors.error,
                  ),
                if (isRight)
                  const _PopIcon(
                    icon: Icons.check_circle,
                    size: 64,
                    color: AppColors.success,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An icon that pops in with a little bounce.
class _PopIcon extends StatelessWidget {
  const _PopIcon({
    required this.icon,
    required this.size,
    required this.color,
  });

  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppStyle.slow,
        curve: Curves.elasticOut,
        builder: (context, value, child) =>
            Transform.scale(scale: value, child: child),
        child: Icon(icon, size: size, color: color),
      ),
    );
  }
}
