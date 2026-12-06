import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/storage/app_database.dart';
import '../../../groups/presentation/groups_providers.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../domain/repositories/chat_repository.dart';
import '../providers/chat_providers.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  final String chatId;
  const ChatDetailScreen({super.key, required this.chatId});

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _loadingOlder = false;
  bool _hasMoreOlder = true;
  DateTime? _olderFailedAt;
  final _memberSyncTried = <String>{}; // sender ids we already fetched names for
  bool _memberSyncRunning = false;

  /// Group chats label messages with the sender's name; fetch names we lack.
  void _ensureMemberNames(List<ChatMessage> messages, Map<String, LocalMember> members) {
    if (_memberSyncRunning) return;
    final unknown = messages
        .map((m) => m.message.senderId)
        .where((id) => !members.containsKey(id) && !_memberSyncTried.contains(id))
        .toSet();
    if (unknown.isEmpty && _memberSyncTried.isNotEmpty) return;
    _memberSyncTried
      ..add('_initial')
      ..addAll(unknown);
    _memberSyncRunning = true;
    ref.read(groupsRepositoryProvider).syncMembers(widget.chatId).catchError((_) {}).whenComplete(() {
      _memberSyncRunning = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _textController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onScroll() async {
    if (_loadingOlder || !_hasMoreOlder) return;
    final failedAt = _olderFailedAt;
    if (failedAt != null && DateTime.now().difference(failedAt) < const Duration(seconds: 3)) return;
    final pos = _scrollController.position;
    // The list is reversed, so maxScrollExtent is the oldest end.
    if (pos.pixels < pos.maxScrollExtent - 300) return;
    _loadingOlder = true;
    final result = await ref.read(chatRepositoryProvider).loadOlderMessages(widget.chatId);
    _loadingOlder = false;
    // null: the request failed (e.g. offline); scrolling up again retries.
    _olderFailedAt = result == null ? DateTime.now() : null;
    if (mounted && result != null) setState(() => _hasMoreOlder = result);
  }

  void _send({List<String> filePaths = const []}) {
    final text = _textController.text.trim();
    if (text.isEmpty && filePaths.isEmpty) return;
    ref.read(chatRepositoryProvider).sendMessage(conversationId: widget.chatId, text: text, filePaths: filePaths);
    _textController.clear();
    if (_scrollController.hasClients) {
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    }
  }

  void _showAttachmentPicker() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        Future<void> pick(Future<List<String>> Function() picker) async {
          Navigator.pop(sheetContext);
          final paths = await picker();
          if (paths.isNotEmpty) _send(filePaths: paths);
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Camera'),
                onTap: () => pick(() async {
                  final image = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85);
                  return image == null ? <String>[] : [image.path];
                }),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Photos'),
                onTap: () => pick(() async {
                  final images = await ImagePicker().pickMultiImage(imageQuality: 85, limit: 10);
                  return images.map((e) => e.path).toList();
                }),
              ),
              ListTile(
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: const Text('Document'),
                onTap: () => pick(() async {
                  final result = await FilePicker.pickFiles(allowMultiple: true);
                  return result?.paths.whereType<String>().toList() ?? <String>[];
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(messagesProvider(widget.chatId));
    final conversation = ref.watch(conversationProvider(widget.chatId)).value;
    final currentUserId = ref.watch(currentUserIdProvider);
    final title = conversation?.displayName ?? 'Chat';
    final scheme = Theme.of(context).colorScheme;
    final isGroup = conversation?.conversationType == 'group';
    final members = isGroup
        ? (ref.watch(conversationMembersProvider(widget.chatId)).value ?? const <String, LocalMember>{})
        : const <String, LocalMember>{};
    final messageList = messagesAsync.value;
    if (isGroup && messageList != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureMemberNames(messageList, members);
      });
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: isGroup ? () => GroupInfoRoute(chatId: widget.chatId).go(context) : null,
          child: Row(
            children: [
              isGroup && conversation?.avatarPath == null
                  ? CircleAvatar(
                      radius: 18,
                      backgroundColor: scheme.secondaryContainer,
                      child: Icon(Icons.group, size: 20, color: scheme.onSecondaryContainer),
                    )
                  : UserAvatar(avatarPath: conversation?.avatarPath, name: title, radius: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (isGroup) Text('Tap for group info', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return const Center(child: Text('No messages yet. Say hi! 👋'));
                }
                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final chatMsg = messages[index];
                    final msg = chatMsg.message;
                    final older = index + 1 < messages.length ? messages[index + 1].message : null;
                    final showDate = older == null || !_sameDay(older.createdAt, msg.createdAt);
                    final isMe = msg.senderId == currentUserId;
                    // In groups, name the sender at the start of each run of their messages.
                    final showSender = isGroup && !isMe && (showDate || older.senderId != msg.senderId || older.messageType == 'system');
                    return Column(
                      children: [
                        if (showDate) _DateChip(date: msg.createdAt),
                        if (msg.messageType == 'system')
                          _SystemNotice(text: msg.textContent ?? 'Group updated')
                        else
                          _MessageBubble(
                            chatMsg: chatMsg,
                            isMe: isMe,
                            senderName: showSender ? (members[msg.senderId]?.displayName ?? '…') : null,
                            onRetry: () => ref.read(chatRepositoryProvider).retryMessage(msg.localId),
                          ),
                      ],
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, st) => Center(child: Text(friendlyError(err), textAlign: TextAlign.center)),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'Attach',
                    icon: const Icon(Icons.add_circle_outline),
                    color: scheme.primary,
                    onPressed: _showAttachmentPicker,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Message',
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    tooltip: 'Send',
                    icon: const Icon(Icons.send),
                    onPressed: _textController.text.trim().isEmpty ? null : _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DateChip extends StatelessWidget {
  final DateTime date;
  const _DateChip({required this.date});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final label = diff == 0
        ? 'Today'
        : diff == 1
        ? 'Yesterday'
        : '${date.day} ${months[date.month - 1]}${date.year == now.year ? '' : ' ${date.year}'}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
        child: Text(label, style: Theme.of(context).textTheme.labelSmall),
      ),
    );
  }
}

class _SystemNotice extends StatelessWidget {
  final String text;
  const _SystemNotice({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 32),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(color: scheme.secondaryContainer.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(12)),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: scheme.onSecondaryContainer),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage chatMsg;
  final bool isMe;
  final String? senderName;
  final VoidCallback onRetry;

  const _MessageBubble({required this.chatMsg, required this.isMe, this.senderName, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final msg = chatMsg.message;
    final scheme = Theme.of(context).colorScheme;
    final fg = isMe ? scheme.onPrimaryContainer : scheme.onSurface;
    final deleted = msg.deletedForEveryoneAt != null;
    final time = '${msg.createdAt.hour.toString().padLeft(2, '0')}:${msg.createdAt.minute.toString().padLeft(2, '0')}';

    IconData statusIcon;
    switch (msg.deliveryStatus) {
      case 'failed':
        statusIcon = Icons.error_outline;
      case 'sending':
      case 'uploading':
      case 'pending':
        statusIcon = Icons.schedule;
      default:
        statusIcon = Icons.done;
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
          decoration: BoxDecoration(
            color: isMe ? scheme.primaryContainer : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 16),
            ),
          ),
          // IntrinsicWidth: the bubble is as wide as its widest line, and the
          // left-aligned lines below can still span that width.
          child: IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (senderName != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        senderName!,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.primary),
                      ),
                    ),
                  ),
                if (!deleted)
                  for (final a in chatMsg.attachments)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _AttachmentView(attachment: a, fg: fg),
                    ),
                if (deleted)
                  Text(
                    'This message was deleted',
                    style: TextStyle(color: fg.withValues(alpha: 0.6), fontStyle: FontStyle.italic),
                  )
                else if ((msg.textContent ?? '').isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(msg.textContent!, style: TextStyle(color: fg, fontSize: 15)),
                  ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (msg.editedAt != null) Text('edited · ', style: TextStyle(fontSize: 10, color: fg.withValues(alpha: 0.6))),
                    Text(time, style: TextStyle(fontSize: 10, color: fg.withValues(alpha: 0.6))),
                    if (isMe) ...[
                      const SizedBox(width: 3),
                      Icon(statusIcon, size: 13, color: msg.deliveryStatus == 'failed' ? scheme.error : fg.withValues(alpha: 0.6)),
                    ],
                  ],
                ),
                if (isMe && msg.deliveryStatus == 'failed')
                  TextButton.icon(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact, foregroundColor: scheme.error),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Not sent · Retry'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachmentView extends ConsumerWidget {
  final LocalMessageAttachment attachment;
  final Color fg;
  const _AttachmentView({required this.attachment, required this.fg});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = attachment;
    final uploading = a.uploadStatus == 'preparing' || a.uploadStatus == 'uploading';

    if (a.attachmentKind == 'image') {
      Widget image;
      if (a.localFilePath != null && File(a.localFilePath!).existsSync()) {
        image = Image.file(File(a.localFilePath!), fit: BoxFit.cover);
      } else if (a.storagePath != null && a.uploadStatus == 'sent') {
        image = FutureBuilder<String>(
          future: ref.read(mediaCacheServiceProvider).getSignedUrl(a.storagePath!),
          builder: (context, snap) {
            if (snap.hasError) return const Center(child: Icon(Icons.broken_image_outlined));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator(strokeWidth: 2));
            return CachedNetworkImage(
              imageUrl: snap.data!,
              cacheKey: a.storagePath,
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined)),
            );
          },
        );
      } else {
        image = const Center(child: Icon(Icons.image_outlined));
      }
      return GestureDetector(
        onTap: uploading ? null : () => _openImage(context, ref),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: Colors.black12, child: image),
                if (uploading)
                  const ColoredBox(
                    color: Colors.black38,
                    child: Center(child: CircularProgressIndicator(color: Colors.white)),
                  ),
                if (a.uploadStatus == 'failed')
                  const ColoredBox(
                    color: Colors.black38,
                    child: Center(child: Icon(Icons.error_outline, color: Colors.white)),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final icon = switch (a.attachmentKind) {
      'video' => Icons.videocam_outlined,
      'audio' || 'voice_note' => Icons.audiotrack_outlined,
      _ => Icons.insert_drive_file_outlined,
    };
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          uploading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(icon, color: fg),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  a.originalFilename ?? 'File',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: fg, fontWeight: FontWeight.w500),
                ),
                if (a.fileSize != null) Text(_formatSize(a.fileSize!), style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openImage(BuildContext context, WidgetRef ref) {
    final a = attachment;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) {
          Widget child;
          if (a.localFilePath != null && File(a.localFilePath!).existsSync()) {
            child = Image.file(File(a.localFilePath!));
          } else {
            child = FutureBuilder<String>(
              future: ref.read(mediaCacheServiceProvider).getSignedUrl(a.storagePath!),
              builder: (context, snap) =>
                  snap.hasData ? CachedNetworkImage(imageUrl: snap.data!, cacheKey: a.storagePath) : const CircularProgressIndicator(),
            );
          }
          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
            body: Center(child: InteractiveViewer(child: child)),
          );
        },
      ),
    );
  }

  static String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
