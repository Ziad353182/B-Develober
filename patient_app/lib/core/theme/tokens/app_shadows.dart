import 'package:material_ui/material_ui.dart';

/// The elevation the design uses.
///
/// There is exactly one shadow in the file, and it is deliberately faint: the
/// page background is warm and cards are white, so separation comes mostly
/// from the fill. Adding a second shadow would make two cards look like two
/// different components.
abstract final class AppShadows {
  /// Shadow of a card, sheet or anything else lifted off the page.
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(
      // #1E1B18 at 6 per cent.
      color: Color(0x0F1E1B18),
      offset: Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  /// No shadow. Named so a widget can state that flatness is intended.
  static const List<BoxShadow> none = <BoxShadow>[];
}
