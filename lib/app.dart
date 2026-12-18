import 'package:flutter/material.dart';

import 'app_info.dart';
import 'screens/home_page.dart';
import 'theme/app_theme.dart';

class KidsLearningWorldApp extends StatelessWidget {
  const KidsLearningWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppInfo.name,
      theme: buildAppTheme(),
      home: const HomePage(),
    );
  }
}
