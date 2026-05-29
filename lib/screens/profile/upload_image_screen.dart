import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/glass_card.dart';

class UploadImageScreen extends StatefulWidget {
  const UploadImageScreen({super.key});

  @override
  State<UploadImageScreen> createState() => _UploadImageScreenState();
}

class _UploadImageScreenState extends State<UploadImageScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _previewBytes;
  String? _fileName;
  String? _downloadUrl;

  Future<void> _pickFromGallery() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 82,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _previewBytes = bytes;
        _fileName = image.name;
        _downloadUrl = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not pick image: $e')));
    }
  }

  Future<void> _uploadImage() async {
    final bytes = _previewBytes;
    final fileName = _fileName;
    if (bytes == null || fileName == null) return;

    final uid = context.read<AuthProvider>().uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in before uploading.')),
      );
      return;
    }

    final profile = context.read<ProfileProvider>();
    final url = await profile.uploadAndSaveUserImage(
      uid: uid,
      bytes: bytes,
      fileName: fileName,
    );

    if (!mounted) return;
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(profile.error ?? 'Image upload failed.')),
      );
      return;
    }

    setState(() => _downloadUrl = url);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Image uploaded and saved to profile.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final hasImage = _previewBytes != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Upload Profile Image')),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF1B120A), AppColors.bg],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GlassCard(
              padding: const EdgeInsets.all(14),
              child: AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: hasImage
                      ? Image.memory(_previewBytes!, fit: BoxFit.cover)
                      : const ColoredBox(
                          color: Color(0x17111111),
                          child: Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 72,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: profile.loading ? null : _pickFromGallery,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Pick Image From Gallery'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: hasImage && !profile.loading ? _uploadImage : null,
              icon: profile.loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(profile.loading ? 'Uploading...' : 'Upload Image'),
            ),
            if (_downloadUrl != null) ...[
              const SizedBox(height: 18),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saved Firestore URL',
                      style: TextStyle(
                        color: AppColors.electricBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _downloadUrl!,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
