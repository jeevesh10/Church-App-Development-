# Group Sharing Implementation Guide

## Overview
This document outlines the changes needed to implement group sharing for Notes, Files, Calendar Events, and Time Slots pages.

## Models Updated ✅
All models have been updated with:
- `groupCode` (String?) - Links item to a group
- `createdBy` (String?) - Tracks who created the item

Updated models:
- ✅ TaskModel
- ✅ NoteModel  
- ✅ StoredFile
- ✅ TimeSlotModel
- ✅ CalendarEventStore (events)

## Stores Updated ✅
All stores have new methods:
- `getVisibleItems(currentUser, memberGroupCodes)` - Returns personal + group items user can see
- `getGroupItems(groupCode)` - Returns items for specific group

## UI Pages to Update

### 1. Notes Page (`lib/presentation/notes_page/notes_page.dart`)

#### Add import:
```dart
import '../../core/utils/group_store.dart';
```

#### Update _buildNotesList method:
```dart
Widget _buildNotesList(BuildContext context) {
  final currentUser = ProfileService.instance.userEmail;
  final memberGroupCodes = GroupStore.instance.getUserGroupCodes(currentUser);
  final list = NoteStore.instance.getVisibleNotes(currentUser, memberGroupCodes);
  // ... rest of method
}
```

#### Update _buildNoteItem to show group indicator:
Add after the category chip:
```dart
if (note.groupCode != null) ...[
  SizedBox(width: 8.h),
  Container(
    padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 4.h),
    decoration: BoxDecoration(
      color: const Color(0xFF2E6AFE).withOpacity(0.1),
      borderRadius: BorderRadius.circular(12.h),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.group, size: 14.h, color: const Color(0xFF2E6AFE)),
        SizedBox(width: 4.h),
        Text(
          GroupStore.instance.byCode(note.groupCode!)?.name ?? 'Group',
          style: TextStyleHelper.instance.body12RegularActor.copyWith(
            color: const Color(0xFF2E6AFE),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  ),
],
```

#### Update _showAddNoteDialog:
Add group selection dropdown similar to tasks:
```dart
void _showAddNoteDialog(BuildContext context) {
  // ... existing controllers
  final currentUser = ProfileService.instance.userEmail;
  final adminGroups = GroupStore.instance.getUserAdminGroups(currentUser);
  String? selectedGroupCode;
  
  // In the dialog content, add after category dropdown:
  if (adminGroups.isNotEmpty) ...[
    SizedBox(height: 16.h),
    DropdownButtonFormField<String?>(
      value: selectedGroupCode,
      decoration: const InputDecoration(
        labelText: 'Assign to Group (Optional)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.group),
      ),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('Personal Note'),
        ),
        ...adminGroups.map((group) => DropdownMenuItem<String?>(
          value: group.code,
          child: Text(group.name),
        )),
      ],
      onChanged: (value) {
        setState(() {
          selectedGroupCode = value;
        });
      },
    ),
  ],
  
  // Update addNote call:
  NoteStore.instance.addNote(
    title: titleController.text.trim(),
    content: contentController.text.trim(),
    category: selectedCategory,
    groupCode: selectedGroupCode,
    createdBy: currentUser,
  );
}
```

---

### 2. Files Page (`lib/presentation/files_page/files_page.dart`)

#### Add import:
```dart
import '../../core/utils/group_store.dart';
```

#### Update file listing to use visible files:
```dart
final currentUser = ProfileService.instance.userEmail;
final memberGroupCodes = GroupStore.instance.getUserGroupCodes(currentUser);
final files = FileStore.instance.getVisibleFiles(currentUser, memberGroupCodes);
```

#### Update file picker dialog:
Add group selection option when admin selects file to upload:
```dart
void _showFileTypeDialog(BuildContext context) {
  final currentUser = ProfileService.instance.userEmail;
  final adminGroups = GroupStore.instance.getUserAdminGroups(currentUser);
  String? selectedGroupCode;
  
  // Show dialog with group dropdown if user is admin
  // Then pass groupCode to pickAndAdd:
  FileStore.instance.pickAndAdd(
    context,
    allowed: selectedFileType,
    groupCode: selectedGroupCode,
    createdBy: currentUser,
  );
}
```

#### Show group indicator on file items:
Add group badge in file list item:
```dart
if (file.groupCode != null)
  Container(
    padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 2.h),
    decoration: BoxDecoration(
      color: const Color(0xFF2E6AFE),
      borderRadius: BorderRadius.circular(10.h),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.group, size: 12.h, color: Colors.white),
        SizedBox(width: 4.h),
        Text(
          GroupStore.instance.byCode(file.groupCode!)?.name ?? 'Group',
          style: TextStyle(color: Colors.white, fontSize: 10),
        ),
      ],
    ),
  ),
```

---

### 3. Calendar Page (`lib/presentation/calendar_page/calendar_page.dart`)

#### Add import:
```dart
import '../../core/utils/group_store.dart';
```

#### Update event retrieval:
```dart
final currentUser = ProfileService.instance.userEmail;
final memberGroupCodes = GroupStore.instance.getUserGroupCodes(currentUser);
final events = CalendarEventStore.instance.getVisibleEvents(currentUser, memberGroupCodes);
```

#### Update addEvent dialog:
Add group selection for admins:
```dart
void _showAddEventDialog(BuildContext context, DateTime selectedDate) {
  // ... existing controllers
  final currentUser = ProfileService.instance.userEmail;
  final adminGroups = GroupStore.instance.getUserAdminGroups(currentUser);
  String? selectedGroupCode;
  
  // Add dropdown in dialog
  if (adminGroups.isNotEmpty) ...[
    DropdownButtonFormField<String?>(
      value: selectedGroupCode,
      decoration: const InputDecoration(
        labelText: 'Assign to Group (Optional)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.group),
      ),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('Personal Event'),
        ),
        ...adminGroups.map((group) => DropdownMenuItem<String?>(
          value: group.code,
          child: Text(group.name),
        )),
      ],
      onChanged: (value) {
        setState(() {
          selectedGroupCode = value;
        });
      },
    ),
  ],
  
  // Update addEvent call:
  CalendarEventStore.instance.addEvent(
    date: selectedDate,
    title: titleController.text.trim(),
    time: timeController.text.trim(),
    location: locationController.text.trim(),
    groupCode: selectedGroupCode,
    createdBy: currentUser,
  );
}
```

#### Show group indicator on events:
Add group badge in event list:
```dart
if (event['groupCode'] != null)
  Container(
    padding: EdgeInsets.symmetric(horizontal: 6.h, vertical: 2.h),
    decoration: BoxDecoration(
      color: const Color(0xFF2E6AFE),
      borderRadius: BorderRadius.circular(8.h),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.group, size: 12.h, color: Colors.white),
        SizedBox(width: 4.h),
        Text(
          GroupStore.instance.byCode(event['groupCode'])?.name ?? 'Group',
          style: TextStyle(color: Colors.white, fontSize: 10),
        ),
      ],
    ),
  ),
```

---

### 4. Time Slots Page (`lib/presentation/time_slots_page/time_slots_page.dart`)

#### Add import:
```dart
import '../../core/utils/group_store.dart';
```

#### Update time slot listing:
```dart
final currentUser = ProfileService.instance.userEmail;
final memberGroupCodes = GroupStore.instance.getUserGroupCodes(currentUser);
final timeSlots = TimeSlotStore.instance.getVisibleTimeSlots(currentUser, memberGroupCodes);
```

#### Update addTimeSlot dialog:
Add group selection for admins (same pattern as above)

#### Show group indicator:
Add group badge in time slot list item (same pattern as above)

---

## Key Features Implemented

### ✅ Data Layer
1. All models have `groupCode` and `createdBy` fields
2. All stores have visibility filtering methods
3. GroupStore has helper methods to get user's groups

### 🔄 UI Layer (In Progress)
1. ✅ Tasks page - Complete with group selection and indicators
2. ⏳ Notes page - Follow guide above
3. ⏳ Files page - Follow guide above  
4. ⏳ Calendar page - Follow guide above
5. ⏳ Time Slots page - Follow guide above

## Testing Checklist

After implementing UI changes:

1. **Create group as admin**
   - Navigate to Chat > Create Group
   - Note the group code

2. **Test Task Creation**
   - ✅ Admin can create personal task (no group selected)
   - ✅ Admin can create group task (group selected)
   - ✅ Group members can see group tasks
   - ✅ Group indicator shows on group tasks

3. **Test Notes** (repeat for each feature)
   - [ ] Admin can create personal note
   - [ ] Admin can create group note
   - [ ] Group members can see group notes
   - [ ] Group indicator visible

4. **Test Files**
   - [ ] Admin can upload personal file
   - [ ] Admin can upload group file
   - [ ] Group members can see group files
   - [ ] Group indicator visible

5. **Test Calendar Events**
   - [ ] Admin can create personal event
   - [ ] Admin can create group event
   - [ ] Group members can see group events
   - [ ] Group indicator visible

6. **Test Time Slots**
   - [ ] Admin can create personal time slot
   - [ ] Admin can create group time slot
   - [ ] Group members can see group time slots
   - [ ] Group indicator visible

7. **Test Multi-Group Scenarios**
   - [ ] User in multiple groups sees items from all their groups
   - [ ] Each item clearly shows which group it belongs to
   - [ ] Personal items remain private

## Notes for Developer

- Only **group admins** can create group items
- All **group members** can view group items
- Personal items (groupCode = null) are always private to creator
- Users in multiple groups will see items from all their groups
- The group indicator clearly shows which group each item belongs to
