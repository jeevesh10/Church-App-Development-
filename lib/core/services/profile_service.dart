import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class ProfileService {
  static ProfileService? _instance;
  static ProfileService get instance => _instance ??= ProfileService._();
  
  ProfileService._();

  String? _profileImagePath;
  String _userName = 'John Doe';
  String _userHandle = 'john.doe@example.com'; // Now uses email
  String _userEmail = 'john.doe@example.com';
  String _userPhone = '+1 (555) 123-4567';

  // Getters
  String? get profileImagePath => _profileImagePath;
  String get userName => _userName;
  String get userHandle => _userHandle;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;

  // Load profile data from SharedPreferences
  Future<void> loadProfileData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      
      _profileImagePath = prefs.getString('profile_image_path');
      _userName = prefs.getString('profile_name') ?? 'John Doe';
      _userEmail = prefs.getString('profile_email') ?? 'john.doe@example.com';
      _userHandle = prefs.getString('profile_handle') ?? _userEmail; // Use email as handle
      _userPhone = prefs.getString('profile_phone') ?? '+1 (555) 123-4567';
    } catch (e) {
      print('Error loading profile data: $e');
    }
  }

  // Save profile data to SharedPreferences
  Future<void> saveProfileData({
    String? name,
    String? handle,
    String? email,
    String? phone,
    String? imagePath,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      
      if (name != null) {
        _userName = name;
        await prefs.setString('profile_name', name);
      }
      if (handle != null) {
        _userHandle = handle;
        await prefs.setString('profile_handle', handle);
      }
      if (email != null) {
        _userEmail = email;
        await prefs.setString('profile_email', email);
        // Also update handle when email changes
        _userHandle = email;
        await prefs.setString('profile_handle', email);
      }
      if (phone != null) {
        _userPhone = phone;
        await prefs.setString('profile_phone', phone);
      }
      if (imagePath != null) {
        _profileImagePath = imagePath;
        await prefs.setString('profile_image_path', imagePath);
      }
    } catch (e) {
      print('Error saving profile data: $e');
    }
  }

  // Clear all profile data
  Future<void> clearProfileData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      _profileImagePath = null;
      _userName = 'John Doe';
      _userEmail = 'john.doe@example.com';
      _userHandle = 'john.doe@example.com'; // Use email as handle
      _userPhone = '+1 (555) 123-4567';
    } catch (e) {
      print('Error clearing profile data: $e');
    }
  }

  // Get profile image widget
  Widget getProfileImageWidget({double? size}) {
    final imageSize = size ?? 42.0;
    
    if (_profileImagePath != null && File(_profileImagePath!).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(imageSize / 2),
        child: Image.file(
          File(_profileImagePath!),
          width: imageSize,
          height: imageSize,
          fit: BoxFit.cover,
        ),
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(imageSize / 2),
        child: Image.asset(
          'assets/images/img_ellipse_1.png',
          width: imageSize,
          height: imageSize,
          fit: BoxFit.cover,
        ),
      );
    }
  }
}

