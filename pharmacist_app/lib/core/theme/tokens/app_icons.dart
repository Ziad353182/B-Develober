import 'app_icon_data.dart';

/// Every glyph the app uses, named for the role it plays.
///
/// The artwork is Phosphor Icons (Regular), the set the design file draws from,
/// bundled as SVG under `assets/icons/`. No screen names a file: a screen names
/// a role, and this file decides which drawing that role gets. When the design
/// changes a glyph, it changes here and nowhere else.
///
/// Roles are named for what the pharmacist calls the thing — `order`,
/// `prescription`, `warehouse` — not for what the picture looks like. A role
/// whose glyph is shared with another role is marked as such below.
///
/// **Adding an icon:** drop the SVG into `assets/icons/`, declare it in
/// `pubspec.yaml`, and add a constant here. Never reference a path from a
/// screen, and never add a glyph that no role uses — `app_icons_test.dart`
/// fails on both.
abstract final class AppIcons {
  static const String _base = 'assets/icons';

  // Navigation -----------------------------------------------------------
  //
  // The back arrow and carets are directional: they point along the reading
  // direction, so they mirror themselves in Arabic. Do not mirror them again
  // in a widget.

  /// The chevron back used where the design draws a caret (credit-request
  /// form header). The shared mobile header uses [backArrow].
  static const AppIconData back = AppIconData(
    '$_base/caret_left.svg',
    isDirectional: true,
  );

  /// The stem back arrow of the shared mobile header. Directional: it points
  /// left in English and mirrors right in Arabic for the design's RTL rotation.
  static const AppIconData backArrow = AppIconData(
    '$_base/arrow_left.svg',
    isDirectional: true,
  );

  /// Forward. Shares its glyph with [chevronEnd]: the same caret means "onward"
  /// in a header and "opens a detail" at the end of a row.
  static const AppIconData forward = AppIconData(
    '$_base/caret_right.svg',
    isDirectional: true,
  );

  /// The affordance at the trailing edge of a row that opens a detail screen.
  static const AppIconData chevronEnd = AppIconData(
    '$_base/caret_right.svg',
    isDirectional: true,
  );

  /// The home destination of the bottom navigation bar.
  static const AppIconData home = AppIconData('$_base/house.svg');

  /// The cart destination of the bottom navigation bar.
  static const AppIconData cart = AppIconData('$_base/basket.svg');

  static const AppIconData close = AppIconData('$_base/x.svg');
  static const AppIconData menu = AppIconData('$_base/list.svg');

  /// Collapsed and expanded states of a disclosure, and of a select field.
  /// Not directional: a caret that points down points down in both languages.
  static const AppIconData expand = AppIconData('$_base/caret_down.svg');
  static const AppIconData collapse = AppIconData('$_base/caret_up.svg');

  // Actions ----------------------------------------------------------------

  static const AppIconData search = AppIconData('$_base/magnifying_glass.svg');
  static const AppIconData filter = AppIconData('$_base/faders.svg');
  static const AppIconData sort = AppIconData('$_base/arrows_down_up.svg');
  static const AppIconData add = AppIconData('$_base/plus.svg');
  static const AppIconData remove = AppIconData('$_base/minus.svg');
  static const AppIconData edit = AppIconData('$_base/pencil.svg');
  static const AppIconData delete = AppIconData('$_base/trash.svg');
  static const AppIconData refresh = AppIconData('$_base/arrows_clockwise.svg');
  static const AppIconData share = AppIconData('$_base/share_network.svg');
  static const AppIconData more = AppIconData('$_base/dots_three_vertical.svg');
  static const AppIconData call = AppIconData('$_base/phone.svg');
  static const AppIconData copy = AppIconData('$_base/copy_simple.svg');
  static const AppIconData send = AppIconData('$_base/paper_plane_tilt.svg');

  /// Clears the contents of a field. A filled glyph, so it reads as a control
  /// rather than as a decoration beside the text.
  static const AppIconData clear = AppIconData('$_base/x_circle.svg');

  /// A completed step or a selected row. [success] is the status glyph; this is
  /// the bare mark.
  static const AppIconData check = AppIconData('$_base/check.svg');

  // Status and feedback -----------------------------------------------------

  static const AppIconData success = AppIconData('$_base/check_circle.svg');

  /// The scalloped seal with a check on a completed chosen-order timeline
  /// step. Distinct from the circular [success] status glyph.
  static const AppIconData sealCheck = AppIconData('$_base/seal_check.svg');

  static const AppIconData warning = AppIconData('$_base/warning.svg');
  static const AppIconData error = AppIconData('$_base/warning_circle.svg');
  static const AppIconData info = AppIconData('$_base/info.svg');

  /// Shown by the offline state, which is a failure the pharmacist can fix.
  static const AppIconData offline = AppIconData('$_base/wifi_slash.svg');

  /// Shown by an empty list, which is not a failure and must not look like one.
  static const AppIconData empty = AppIconData('$_base/cube.svg');

  /// Nothing matched a search. Distinct from [empty]: there *is* data, the
  /// query just found none of it, so the wording and the glyph differ.
  static const AppIconData notFound = AppIconData(
    '$_base/magnifying_glass.svg',
  );

  /// A permission the pharmacist has refused. Not an error: it is a choice they
  /// can revisit, and the screen says how.
  static const AppIconData permissionDenied = AppIconData(
    '$_base/lock_key.svg',
  );

  // Domain ------------------------------------------------------------------

  static const AppIconData order = AppIconData('$_base/receipt.svg');
  static const AppIconData warehouse = AppIconData('$_base/warehouse.svg');
  static const AppIconData factory = AppIconData('$_base/factory.svg');
  static const AppIconData pharmacy = AppIconData('$_base/storefront.svg');

  /// Medicine, drawn as a pill.
  static const AppIconData medicine = AppIconData('$_base/pill.svg');

  /// The rod of Asclepius — the mark the design uses for anything
  /// pharmaceutical.
  static const AppIconData asclepius = AppIconData('$_base/asclepius.svg');

  /// A prescription document. Shares its glyph with [fileText].
  static const AppIconData prescription = AppIconData('$_base/file_text.svg');
  static const AppIconData fileText = AppIconData('$_base/file_text.svg');

  /// A patient or order note, as the design draws the notes headings.
  static const AppIconData notes = AppIconData('$_base/note.svg');

  static const AppIconData offer = AppIconData('$_base/tag.svg');
  static const AppIconData package = AppIconData('$_base/package.svg');
  static const AppIconData location = AppIconData('$_base/map_pin.svg');
  static const AppIconData notification = AppIconData('$_base/bell.svg');
  static const AppIconData profile = AppIconData('$_base/user.svg');
  static const AppIconData users = AppIconData('$_base/users.svg');
  static const AppIconData settings = AppIconData('$_base/gear.svg');
  static const AppIconData logout = AppIconData('$_base/sign_out.svg');
  static const AppIconData language = AppIconData('$_base/translate.svg');
  static const AppIconData clock = AppIconData('$_base/clock.svg');
  static const AppIconData checklist = AppIconData('$_base/list_checks.svg');
  static const AppIconData chat = AppIconData('$_base/chat_circle_text.svg');
  static const AppIconData support = AppIconData('$_base/headset.svg');
  static const AppIconData assistant = AppIconData('$_base/robot.svg');

  /// Terms, policies and anything legal.
  static const AppIconData legal = AppIconData('$_base/scales.svg');

  /// Privacy and data protection.
  static const AppIconData privacy = AppIconData('$_base/shield_check.svg');

  // Input --------------------------------------------------------------------

  static const AppIconData camera = AppIconData('$_base/camera.svg');
  static const AppIconData gallery = AppIconData('$_base/image.svg');
  static const AppIconData microphone = AppIconData('$_base/microphone.svg');
  static const AppIconData calendar = AppIconData('$_base/calendar_blank.svg');

  /// Reveal and hide the contents of a password field.
  static const AppIconData passwordShow = AppIconData('$_base/eye.svg');
  static const AppIconData passwordHide = AppIconData('$_base/eye_slash.svg');

  /// Every role above, for the test that checks each one's file exists and that
  /// no bundled glyph is unused. Keep it in step when adding a role.
  static const List<AppIconData> all = <AppIconData>[
    back,
    backArrow,
    forward,
    chevronEnd,
    home,
    cart,
    close,
    menu,
    expand,
    collapse,
    search,
    filter,
    sort,
    add,
    remove,
    edit,
    delete,
    refresh,
    share,
    more,
    call,
    copy,
    send,
    clear,
    check,
    success,
    sealCheck,
    warning,
    error,
    info,
    offline,
    empty,
    notFound,
    permissionDenied,
    order,
    warehouse,
    factory,
    pharmacy,
    medicine,
    asclepius,
    prescription,
    fileText,
    notes,
    offer,
    package,
    location,
    notification,
    profile,
    users,
    settings,
    logout,
    language,
    clock,
    checklist,
    chat,
    support,
    assistant,
    legal,
    privacy,
    camera,
    gallery,
    microphone,
    calendar,
    passwordShow,
    passwordHide,
  ];
}
