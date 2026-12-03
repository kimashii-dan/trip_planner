import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'settings_notifier.dart';

class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({super.key});

  Future<void> _takePhoto(BuildContext context) async {
    final status = await Permission.camera.request();
    if (!context.mounted) return;
    switch (status) {
      case PermissionStatus.granted || PermissionStatus.limited:
        final photo = await ImagePicker().pickImage(source: ImageSource.camera);
        if (photo == null || !context.mounted) return;
        await context.read<SettingsNotifier>().savePhoto(photo.path);
      case PermissionStatus.permanentlyDenied:
        await _askToOpenSettings(context);
      case PermissionStatus.denied ||
          PermissionStatus.restricted ||
          PermissionStatus.provisional:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera access is needed for a photo.')),
        );
    }
  }

  Future<void> _askToOpenSettings(BuildContext context) async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera access is off'),
        content: const Text('Allow the camera in Settings to take a photo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final path = context.select<SettingsNotifier, String?>((s) => s.photoPath);
    return Center(
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _takePhoto(context),
        child: CircleAvatar(
          radius: 48,
          backgroundImage: path == null ? null : FileImage(File(path)),
          child: path == null ? const Icon(Icons.add_a_photo, size: 32) : null,
        ),
      ),
    );
  }
}
