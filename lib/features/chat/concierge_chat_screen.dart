import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/user_model.dart';

class ConciergeChatScreen extends ConsumerStatefulWidget {
  const ConciergeChatScreen({super.key});

  @override
  ConsumerState<ConciergeChatScreen> createState() =>
      _ConciergeChatScreenState();
}

class _ConciergeChatScreenState extends ConsumerState<ConciergeChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final user = ref.read(currentUserProvider);
    final isCustomer = user?.role == UserRole.customer;
    ref.read(chatProvider.notifier).sendMessage(
          _controller.text,
          senderName: user?.fullName ?? 'FESHTA User',
          isFromCustomer: isCustomer,
        );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider);
    final user = ref.watch(currentUserProvider);
    final isCustomer = user?.role == UserRole.customer;

    return Scaffold(
      appBar: AppBar(title: const Text('FESHTA Concierge')),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final m = messages[index];
                final isMine = m.isFromCustomer == isCustomer;
                return Align(
                  alignment:
                      isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 290),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:
                          isMine ? AppColors.deepCharcoal : AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: isMine
                          ? null
                          : Border.all(color: AppColors.softBeige),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.senderName,
                          style: AppTypography.bodySmall(
                            color: isMine
                                ? AppColors.champagneGold
                                : AppColors.warmGray,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.text,
                          style: AppTypography.bodyMedium(
                            color:
                                isMine ? AppColors.white : AppColors.charcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.softBeige)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Write a message...',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.deepCharcoal,
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
