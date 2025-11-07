import 'dart:math';

import 'package:flutter/material.dart';

class GroupStore {
  GroupStore._internal();
  static final GroupStore instance = GroupStore._internal();

  final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  final Map<String, Group> _groupsByCode = {}; // code -> group

  List<Group> get groups => _groupsByCode.values.toList()..sort((a,b)=>a.name.compareTo(b.name));

  Group createGroup({required String name, required bool isPrivate, required String admin}) {
    final code = _generateCode();
    final group = Group(
      name: name,
      isPrivate: isPrivate,
      code: code,
      admin: admin,
      members: {admin},
      createdAt: DateTime.now(),
    )..messages = [];
    _groupsByCode[code] = group;
    notifier.value++;
    return group;
  }

  Group? joinByCode({required String code, required String user}) {
    final group = _groupsByCode[code];
    if (group == null) return null;
    group.members.add(user);
    notifier.value++;
    return group;
  }

  Group? byCode(String code) => _groupsByCode[code];

  void addTextMessage({required String code, required String sender, required String text}) {
    final group = _groupsByCode[code];
    if (group == null) return;
    group.messages.add(GroupMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sender: sender,
      sentAt: DateTime.now(),
      text: text,
    ));
    notifier.value++;
  }

  void addMediaMessage({required String code, required String sender, required String path, required String mediaType}) {
    final group = _groupsByCode[code];
    if (group == null) return;
    group.messages.add(GroupMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sender: sender,
      sentAt: DateTime.now(),
      mediaPath: path,
      mediaType: mediaType,
    ));
    notifier.value++;
  }

  // Admin management
  bool addMember({required String code, required String user}) {
    final g = _groupsByCode[code];
    if (g == null) return false;
    g.members.add(user);
    notifier.value++;
    return true;
  }

  bool removeMember({required String code, required String requester, required String target}) {
    final g = _groupsByCode[code];
    if (g == null) return false;
    if (g.admin != requester) return false; // only admin can remove
    if (target == g.admin) return false; // cannot remove admin
    final removed = g.members.remove(target);
    if (removed) notifier.value++;
    return removed;
  }

  // Delete group (admin only)
  bool deleteGroup({required String code, required String requester}) {
    final g = _groupsByCode[code];
    if (g == null) return false;
    if (g.admin != requester) return false; // only admin can delete
    _groupsByCode.remove(code);
    notifier.value++;
    return true;
  }

  // Leave group (any member except admin)
  bool leaveGroup({required String code, required String user}) {
    final g = _groupsByCode[code];
    if (g == null) return false;
    if (g.admin == user) return false; // admin cannot leave, must delete group instead
    final removed = g.members.remove(user);
    if (removed) notifier.value++;
    return removed;
  }

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    String code;
    do {
      code = List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
    } while (_groupsByCode.containsKey(code));
    return code;
  }

  /// Returns list of group codes where user is a member
  List<String> getUserGroupCodes(String userEmail) {
    return _groupsByCode.values
        .where((group) => group.members.contains(userEmail))
        .map((group) => group.code)
        .toList();
  }

  /// Returns list of groups where user is admin
  List<Group> getUserAdminGroups(String userEmail) {
    return _groupsByCode.values
        .where((group) => group.admin == userEmail)
        .toList();
  }
}

class Group {
  Group({
    required this.name,
    required this.isPrivate,
    required this.code,
    required this.admin,
    required this.members,
    required this.createdAt,
  });

  final String name;
  final bool isPrivate;
  final String code;
  final String admin;
  final Set<String> members;
  final DateTime createdAt;
  late List<GroupMessage> messages;
}

class GroupMessage {
  GroupMessage({
    required this.id,
    required this.sender,
    required this.sentAt,
    this.text,
    this.mediaPath,
    this.mediaType,
  });

  final String id;
  final String sender;
  final DateTime sentAt;
  final String? text;
  final String? mediaPath; // file system path
  final String? mediaType; // image, audio, video, doc, any
}


