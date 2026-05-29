import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/glass_card.dart';

class FirebaseTestScreen extends StatefulWidget {
  const FirebaseTestScreen({super.key});

  @override
  State<FirebaseTestScreen> createState() => _FirebaseTestScreenState();
}

class _FirebaseTestScreenState extends State<FirebaseTestScreen> {
  bool _firebaseReady = false;
  String _firestoreStatus = 'Idle';
  String _storageStatus = 'Idle';
  String? _uploadedImageUrl;
  bool _loadingFirestore = false;
  bool _loadingStorage = false;

  @override
  void initState() {
    super.initState();
    _checkFirebaseState();
  }

  void _checkFirebaseState() {
    setState(() {
      _firebaseReady = !AuthService.useMock;
    });
  }

  Future<void> _runFirestoreTest() async {
    setState(() {
      _loadingFirestore = true;
      _firestoreStatus = 'Writing test document...';
    });

    try {
      final testData = {
        'message': 'JIHC Smart Canteen Firebase Connection Test',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'status': 'Online ✅',
      };

      if (AuthService.useMock) {
        // Simulated Firestore CRUD
        await Future<void>.delayed(const Duration(milliseconds: 700));
        setState(() {
          _firestoreStatus =
              'Write Successful! Reading back...\n\nRead Successful:\n{\n  "message": "${testData['message']}",\n  "status": "Mock Offline Success ✅"\n}';
        });
      } else {
        // Real Firestore CRUD
        final ref = FirebaseFirestore.instance
            .collection('firebase_test')
            .doc('test_doc');
        await ref.set(testData);
        final snap = await ref.get();
        if (snap.exists) {
          final data = snap.data() ?? {};
          setState(() {
            _firestoreStatus =
                'Write Successful! Reading back...\n\nRead Successful:\n{\n  "message": "${data['message']}",\n  "status": "${data['status']}"\n}';
          });
        } else {
          setState(() {
            _firestoreStatus =
                'Write succeeded but read returned empty document.';
          });
        }
      }
    } catch (e) {
      setState(() {
        _firestoreStatus = 'Error occurred: $e';
      });
    } finally {
      setState(() {
        _loadingFirestore = false;
      });
    }
  }

  Future<void> _runStorageTest(ImageSource source) async {
    final auth = context.read<AuthProvider>();
    setState(() {
      _loadingStorage = true;
      _storageStatus = 'Selecting image...';
    });

    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        maxWidth: 400,
        maxHeight: 400,
      );

      if (file == null) {
        setState(() {
          _storageStatus = 'Image selection cancelled.';
          _loadingStorage = false;
        });
        return;
      }

      setState(() {
        _storageStatus = 'Uploading media to Firebase Storage...';
      });

      final storage = StorageService();

      final url = await storage.uploadProfileImage(
        uid: auth.uid ?? 'test_user_id',
        filePath: file.path,
      );

      setState(() {
        _storageStatus = 'Upload successful! Displaying below...';
        _uploadedImageUrl = url;
      });
    } catch (e) {
      setState(() {
        _storageStatus = 'Upload error: $e';
      });
    } finally {
      setState(() {
        _loadingStorage = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Firebase Test Panel')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [Color(0xFF0C1424), AppColors.bg],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Connection Status Card
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _firebaseReady
                            ? AppColors.success.withValues(alpha: 0.15)
                            : AppColors.electricBlue.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _firebaseReady
                            ? Icons.check_circle_outline_rounded
                            : Icons.offline_bolt_rounded,
                        color: _firebaseReady
                            ? AppColors.success
                            : AppColors.electricBlue,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _firebaseReady
                                ? 'Firebase Connected ✅'
                                : 'Futuristic Demo Mode ⚡',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: _firebaseReady
                                  ? AppColors.success
                                  : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _firebaseReady
                                ? 'All Firebase network modules initialized.'
                                : 'Running in-memory local state simulation.',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 2. Authentication Status Checker
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AUTHENTICATION STATUS CHECKER',
                      style: TextStyle(
                        color: AppColors.electricBlue,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildStatusRow(
                      'Logged In Status',
                      auth.isLoggedIn ? 'Active Session ✅' : 'Logged Out ❌',
                    ),
                    const SizedBox(height: 8),
                    _buildStatusRow('Session UID', auth.uid ?? 'null'),
                    const SizedBox(height: 8),
                    _buildStatusRow(
                      'Auth Strategy',
                      _firebaseReady ? 'Firebase Auth' : 'Demo Memory Mock',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Firestore CRUD Test Card
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FIRESTORE DATABASE CRUD TEST',
                      style: TextStyle(
                        color: AppColors.electricBlue,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Executes document set() write and immediately fetches the document snapshot to verify Firestore read/write capabilities.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _loadingFirestore ? null : _runFirestoreTest,
                      icon: _loadingFirestore
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.dns_rounded, size: 18),
                      label: const Text('Execute Firestore CRUD Test'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: AppColors.electricBlue,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Text(
                        _firestoreStatus,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4. Storage Upload Test Card
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FIREBASE STORAGE UPLOAD TEST',
                      style: TextStyle(
                        color: AppColors.electricBlue,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Uploads a chosen local image to cloud bucket and prints retrieve secure HTTP download URL.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _loadingStorage
                                ? null
                                : () => _runStorageTest(ImageSource.camera),
                            icon: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                            ),
                            label: const Text('Camera'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _loadingStorage
                                ? null
                                : () => _runStorageTest(ImageSource.gallery),
                            icon: const Icon(
                              Icons.photo_library_rounded,
                              size: 16,
                            ),
                            label: const Text('Gallery'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Text(
                        _storageStatus,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    if (_uploadedImageUrl != null) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'IMAGE PREVIEW:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            _uploadedImageUrl!,
                            height: 160,
                            width: 160,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const SizedBox(
                                height: 160,
                                width: 160,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 160,
                                width: 160,
                                color: Colors.white10,
                                child: const Icon(
                                  Icons.broken_image_rounded,
                                  color: AppColors.danger,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
