import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/failure_message_resolver.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/patient_request.dart';
import '../cubits/chosen_order/chosen_order_cubit.dart';
import 'chosen_order_chat_bubble.dart';

/// Screen 07: the patient chat thread inside a bottom sheet. Patient bubbles
/// sit at the start edge in white; the pharmacy's own sit at the end edge in
/// the brand colour. A blank message never enables the send button.
class ChosenOrderChatSheet extends StatefulWidget {
  const ChosenOrderChatSheet({super.key});

  @override
  State<ChosenOrderChatSheet> createState() => ChosenOrderChatSheetState();
}

class ChosenOrderChatSheetState extends State<ChosenOrderChatSheet> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _sending = false;
  int _builtMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _canSend => _controller.text.trim().isNotEmpty;

  static Failure? _actionFailureOf(ChosenOrderState state) => switch (state) {
    ChosenOrderLoaded(:final actionFailure) => actionFailure,
    _ => null,
  };

  Future<void> _send() async {
    final body = _controller.text;
    if (body.trim().isEmpty || _sending) {
      return;
    }
    setState(() => _sending = true);
    final sent = await context.read<ChosenOrderCubit>().sendMessage(body);
    if (!mounted) {
      return;
    }
    setState(() => _sending = false);
    // Only a sent message clears the input; a failed one stays put for a retry.
    if (sent) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    // The design height, capped by what the sheet frame leaves after its
    // header, padding and the keyboard inset: a fixed 440 puts the input
    // below the sheet viewport in landscape and with the keyboard open.
    final available =
        MediaQuery.sizeOf(context).height * AppBottomSheet.maxHeightFactor -
        context.keyboardInset -
        150;
    final sheetHeight = available < 120
        ? 120.0
        : available > 440
        ? 440.0
        : available;

    return SizedBox(
      height: sheetHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.chatToday,
            textAlign: TextAlign.center,
            style: AppTypography.captionSmall.copyWith(color: colors.textGrey),
          ),
          const SizedBox(height: AppSpacing.xl),
          Expanded(
            child: BlocBuilder<ChosenOrderCubit, ChosenOrderState>(
              builder: (context, state) {
                final messages = switch (state) {
                  ChosenOrderLoaded(:final messages) => messages,
                  _ => const <ChatMessage>[],
                };
                // A new message (or the thread first arriving) lands at the
                // end: the latest message is the one being answered.
                if (messages.length != _builtMessageCount) {
                  _builtMessageCount = messages.length;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(
                        _scrollController.position.maxScrollExtent,
                      );
                    }
                  });
                }
                return ListView.builder(
                  controller: _scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ChosenOrderChatBubble(message: messages[index]),
                  ),
                );
              },
            ),
          ),
          // A failed send says so here, where the typed text still sits,
          // instead of vanishing with the message.
          BlocBuilder<ChosenOrderCubit, ChosenOrderState>(
            buildWhen: (previous, current) =>
                _actionFailureOf(previous) != _actionFailureOf(current),
            builder: (context, state) {
              final failure = _actionFailureOf(state);
              if (failure == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  const FailureMessageResolver().resolve(failure, l10n),
                  style: AppTypography.labelRegular.copyWith(
                    color: colors.error.foreground,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !_sending,
                  onSubmitted: (_) {
                    if (_canSend && !_sending) {
                      _send();
                    }
                  },
                  decoration: InputDecoration(
                    hintText: l10n.chatInputHint,
                    filled: true,
                    fillColor: colors.surfaceApp,
                    // 24 pt line + 2×9 padding = the design's 42 field.
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 9,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.pill,
                      borderSide: BorderSide(color: colors.borderDefault),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.pill,
                      borderSide: BorderSide(color: colors.borderDefault),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.pill,
                      borderSide: BorderSide(color: colors.borderBrand),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppIconButton(
                key: const Key('chatSendButton'),
                icon: AppIcons.send,
                tooltip: l10n.chatSendTooltip,
                tileSize: AppDimensions.buttonHeightMedium,
                backgroundColor: colors.actionPrimary,
                iconColor: colors.textOnDark,
                onPressed: _canSend && !_sending ? _send : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
