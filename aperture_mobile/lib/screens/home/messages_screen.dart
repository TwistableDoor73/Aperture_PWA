import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/direct_message_model.dart';
import '../../providers/message_provider.dart';
import '../../utils/media_url.dart';
import 'message_conversation_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen>
    with WidgetsBindingObserver {
  Timer? _refreshTimer;
  bool _appResumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startRefresh();
      }
    });
  }

  @override
  void didUpdateWidget(covariant MessagesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _stopRefresh();
      if (widget.isActive) {
        _startRefresh();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    if (_appResumed && widget.isActive) {
      _startRefresh();
    } else {
      _stopRefresh();
    }
  }

  void _startRefresh() {
    _stopRefresh();
    if (!widget.isActive || !_appResumed) {
      return;
    }

    context.read<MessageProvider>().loadInbox();
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && widget.isActive) {
        context.read<MessageProvider>().loadInbox();
      }
    });
  }

  void _stopRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopRefresh();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MessageProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mensajes'),
        actions: [
          IconButton(
            tooltip: 'Actualizar mensajes',
            onPressed: provider.inboxLoading ? null : provider.loadInbox,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: provider.inboxLoading && provider.inbox.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.inboxError != null && provider.inbox.isEmpty
          ? _InboxError(
              message: provider.inboxError!,
              onRetry: provider.loadInbox,
            )
          : provider.inbox.isEmpty
          ? const _EmptyInbox()
          : RefreshIndicator(
              onRefresh: provider.loadInbox,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 86),
                itemCount: provider.inbox.length,
                separatorBuilder: (context, index) => const Divider(
                  height: 1,
                  indent: 76,
                  color: Color(0xFF222B33),
                ),
                itemBuilder: (context, index) {
                  final item = provider.inbox[index];
                  return _InboxTile(
                    item: item,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            MessageConversationScreen(user: item.user),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  const _InboxTile({required this.item, required this.onTap});

  final MessageInboxItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = item.user.avatar?.isNotEmpty == true;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      onTap: onTap,
      leading: CircleAvatar(
        radius: 27,
        backgroundColor: AppTheme.surfaceSoft,
        backgroundImage: hasAvatar
            ? NetworkImage(mediaUrl(item.user.avatar))
            : null,
        child: hasAvatar ? null : Text(_initial(item.user.name)),
      ),
      title: Text(
        item.user.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          item.lastMessage.body,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: item.unreadCount > 0
                ? AppTheme.textPrimary
                : AppTheme.textSecondary,
            fontWeight: item.unreadCount > 0
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),
      ),
      trailing: item.unreadCount > 0
          ? Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: AppTheme.accent,
                shape: BoxShape.circle,
              ),
              child: Text(
                item.unreadCount > 99 ? '99+' : '${item.unreadCount}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textSecondary,
            ),
    );
  }
}

class _EmptyInbox extends StatelessWidget {
  const _EmptyInbox();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.textSecondary, width: 2),
              ),
              child: const Icon(Icons.chat_bubble_outline_rounded, size: 38),
            ),
            const SizedBox(height: 18),
            const Text(
              'Tus mensajes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cuando envíes un mensaje, tus conversaciones aparecerán aquí.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _InboxError extends StatelessWidget {
  const _InboxError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.error),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

String _initial(String value) =>
    value.trim().isEmpty ? '?' : value.trim()[0].toUpperCase();
