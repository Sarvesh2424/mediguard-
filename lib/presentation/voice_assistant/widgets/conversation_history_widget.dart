import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ConversationMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? audioPath;
  final bool isPlaying;
  final MessageType type;

  ConversationMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.audioPath,
    this.isPlaying = false,
    this.type = MessageType.normal,
  });

  ConversationMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    String? audioPath,
    bool? isPlaying,
    MessageType? type,
  }) {
    return ConversationMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      audioPath: audioPath ?? this.audioPath,
      isPlaying: isPlaying ?? this.isPlaying,
      type: type ?? this.type,
    );
  }
}

enum MessageType { normal, warning, critical, success }

class ConversationHistoryWidget extends StatelessWidget {
  final List<ConversationMessage> messages;
  final Function(String messageId)? onPlayAudio;
  final Function(String messageId)? onStopAudio;
  final ScrollController? scrollController;

  const ConversationHistoryWidget({
    super.key,
    required this.messages,
    this.onPlayAudio,
    this.onStopAudio,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return _buildEmptyState(context);
    }

    return Container(
      height: 40.h,
      child: ListView.separated(
        controller: scrollController,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        itemCount: messages.length,
        separatorBuilder: (context, index) => SizedBox(height: 2.h),
        itemBuilder: (context, index) {
          final message = messages[index];
          return _buildMessageBubble(context, message);
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      height: 40.h,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'chat_bubble_outline',
              size: 48,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 2.h),
            Text(
              'Start a conversation',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Ask about drug interactions, dosages,\nor medication reminders',
              textAlign: TextAlign.center,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
      BuildContext context, ConversationMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: 75.w),
        margin: EdgeInsets.only(
          left: message.isUser ? 15.w : 0,
          right: message.isUser ? 0 : 15.w,
        ),
        child: Column(
          crossAxisAlignment: message.isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: _getBubbleColor(context, message),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(message.isUser ? 16 : 4),
                  bottomRight: Radius.circular(message.isUser ? 4 : 16),
                ),
                border: message.type == MessageType.critical
                    ? Border.all(
                        color: AppTheme.lightTheme.colorScheme.error,
                        width: 2,
                      )
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.type != MessageType.normal)
                    _buildMessageTypeIndicator(context, message.type),
                  Text(
                    message.text,
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: _getTextColor(context, message),
                    ),
                  ),
                  if (message.audioPath != null && !message.isUser)
                    _buildAudioControls(context, message),
                ],
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              _formatTimestamp(message.timestamp),
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageTypeIndicator(BuildContext context, MessageType type) {
    IconData icon;
    Color color;
    String label;

    switch (type) {
      case MessageType.warning:
        icon = Icons.warning_amber;
        color = AppTheme.lightTheme.colorScheme.tertiary;
        label = 'Warning';
        break;
      case MessageType.critical:
        icon = Icons.error;
        color = AppTheme.lightTheme.colorScheme.error;
        label = 'Critical';
        break;
      case MessageType.success:
        icon = Icons.check_circle;
        color = AppTheme.lightTheme.colorScheme.secondary;
        label = 'Success';
        break;
      default:
        return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: icon.codePoint.toString(),
            size: 16,
            color: color,
          ),
          SizedBox(width: 1.w),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioControls(
      BuildContext context, ConversationMessage message) {
    return Padding(
      padding: EdgeInsets.only(top: 1.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              if (message.isPlaying) {
                onStopAudio?.call(message.id);
              } else {
                onPlayAudio?.call(message.id);
              }
            },
            child: Container(
              padding: EdgeInsets.all(1.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: CustomIconWidget(
                iconName: message.isPlaying ? 'stop' : 'play_arrow',
                size: 16,
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            'Listen',
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Color _getBubbleColor(BuildContext context, ConversationMessage message) {
    if (message.isUser) {
      return AppTheme.lightTheme.colorScheme.primary;
    }

    switch (message.type) {
      case MessageType.warning:
        return AppTheme.lightTheme.colorScheme.tertiaryContainer;
      case MessageType.critical:
        return AppTheme.lightTheme.colorScheme.errorContainer;
      case MessageType.success:
        return AppTheme.lightTheme.colorScheme.secondaryContainer;
      default:
        return AppTheme.lightTheme.colorScheme.surfaceContainerHighest;
    }
  }

  Color _getTextColor(BuildContext context, ConversationMessage message) {
    if (message.isUser) {
      return AppTheme.lightTheme.colorScheme.onPrimary;
    }

    switch (message.type) {
      case MessageType.warning:
        return AppTheme.lightTheme.colorScheme.onTertiaryContainer;
      case MessageType.critical:
        return AppTheme.lightTheme.colorScheme.onErrorContainer;
      case MessageType.success:
        return AppTheme.lightTheme.colorScheme.onSecondaryContainer;
      default:
        return AppTheme.lightTheme.colorScheme.onSurface;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}
