import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/providers/current_user_provider.dart';
import '../../../../shared/models/profile.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../providers/profile_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _loadedFor;
  bool _saving = false;
  bool _uploading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _fill(Profile p) {
    if (_loadedFor == p.id) return;
    _loadedFor = p.id;
    _nameController.text = p.displayName ?? '';
    _bioController.text = p.bio ?? '';
  }

  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).updateProfile(
            displayName: _nameController.text.trim(),
            bio: _bioController.text.trim(),
          );
      if (mounted) _snack('Profile saved');
    } catch (e) {
      if (mounted) _snack('Could not save. ${friendlyError(e)}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePhoto() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, maxHeight: 800, imageQuality: 85);
    if (image == null) return;
    setState(() => _uploading = true);
    try {
      final repo = ref.read(profileRepositoryProvider);
      final path = await repo.uploadAvatar(image.path);
      await repo.updateProfile(avatarPath: path);
      if (mounted) _snack('Photo updated');
    } catch (e) {
      if (mounted) _snack('Could not upload photo. ${friendlyError(e)}');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentUserProvider).value;
    if (profile != null) _fill(profile);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profile == null
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: Stack(children: [
                      UserAvatar(avatarPath: profile.avatarPath, name: profile.nameOrUsername, radius: 56),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: IconButton.filled(
                          tooltip: 'Change photo',
                          onPressed: _uploading ? null : _changePhoto,
                          icon: _uploading
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.photo_camera, size: 18),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Center(child: Text('@${profile.username ?? ''}', style: Theme.of(context).textTheme.titleMedium)),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Display name'),
                    maxLength: 50,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Display name is required' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _bioController,
                    decoration: const InputDecoration(labelText: 'About'),
                    maxLength: 160,
                    maxLines: 3,
                    minLines: 1,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Save'),
                  ),
                ],
              ),
            ),
    );
  }
}
