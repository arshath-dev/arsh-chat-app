import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/providers/supabase_providers.dart';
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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      // Near top of list (since it's reverse), load older messages
      ref.read(chatRepositoryProvider).loadOlderMessages(widget.chatId);
    }
  }

  void _sendMessage({List<String> filePaths = const []}) {
    final text = _textController.text.trim();
    if (text.isEmpty && filePaths.isEmpty) return;

    ref.read(chatRepositoryProvider).sendMessage(
      conversationId: widget.chatId,
      text: text,
      filePaths: filePaths,
    );
    _textController.clear();
  }

  void _showAttachmentPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final image = await picker.pickImage(source: ImageSource.camera);
                  if (image != null) _sendMessage(filePaths: [image.path]);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final images = await picker.pickMultiImage();
                  if (images.isNotEmpty) {
                    _sendMessage(filePaths: images.map((e) => e.path).toList());
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.insert_drive_file),
                title: const Text('Document'),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await FilePicker.platform.pickFiles(allowMultiple: true);
                  if (result != null && result.paths.isNotEmpty) {
                    _sendMessage(filePaths: result.paths.where((p) => p != null).cast<String>().toList());
                  }
                },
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
    final currentUserId = ref.watch(supabaseClientProvider).auth.currentUser?.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'), // Ideally fetch conv details
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return const Center(child: Text('No messages yet. Say hi!'));
                }
                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final chatMsg = messages[index];
                    final msg = chatMsg.message;
                    final attachments = chatMsg.attachments;
                    final isMe = msg.senderId == currentUserId;
                    
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Attachments rendering
                            if (attachments.isNotEmpty) ...[
                              for (final attachment in attachments)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: _buildAttachment(attachment, isMe),
                                ),
                            ],
                            if ((msg.textContent ?? '').isNotEmpty)
                              Text(msg.textContent!, style: TextStyle(color: isMe ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.onSurfaceVariant)),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${msg.createdAt.hour}:${msg.createdAt.minute.toString().padLeft(2, '0')}", 
                                  style: const TextStyle(fontSize: 10, color: Colors.grey)
                                ),
                                if (isMe) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    msg.deliveryStatus == 'failed' ? Icons.error 
                                    : msg.deliveryStatus == 'pending' || msg.deliveryStatus == 'sending' || msg.deliveryStatus == 'uploading' ? Icons.access_time 
                                    : Icons.done_all,
                                    size: 12,
                                    color: msg.deliveryStatus == 'failed' ? Colors.red : Colors.grey,
                                  ),
                                  if (msg.deliveryStatus == 'failed')
                                    GestureDetector(
                                      onTap: () => ref.read(chatRepositoryProvider).retryMessage(msg.localId),
                                      child: const Padding(
                                        padding: EdgeInsets.only(left: 4),
                                        child: Text('Retry', style: TextStyle(fontSize: 10, color: Colors.red, decoration: TextDecoration.underline)),
                                      ),
                                    )
                                ]
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, st) => Center(child: Text('Error: $err')),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: Theme.of(context).colorScheme.primary,
                    onPressed: _showAttachmentPicker,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    color: Theme.of(context).colorScheme.primary,
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachment(dynamic attachment, bool isMe) {
    if (attachment.attachmentKind == 'image') {
      if (attachment.localFilePath != null && attachment.uploadStatus != 'sent') {
        return Stack(
          alignment: Alignment.center,
          children: [
            Image.file(File(attachment.localFilePath!), height: 150, width: 200, fit: BoxFit.cover),
            if (attachment.uploadStatus == 'uploading')
              const CircularProgressIndicator(color: Colors.white),
          ],
        );
      } else if (attachment.storagePath != null) {
        return Consumer(
          builder: (context, ref, _) {
            final cache = ref.watch(mediaCacheServiceProvider);
            return FutureBuilder<String>(
              future: cache.getSignedUrl(attachment.storagePath!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 150, width: 200, child: Center(child: CircularProgressIndicator()));
                if (snapshot.hasError || !snapshot.hasData) return const SizedBox(height: 150, width: 200, child: Center(child: Icon(Icons.broken_image)));
                return CachedNetworkImage(
                  imageUrl: snapshot.data!,
                  cacheKey: attachment.storagePath!,
                  height: 150,
                  width: 200,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                );
              },
            );
          }
        );
      }
    }
    
    // Document fallback
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.insert_drive_file),
          const SizedBox(width: 8),
          Flexible(child: Text(attachment.originalFilename ?? 'Document', maxLines: 1, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
