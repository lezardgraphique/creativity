import 'package:material_ui/material_ui.dart';

import 'src/pages/editor_page.dart';

void main() {
  runApp(const CreativityApp());
}

class CreativityApp extends StatelessWidget {
  const CreativityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Creativity',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C5CE7)),
        scaffoldBackgroundColor: const Color(0xFFE9EDF3),
      ),
      home: const EditorPage(),
    );
  }
}
