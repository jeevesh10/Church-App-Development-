import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';

/// Lightweight local file registry for the Files page.
/// Stores a list of picked files in memory for this session and exposes
/// helpers for UI rendering.
class FileStore {
  FileStore._internal();
  static final FileStore instance = FileStore._internal();

  final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  final List<StoredFile> _files = [];

  List<StoredFile> recentFiles() {
    final copy = [..._files];
    copy.sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return copy;
  }

  List<StoredFile> getFilesByCategory(FileTypeGroup category) {
    return _files.where((file) => file.group == category).toList();
  }

  int getFileCountByCategory(FileTypeGroup category) {
    return _files.where((file) => file.group == category).length;
  }

  Map<FileTypeGroup, int> getCategoryCounts() {
    return {
      FileTypeGroup.document: getFileCountByCategory(FileTypeGroup.document),
      FileTypeGroup.image: getFileCountByCategory(FileTypeGroup.image),
      FileTypeGroup.audio: getFileCountByCategory(FileTypeGroup.audio),
      FileTypeGroup.video: getFileCountByCategory(FileTypeGroup.video),
    };
  }

  void deleteFile(StoredFile file) {
    _files.remove(file);
    notifier.value++;
  }

  Future<void> pickAndAdd(BuildContext context, {required FileTypeGroup allowed, String? groupCode, String? createdBy}) async {
    try {
      final type = _toFilePickerType(allowed);
      final result = await FilePicker.platform.pickFiles(type: type, allowMultiple: false);
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      final path = file.path;
      if (path == null) return;

      final stored = StoredFile(
        path: path,
        displayName: file.name,
        bytesSize: file.size,
        addedAt: DateTime.now(),
        group: allowed,
        groupCode: groupCode,
        createdBy: createdBy,
      );
      _files.add(stored);
      notifier.value++;
      if (context.mounted) {
        Navigator.pop(context); // close dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${file.name} added')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick file: $e')),
        );
      }
    }
  }

  Future<void> openFile(StoredFile file) async {
    await OpenFilex.open(file.path);
  }

  static FileType _toFilePickerType(FileTypeGroup group) {
    switch (group) {
      case FileTypeGroup.image:
        return FileType.image;
      case FileTypeGroup.video:
        return FileType.video;
      case FileTypeGroup.audio:
        return FileType.audio;
      case FileTypeGroup.document:
        return FileType.custom; // allow common docs
      case FileTypeGroup.any:
        return FileType.any;
    }
  }

  /// Returns files visible to the user (personal + group files they're member of)
  List<StoredFile> getVisibleFiles(String currentUser, List<String> memberGroupCodes) {
    return _files.where((file) {
      // Personal file (no group)
      if (file.groupCode == null) return true;
      // Group file where user is a member
      return memberGroupCodes.contains(file.groupCode);
    }).toList();
  }

  /// Returns files for a specific group
  List<StoredFile> getGroupFiles(String groupCode) {
    return _files.where((file) => file.groupCode == groupCode).toList();
  }
}

enum FileTypeGroup { image, audio, video, document, any }

class StoredFile {
  StoredFile({
    required this.path,
    required this.displayName,
    required this.bytesSize,
    required this.addedAt,
    required this.group,
    this.groupCode,
    this.createdBy,
  });

  final String path;
  final String displayName;
  final int bytesSize;
  final DateTime addedAt;
  final FileTypeGroup group;
  final String? groupCode; // If set, this file belongs to a group
  final String? createdBy; // User who uploaded the file

  String get formattedSize {
    const kb = 1024;
    const mb = 1024 * kb;
    if (bytesSize >= mb) {
      return '${(bytesSize / mb).toStringAsFixed(1)} MB';
    }
    if (bytesSize >= kb) {
      return '${(bytesSize / kb).toStringAsFixed(0)} KB';
    }
    return '$bytesSize B';
  }

  String get typeLabel {
    switch (group) {
      case FileTypeGroup.image:
        return 'Image';
      case FileTypeGroup.audio:
        return 'Audio';
      case FileTypeGroup.video:
        return 'Video';
      case FileTypeGroup.document:
        return 'Document';
      case FileTypeGroup.any:
        return 'File';
    }
  }

  String get relativeTime {
    final diff = DateTime.now().difference(addedAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${diff.inDays} days ago';
  }

  IconData get icon {
    switch (group) {
      case FileTypeGroup.image:
        return Icons.image;
      case FileTypeGroup.audio:
        return Icons.audiotrack;
      case FileTypeGroup.video:
        return Icons.videocam;
      case FileTypeGroup.document:
        return Icons.description;
      case FileTypeGroup.any:
        return Icons.insert_drive_file;
    }
  }

  Color get color {
    switch (group) {
      case FileTypeGroup.image:
        return const Color(0xFF00C48C);
      case FileTypeGroup.audio:
        return const Color(0xFFFF6B6B);
      case FileTypeGroup.video:
        return const Color(0xFFFFA726);
      case FileTypeGroup.document:
        return const Color(0xFF2E6AFE);
      case FileTypeGroup.any:
        return const Color(0xFF607D8B);
    }
  }
}



