import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../widgets/administration_note.dart';
import '../widgets/registration_result_view.dart';

/// Where a registration the administration sent back lands.
///
/// The notes are the point of the screen, so they sit with the message rather
/// than behind a disclosure, and the only action returns to the form.
class RegistrationRejectedPage extends StatelessWidget {
  const RegistrationRejectedPage({
    required this.administrationNote,
    required this.onEditDetails,
    super.key,
  });

  /// What the reviewer wrote. Absent when the backend sent a rejection with
  /// no note, in which case the block is not drawn rather than drawn empty.
  final String? administrationNote;

  final VoidCallback onEditDetails;

  /// The width the design gives this screen's sentence: narrower than the
  /// content column, so the two lines break where the file breaks them.
  static const double _messageWidth = 283;

  /// What the pinned button occupies, reserved at both ends of the scroll so
  /// centring is unaffected and nothing ends up underneath it.
  static const double _buttonReserve =
      AppDimensions.buttonHeightLarge + AppSpacing.xxxl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = administrationNote;

    return AppScaffold(
      showBackButton: false,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: _buttonReserve),
                child: RegistrationResultView(
                  illustration: RegistrationIllustration.rejected(
                    l10n.registrationRejectedIllustration,
                  ),
                  pillLabel: l10n.registrationRejectedPill,
                  status: AppStatus.error,
                  title: l10n.registrationRejectedTitle,
                  message: l10n.registrationRejectedMessage,
                  messageMaxWidth: _messageWidth,
                  footer: note == null
                      ? null
                      : AdministrationNote(
                          title: l10n.registrationAdminNotesTitle,
                          note: note,
                        ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: AppSpacing.xxxl,
            child: AppButton.filled(
              label: l10n.registrationEditDetails,
              onPressed: onEditDetails,
            ),
          ),
        ],
      ),
    );
  }
}
