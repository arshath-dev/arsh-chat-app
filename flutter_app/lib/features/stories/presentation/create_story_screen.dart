import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/stories_repository.dart';
import 'stories_providers.dart';

Color storyColor(String? hex) {
  final value = int.tryParse((hex ?? storyColors.first).replaceFirst('#', ''), radix: 16);
  return Color(0xFF000000 | (value ?? 0x6C5CE7));
}

/// Text story (coloured background) or photo story with an optional caption.
class CreateStoryScreen extends ConsumerStatefulWidget {
  final String? imagePath;
  const CreateStoryScreen({super.key, this.imagePath});

  @override
  ConsumerState<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends ConsumerState<CreateStoryScreen> {
  final _text = TextEditingController();
  int _color = 0;
  bool _posting = false;

  bool get _isPhoto => widget.imagePath != null;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    setState(() => _posting = true);
    final repo = ref.read(storiesRepositoryProvider);
    try {
      if (_isPhoto) {
        await repo.createImageStory(widget.imagePath!, caption: _text.text);
      } else {
        await repo.createTextStory(_text.text.trim(), storyColors[_color]);
      }
      await ref.read(storyFeedProvider.notifier).refresh();
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to your story')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _posting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(storyErrorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPost = !_posting && (_isPhoto || _text.text.trim().isNotEmpty);
    final bg = _isPhoto ? Colors.black : storyColor(storyColors[_color]);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(_isPhoto ? 'Photo story' : 'Text story'),
        actions: [
          if (!_isPhoto)
            IconButton(
              tooltip: 'Change colour',
              icon: const Icon(Icons.palette_outlined),
              onPressed: () => setState(() => _color = (_color + 1) % storyColors.length),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: _isPhoto
                ? Center(child: Image.file(File(widget.imagePath!), fit: BoxFit.contain))
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: TextField(
                        controller: _text,
                        autofocus: true,
                        maxLength: 500,
                        maxLines: null,
                        textAlign: TextAlign.center,
                        textCapitalization: TextCapitalization.sentences,
                        cursorColor: Colors.white,
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600),
                        decoration: const InputDecoration(
                          // The app theme fills text fields white; text stories
                          // write white text straight on the colour.
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: 'Type something',
                          hintStyle: TextStyle(color: Colors.white60, fontSize: 28),
                          counterStyle: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              if (_isPhoto)
                Expanded(
                  child: TextField(
                    controller: _text,
                    maxLength: 500,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Add a caption',
                      hintStyle: const TextStyle(color: Colors.white60),
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white12,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                )
              else
                const Spacer(),
              const SizedBox(width: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                onPressed: canPost ? _post : null,
                icon: _posting
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
                label: const Text('Share'),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
