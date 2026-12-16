import 'package:flutter/material.dart';
import 'package:lueur/core/injection/injection.dart';
import 'package:lueur/core/voice/voice_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lueur/core/constants/app_spacing.dart';
import 'package:lueur/core/styling/app_assets.dart';
import 'package:lueur/features/chat/presentation/widgets/chat_bubble.dart';

/// One row in the chat transcript: Luna's avatar (first message of a group
/// only), the message bubble, and optional bookmark/report buttons.
class ChatMessageBubbleRow extends StatelessWidget {
  const ChatMessageBubbleRow({
    super.key,
    required this.content,
    required this.isUser,
    required this.isFirst,
    required this.isPreviousSameRole,
    this.onBookmark,
    this.onReport,
  });

  final String content;
  final bool isUser;
  final bool isFirst;
  final bool isPreviousSameRole;
  final VoidCallback? onBookmark;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: isPreviousSameRole ? 4.h : 12.h,
        top: isFirst ? 4.h : 0,
      ),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser)
            !isPreviousSameRole
                ? Container(
                    width: 28.w,
                    height: 28.h,
                    margin: EdgeInsets.only(
                      right: AppSpacing.spaceSm,
                      bottom: 2.h,
                    ),
                    padding: EdgeInsets.all(3.r),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      AppAssets.lunaCharacter,
                      fit: BoxFit.contain,
                    ),
                  )
                : SizedBox(width: 36.w),
          Flexible(child: ChatBubble(content: content, isUser: isUser)),
          if (!isUser)
            IconButton(
              tooltip: 'Escuchar a Luna',
              onPressed: () => sl<VoiceService>().speak(content),
              icon: Icon(
                Icons.volume_up_rounded,
                size: 18.sp,
                color: cs.primary.withValues(alpha: 0.6),
              ),
              padding: EdgeInsets.only(left: 4.w),
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
            ),
          if (onBookmark != null)
            IconButton(
              onPressed: onBookmark,
              icon: Icon(
                Icons.bookmark_border_rounded,
                size: 18.sp,
                color: cs.primary.withValues(alpha: 0.6),
              ),
              padding: EdgeInsets.only(left: 4.w),
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
            ),
          if (onReport != null)
            IconButton(
              onPressed: onReport,
              icon: Icon(
                Icons.flag_outlined,
                size: 18.sp,
                color: cs.primary.withValues(alpha: 0.6),
              ),
              padding: EdgeInsets.only(left: 4.w),
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
