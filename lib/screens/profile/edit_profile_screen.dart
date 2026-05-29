import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../services/user_repository.dart';
import '../../widgets/async_state_widgets.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/orbit_logo.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _fullName = TextEditingController();
  final _studentId = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _studentId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;
    if (uid == null) return const EmptyState(message: 'Please login again.');

    final repo = UserRepository();
    final profile = context.watch<ProfileProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: StreamBuilder<AppUser?>(
        stream: repo.streamUser(uid),
        builder: (context, snap) {
          if (snap.hasError) {
            return const ErrorState(message: 'Something went wrong 😢');
          }
          if (!snap.hasData) {
            return const LoadingState(message: 'Loading profile...');
          }
          final u = snap.data;
          if (u == null) return const EmptyState(message: 'Profile not found.');

          if (_fullName.text.isEmpty) _fullName.text = u.fullName;
          if (_studentId.text.isEmpty) _studentId.text = u.studentId;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              GlassCard(
                child: Row(
                  children: [
                    const OrbitLogo(size: 54, showGlow: true),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Update your details & photo',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: profile.loading
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final profileProvider = context
                                  .read<ProfileProvider>();
                              final picker = ImagePicker();
                              final x = await picker.pickImage(
                                source: ImageSource.gallery,
                                imageQuality: 85,
                              );
                              if (x == null) return;
                              final url = await profileProvider
                                  .uploadAndSaveProfilePhoto(
                                    uid: uid,
                                    filePath: x.path,
                                  );
                              if (!context.mounted) return;
                              if (url == null && profile.error != null) {
                                messenger.showSnackBar(
                                  SnackBar(content: Text(profile.error!)),
                                );
                              }
                            },
                      icon: const Icon(Icons.photo_library_outlined),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: profile.loading
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final profileProvider = context
                                  .read<ProfileProvider>();
                              final picker = ImagePicker();
                              final x = await picker.pickImage(
                                source: ImageSource.camera,
                                imageQuality: 85,
                              );
                              if (x == null) return;
                              final url = await profileProvider
                                  .uploadAndSaveProfilePhoto(
                                    uid: uid,
                                    filePath: x.path,
                                  );
                              if (!context.mounted) return;
                              if (url == null && profile.error != null) {
                                messenger.showSnackBar(
                                  SnackBar(content: Text(profile.error!)),
                                );
                              }
                            },
                      icon: const Icon(Icons.photo_camera_outlined),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _fullName,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _studentId,
                      decoration: const InputDecoration(
                        labelText: 'Student ID',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (profile.error != null) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          profile.error!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: profile.loading
                            ? null
                            : () async {
                                await context
                                    .read<ProfileProvider>()
                                    .updateProfile(
                                      uid: uid,
                                      fullName: _fullName.text.trim(),
                                      studentId: _studentId.text.trim(),
                                    );
                                if (!context.mounted) return;
                                if (profile.error == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Profile updated'),
                                    ),
                                  );
                                }
                              },
                        child: profile.loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save changes'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
