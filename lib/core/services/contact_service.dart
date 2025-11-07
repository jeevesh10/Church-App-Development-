import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class ContactService {
  static ContactService? _instance;
  static ContactService get instance => _instance ??= ContactService._();
  
  ContactService._();

  List<Contact> _contacts = [];
  bool _permissionGranted = false;

  // Getters
  List<Contact> get contacts => _contacts;
  bool get permissionGranted => _permissionGranted;

  // Request permission and load contacts
  Future<bool> requestPermissionAndLoadContacts() async {
    try {
      // Request permission
      if (await FlutterContacts.requestPermission()) {
        _permissionGranted = true;
        await loadContacts();
        return true;
      } else {
        _permissionGranted = false;
        return false;
      }
    } catch (e) {
      print('Error requesting contacts permission: $e');
      _permissionGranted = false;
      return false;
    }
  }

  // Load contacts from device
  Future<void> loadContacts() async {
    try {
      if (!_permissionGranted) {
        final granted = await requestPermissionAndLoadContacts();
        if (!granted) return;
      }

      // Fetch contacts with phone numbers
      _contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );
      
      // Sort contacts alphabetically
      _contacts.sort((a, b) {
        final nameA = a.displayName;
        final nameB = b.displayName;
        return nameA.compareTo(nameB);
      });
    } catch (e) {
      print('Error loading contacts: $e');
    }
  }

  // Search contacts by name or phone number
  List<Contact> searchContacts(String query) {
    if (query.isEmpty) return _contacts;
    
    final lowercaseQuery = query.toLowerCase();
    return _contacts.where((contact) {
      final name = contact.displayName.toLowerCase();
      final phones = contact.phones.map((phone) => phone.number.toLowerCase()).join(' ');
      
      return name.contains(lowercaseQuery) || phones.contains(lowercaseQuery);
    }).toList();
  }

  // Get contact by phone number
  Contact? getContactByPhone(String phoneNumber) {
    try {
      return _contacts.firstWhere((contact) {
        return contact.phones.any((phone) => 
          phone.number.replaceAll(RegExp(r'[^\d]'), '') == 
          phoneNumber.replaceAll(RegExp(r'[^\d]'), '')
        );
      });
    } catch (e) {
      return null;
    }
  }

  // Get contact display name or phone number
  String getContactDisplayName(Contact contact) {
    if (contact.displayName.isNotEmpty) {
      return contact.displayName;
    }
    if (contact.phones.isNotEmpty) {
      return contact.phones.first.number;
    }
    return 'Unknown Contact';
  }

  // Get contact phone number
  String? getContactPhoneNumber(Contact contact) {
    if (contact.phones.isEmpty) return null;
    return contact.phones.first.number;
  }

  // Show contact picker dialog
  Future<List<Contact>?> showContactPicker(
    BuildContext context, {
    String title = 'Select Contacts',
    bool multiSelect = true,
  }) async {
    if (!_permissionGranted) {
      final granted = await requestPermissionAndLoadContacts();
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contacts permission is required to select contacts'),
          ),
        );
        return null;
      }
    }

    List<Contact> selectedContacts = [];
    
    return showDialog<List<Contact>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: Column(
              children: [
                // Search field
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search contacts...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (query) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 16),
                // Contacts list
                Expanded(
                  child: ListView.builder(
                    itemCount: _contacts.length,
                    itemBuilder: (context, index) {
                      final contact = _contacts[index];
                      final isSelected = selectedContacts.contains(contact);
                      
                      return CheckboxListTile(
                        title: Text(getContactDisplayName(contact)),
                        subtitle: Text(getContactPhoneNumber(contact) ?? 'No phone'),
                        value: isSelected,
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              if (multiSelect) {
                                selectedContacts.add(contact);
                              } else {
                                selectedContacts = [contact];
                              }
                            } else {
                              selectedContacts.remove(contact);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedContacts.isEmpty 
                  ? null 
                  : () => Navigator.pop(context, selectedContacts),
              child: Text(multiSelect 
                  ? 'Select (${selectedContacts.length})' 
                  : 'Select'),
            ),
          ],
        ),
      ),
    );
  }
}

