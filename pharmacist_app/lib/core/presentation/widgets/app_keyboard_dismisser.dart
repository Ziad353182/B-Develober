import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';

/// Closes the keyboard when the user taps a part of the screen that is not a
/// control.
///
/// A form whose keyboard can only be closed by submitting it, or by dragging
/// the list, is a form that feels stuck — and on a short screen the keyboard
/// hides the very thing the pharmacist is trying to read. Tapping the
/// background is what every user already tries.
///
/// It sits **above** the content rather than under it, and only claims a tap
/// no descendant wanted: fields, buttons and links are hit first and handle
/// their own taps, so nothing is swallowed.
class AppKeyboardDismisser extends StatelessWidget {
  const AppKeyboardDismisser({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    // Opaque so the empty background is hit-testable at all; a translucent
    // detector over a plain background receives nothing.
    behavior: HitTestBehavior.opaque,
    onTap: context.dismissKeyboard,
    // Not a control, and announcing it as one would put a meaningless
    // "button" between every real control in the screen reader's order.
    excludeFromSemantics: true,
    child: child,
  );
}
