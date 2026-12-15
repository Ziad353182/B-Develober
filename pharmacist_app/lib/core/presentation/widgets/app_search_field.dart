import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'media/app_icon.dart';

/// A search field that waits for the typing to stop.
///
/// [onSearch] fires once [debounce] has passed since the last keystroke, not on
/// every letter. Searching a medicine catalogue per character turns one search
/// into a dozen requests, each one superseded before it returns, and on a
/// pharmacy's connection the answers arrive out of order.
///
/// The widget owns its timer and cancels it in `dispose`, so a field left while
/// a search is pending does not fire into a disposed tree.
///
/// It also **disposes the controller only if it created one**. A caller that
/// passes its own controller keeps ownership: disposing a controller a parent
/// still holds is a use-after-free that surfaces as a crash two screens later.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.onSearch,
    this.controller,
    this.hint,
    this.initialValue,
    this.debounce = AppDurations.searchDebounce,
    this.autofocus = false,
    this.enabled = true,
    this.onSubmitted,
    super.key,
  });

  /// Called with the trimmed query once typing has stopped. Called with an
  /// empty string when the field is cleared, so the caller can restore the
  /// unfiltered list.
  final ValueChanged<String> onSearch;

  /// Optional, and owned by the caller when supplied.
  final TextEditingController? controller;

  final String? hint;
  final String? initialValue;
  final Duration debounce;
  final bool autofocus;
  final bool enabled;

  /// Fired on the keyboard's search key, bypassing the debounce: the user has
  /// said they are finished typing.
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller;

  /// True when this state created the controller and must dispose it.
  late final bool _ownsController;

  Timer? _debounceTimer;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? TextEditingController(text: widget.initialValue);
    _hasText = _controller.text.isNotEmpty;
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value) {
    final hasText = value.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }

    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      widget.debounce,
      () => widget.onSearch(value.trim()),
    );
  }

  void _clear() {
    _debounceTimer?.cancel();
    _controller.clear();
    setState(() => _hasText = false);
    // Immediate, not debounced: clearing is a decision, not typing.
    widget.onSearch('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return SizedBox(
      height: AppDimensions.searchFieldHeight,
      child: TextField(
        controller: _controller,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        onChanged: _onChanged,
        onSubmitted: (value) {
          _debounceTimer?.cancel();
          (widget.onSubmitted ?? widget.onSearch)(value.trim());
        },
        textInputAction: TextInputAction.search,
        style: AppTypography.labelRegular.copyWith(color: colors.textPrimary),
        decoration: InputDecoration(
          hintText: widget.hint ?? l10n.actionSearch,
          fillColor: widget.enabled ? colors.surfaceWhite : colors.surfaceGrey,
          filled: true,
          prefixIcon: AppIcon(
            AppIcons.search,
            size: AppDimensions.iconSm,
            color: colors.textGrey,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: AppDimensions.iconMd + AppSpacing.md,
            minHeight: AppDimensions.iconMd,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (_hasText)
                IconButton(
                  icon: const AppIcon(
                    AppIcons.clear,
                    size: AppDimensions.iconSm,
                  ),
                  color: colors.textGrey,
                  tooltip: l10n.actionClear,
                  onPressed: _clear,
                ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: AppDimensions.buttonHeightSmall,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: AppIcon(
                          AppIcons.microphone,
                          size: AppDimensions.iconSm,
                          color: AppColors.iconAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: AppDimensions.minTapTarget,
            minHeight: AppDimensions.minTapTarget,
          ),
          border: const OutlineInputBorder(
            borderRadius: AppRadius.allFull,
            borderSide: AppBorders.side,
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: AppRadius.allFull,
            borderSide: AppBorders.side,
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: AppRadius.allFull,
            borderSide: AppBorders.sideBrandHairline,
          ),
          disabledBorder: const OutlineInputBorder(
            borderRadius: AppRadius.allFull,
            borderSide: AppBorders.side,
          ),
          errorBorder: const OutlineInputBorder(
            borderRadius: AppRadius.allFull,
            borderSide: AppBorders.sideError,
          ),
          focusedErrorBorder: const OutlineInputBorder(
            borderRadius: AppRadius.allFull,
            borderSide: AppBorders.sideError,
          ),
        ),
      ),
    );
  }
}
