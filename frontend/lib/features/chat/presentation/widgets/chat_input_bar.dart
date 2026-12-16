import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lueur/core/constants/app_limits.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/voice/voice_service.dart';
import 'package:lueur/core/styling/app_colors.dart';
import 'package:lueur/core/styling/theme_extensions.dart';
import 'package:lueur/core/styling/theme_text_styles.dart';
import 'package:lueur/core/widgets/bouncy_tap.dart';
import 'package:lueur/l10n/app_localizations.dart';

const int _counterThreshold = 900;

/// Bottom text field + send button for composing a chat message.
class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final extra = context.extra;
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
      decoration: BoxDecoration(
        color: extra.cardBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: (extra.shadowColor ?? AppColors.overlayBlack)
                .withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: 4,
              minLines: 1,
              maxLength: AppLimits.chatMessageMaxLength,
              // The counter only matters close to the limit; showing it
              // all the time would clutter a casual chat bar.
              buildCounter: (
                context, {
                required currentLength,
                required isFocused,
                required maxLength,
              }) =>
                  currentLength >= _counterThreshold
                      ? Text('$currentLength/$maxLength')
                      : null,
              textInputAction: TextInputAction.newline,
              style: ThemeTextStyles.bodyMedium(context).copyWith(
                color: extra.primaryTextColor,
              ),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.chatInputHint,
                hintStyle: ThemeTextStyles.bodySmall(context).copyWith(
                  color: extra.secondaryTextColor,
                ),
                filled: true,
                fillColor: Theme.of(context).scaffoldBackgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.r),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.horizontalPaddingMd,
                  vertical: AppSpacing.verticalPaddingSm,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          _MicButton(controller: controller),
          SizedBox(width: 8.w),
          BouncyTap(
            onTap: isLoading ? null : onSend,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46.w,
              height: 46.h,
              decoration: BoxDecoration(
                color: isLoading
                    ? AppColors.primaryButtonFill.withValues(alpha: 0.4)
                    : AppColors.primaryButtonFill,
                shape: BoxShape.circle,
                boxShadow: isLoading
                    ? []
                    : [
                        BoxShadow(
                          color: cs.primary.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: Icon(
                Icons.send_rounded,
                color: AppColors.whiteTextColor,
                size: 20.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Micrófono: el texto se escribe mientras hablas y puedes corregirlo antes de enviar.
class _MicButton extends StatefulWidget {
  const _MicButton({required this.controller});

  final TextEditingController controller;

  @override
  State<_MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<_MicButton> {
  // Se resuelve solo al usarlo, para no exigir el servicio al construir el widget.
  VoiceService get _voice => sl<VoiceService>();
  bool _listening = false;

  Future<void> _toggle() async {
    if (_listening) {
      await _voice.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final before = widget.controller.text.trim();
    final ok = await _voice.listen((text, isFinal) {
      final joined = before.isEmpty ? text : '$before $text';
      widget.controller.value = TextEditingValue(
        text: joined,
        selection: TextSelection.collapsed(offset: joined.length),
      );
      if (isFinal && mounted) setState(() => _listening = false);
    });
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Tu teléfono no permite dictar ahora. Revisa el permiso del micrófono.')),
      );
      return;
    }
    setState(() => _listening = true);
  }

  @override
  void dispose() {
    if (_listening) _voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extra = context.extra;
    return Tooltip(
      message: _listening ? 'Terminar de dictar' : 'Hablarle a Luna',
      child: BouncyTap(
        onTap: _toggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 46.w,
          height: 46.h,
          decoration: BoxDecoration(
            color: _listening
                ? const Color(0xFFE5533D)
                : Theme.of(context).scaffoldBackgroundColor,
            shape: BoxShape.circle,
            border: Border.all(
                color: _listening
                    ? const Color(0xFFE5533D)
                    : (extra.borderColor ?? Colors.transparent)),
          ),
          child: Icon(
            _listening ? Icons.stop_rounded : Icons.mic_rounded,
            color: _listening
                ? AppColors.whiteTextColor
                : AppColors.primaryButtonFill,
            size: 22.sp,
          ),
        ),
      ),
    );
  }
}
