import 'package:material_ui/material_ui.dart';

import 'src/pages/editor_page.dart';
import 'src/theme/neon_theme.dart';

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
      theme: Neon.theme(),
      home: const EditorPage(),
    );
  }
}
