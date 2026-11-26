import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  bool _saving = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_saving) return;

    try {
      if (source == ImageSource.camera) {
        final permission = await Permission.camera.request();

        if (!mounted) return;

        if (!permission.isGranted) {
          await _showPermissionDialog(permission.isPermanentlyDenied);
          return;
        }
      }

      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );

      if (picked == null || !mounted) return;

      setState(() => _saving = true);

      final directory = await getApplicationDocumentsDirectory();

      final avatarFile = File('${directory.path}/avatar.jpg');

      // Жаңа фотоны уақытша файлға көшіреміз.
      final temporaryFile = File('${directory.path}/avatar_temp.jpg');

      await File(picked.path).copy(temporaryFile.path);

      // Бұрынғы фото болса, өшіреміз.
      if (await avatarFile.exists()) {
        await avatarFile.delete();
      }

      // Жаңа фотоны негізгі файлға ауыстырамыз.
      await temporaryFile.rename(avatarFile.path);

      if (!mounted) return;

      await context.read<SettingsModel>().setAvatarPath(avatarFile.path);

      if (!mounted) return;

      setState(() => _saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo saved successfully!')),
      );
    } catch (e, stackTrace) {
      debugPrint('PHOTO ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() => _saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          duration: const Duration(seconds: 10),
        ),
      );
    }
  }

  Future<void> _showPermissionDialog(bool permanentlyDenied) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission'),
        content: Text(
          permanentlyDenied
              ? 'Camera permission is permanently denied. Open settings to allow it.'
              : 'Camera permission is required to take a photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          if (permanentlyDenied)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                openAppSettings();
              },
              child: const Text('Open settings'),
            ),
        ],
      ),
    );
  }

  Future<void> _showImageOptions() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final avatarPath = settings.avatarPath;

    final ImageProvider? avatarImage =
        avatarPath != null && File(avatarPath).existsSync()
        ? FileImage(File(avatarPath))
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              key: ValueKey(avatarPath),
              radius: 65,
              backgroundImage: avatarImage,
              child: avatarImage == null
                  ? const Icon(Icons.person, size: 65)
                  : null,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _saving ? null : _showImageOptions,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_a_photo),
              label: Text(_saving ? 'Saving...' : 'Change profile photo'),
            ),
          ],
        ),
      ),
    );
  }
}
