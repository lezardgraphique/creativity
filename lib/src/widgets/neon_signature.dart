import 'package:material_ui/material_ui.dart';

import '../theme/neon_theme.dart';

/// Signature commune aux applications LZG.
class NeonSignature extends StatelessWidget {
  const NeonSignature({super.key});

  static const String label = 'Fait avec ❤️, bienveillance & un brin de néon';

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(color: Neon.muted, fontSize: 12),
      ),
    );
  }
}
