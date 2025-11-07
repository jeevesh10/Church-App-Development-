import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../core/utils/file_store.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';

class FilesPage extends StatefulWidget {
  const FilesPage({Key? key}) : super(key: key);

  @override
  State<FilesPage> createState() => _FilesPageState();
}

class _FilesPageState extends State<FilesPage> {
  FileTypeGroup? _selectedCategory;
  List<StoredFile> _displayedFiles = [];

  @override
  void initState() {
    super.initState();
    _updateDisplayedFiles();
  }

  void _updateDisplayedFiles() {
    if (_selectedCategory == null) {
      _displayedFiles = FileStore.instance.recentFiles();
    } else {
      _displayedFiles = FileStore.instance.getFilesByCategory(_selectedCategory!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
        statusText: 'Files',
        actionIconPath: '', // hide action menu on Files page
        onActionTap: () {},
        backgroundColor: appTheme.whiteCustom,
      ),
      backgroundColor: appTheme.white_A700,
      body: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Files & Documents',
              style: TextStyleHelper.instance.headline32BoldAlmarai,
            ),
            SizedBox(height: 24.h),
            _buildFileCategories(context),
            SizedBox(height: 24.h),
            _buildFileList(context),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFileDialog(context),
        backgroundColor: const Color(0xFF2E6AFE),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildFileCategories(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: FileStore.instance.notifier,
      builder: (context, _, __) {
        final categoryCounts = FileStore.instance.getCategoryCounts();
        final categories = [
          {
            'title': 'Documents',
            'icon': Icons.description,
            'color': const Color(0xFF2E6AFE),
            'count': categoryCounts[FileTypeGroup.document] ?? 0,
            'type': FileTypeGroup.document,
          },
          {
            'title': 'Images',
            'icon': Icons.image,
            'color': const Color(0xFF00C48C),
            'count': categoryCounts[FileTypeGroup.image] ?? 0,
            'type': FileTypeGroup.image,
          },
          {
            'title': 'Audio',
            'icon': Icons.audiotrack,
            'color': const Color(0xFFFF6B6B),
            'count': categoryCounts[FileTypeGroup.audio] ?? 0,
            'type': FileTypeGroup.audio,
          },
          {
            'title': 'Videos',
            'icon': Icons.videocam,
            'color': const Color(0xFFFFA726),
            'count': categoryCounts[FileTypeGroup.video] ?? 0,
            'type': FileTypeGroup.video,
          },
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Categories',
                  style: TextStyleHelper.instance.title18RegularSFUIText,
                ),
                if (_selectedCategory != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedCategory = null;
                        _updateDisplayedFiles();
                      });
                    },
                    child: Text(
                      'Show All',
                      style: TextStyleHelper.instance.body14RegularActor.copyWith(
                        color: const Color(0xFF2E6AFE),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 16.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.h,
                mainAxisSpacing: 16.h,
                childAspectRatio: 1.5,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = _selectedCategory == category['type'];
                return GestureDetector(
                  onTap: () => _handleCategoryTap(context, category['type'] as FileTypeGroup),
                  child: _buildCategoryCard(
                    category['title'] as String,
                    category['icon'] as IconData,
                    category['color'] as Color,
                    category['count'] as int,
                    isSelected: isSelected,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryCard(String title, IconData icon, Color color, int count, {bool isSelected = false}) {
    return Container(
      padding: EdgeInsets.all(16.h),
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.1) : appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(12.h),
        border: isSelected ? Border.all(color: color, width: 2.h) : null,
        boxShadow: [
          BoxShadow(
            color: appTheme.black_900.withOpacity(0.05),
            blurRadius: 10.h,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32.h),
          SizedBox(height: 8.h),
          Text(
            title,
            style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
              color: isSelected ? color : appTheme.black_900,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '$count files',
            style: TextStyleHelper.instance.body12RegularActor.copyWith(
              color: isSelected ? color : appTheme.blue_gray_300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileList(BuildContext context) {
    return Expanded(
      child: ValueListenableBuilder<int>(
        valueListenable: FileStore.instance.notifier,
        builder: (context, _, __) {
          _updateDisplayedFiles();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedCategory == null ? 'Recent Files' : '${_selectedCategory!.name.toUpperCase()} Files',
                    style: TextStyleHelper.instance.title18RegularSFUIText,
                  ),
                  if (_displayedFiles.isNotEmpty)
                    Text(
                      '${_displayedFiles.length} files',
                      style: TextStyleHelper.instance.body12RegularActor.copyWith(
                        color: appTheme.blue_gray_300,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: _displayedFiles.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        itemCount: _displayedFiles.length,
                        separatorBuilder: (context, index) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final file = _displayedFiles[index];
                          return _buildFileItem(
                            context,
                            file,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _selectedCategory == null ? Icons.folder_open : Icons.folder,
            size: 64.h,
            color: appTheme.blue_gray_300,
          ),
          SizedBox(height: 16.h),
          Text(
            _selectedCategory == null ? 'No files uploaded yet' : 'No ${_selectedCategory!.name.toLowerCase()} files',
            style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
              color: appTheme.blue_gray_300,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            _selectedCategory == null 
                ? 'Tap the + button to upload your first file'
                : 'Upload some ${_selectedCategory!.name.toLowerCase()} files to see them here',
            style: TextStyleHelper.instance.body14RegularActor.copyWith(
              color: appTheme.blue_gray_300,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFileItem(BuildContext context, StoredFile file) {
    return GestureDetector(
      onTap: () => _openFile(context, file),
      child: Container(
        padding: EdgeInsets.all(16.h),
        decoration: BoxDecoration(
          color: appTheme.whiteCustom,
          borderRadius: BorderRadius.circular(12.h),
          boxShadow: [
            BoxShadow(
              color: appTheme.black_900.withOpacity(0.05),
              blurRadius: 10.h,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48.h,
              height: 48.h,
              decoration: BoxDecoration(
                color: file.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.h),
              ),
              child: Icon(file.icon, color: file.color, size: 24.h),
            ),
            SizedBox(width: 16.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.displayName,
                    style: TextStyleHelper.instance.title16BoldAlmarai,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Text(
                        file.typeLabel,
                        style: TextStyleHelper.instance.body12RegularActor.copyWith(
                          color: appTheme.blue_gray_300,
                        ),
                      ),
                      Text(
                        ' • ',
                        style: TextStyleHelper.instance.body12RegularActor.copyWith(
                          color: appTheme.blue_gray_300,
                        ),
                      ),
                      Text(
                        file.formattedSize,
                        style: TextStyleHelper.instance.body12RegularActor.copyWith(
                          color: appTheme.blue_gray_300,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    file.relativeTime,
                    style: TextStyleHelper.instance.body12RegularActor.copyWith(
                      color: appTheme.blue_gray_300,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: appTheme.blue_gray_300,
                size: 20.h,
              ),
              onSelected: (value) {
                _handleFileAction(context, value, file);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'open',
                  child: Text('Open'),
                ),
                const PopupMenuItem(
                  value: 'share',
                  child: Text('Share'),
                ),
                const PopupMenuItem(
                  value: 'rename',
                  child: Text('Rename'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddFileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add File'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose file type to upload:'),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFileTypeButton(
                  context,
                  Icons.image,
                  'Image',
                  () => FileStore.instance.pickAndAdd(context, allowed: FileTypeGroup.image),
                ),
                _buildFileTypeButton(
                  context,
                  Icons.audiotrack,
                  'Audio',
                  () => FileStore.instance.pickAndAdd(context, allowed: FileTypeGroup.audio),
                ),
                _buildFileTypeButton(
                  context,
                  Icons.videocam,
                  'Video',
                  () => FileStore.instance.pickAndAdd(context, allowed: FileTypeGroup.video),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFileTypeButton(
                  context,
                  Icons.description,
                  'Document',
                  () => FileStore.instance.pickAndAdd(context, allowed: FileTypeGroup.document),
                ),
                _buildFileTypeButton(
                  context,
                  Icons.folder,
                  'Any File',
                  () => FileStore.instance.pickAndAdd(context, allowed: FileTypeGroup.any),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildFileTypeButton(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.h),
        decoration: BoxDecoration(
          color: const Color(0xFF2E6AFE).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.h),
          border: Border.all(color: const Color(0xFF2E6AFE).withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF2E6AFE), size: 24.h),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyleHelper.instance.body12RegularActor.copyWith(
                color: const Color(0xFF2E6AFE),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Picker and upload are implemented in FileStore

  void _handleCategoryTap(BuildContext context, FileTypeGroup category) {
    setState(() {
      _selectedCategory = category;
      _updateDisplayedFiles();
    });
  }

  void _openFile(BuildContext context, StoredFile file) async {
    try {
      await FileStore.instance.openFile(file);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open file: $e')),
        );
      }
    }
  }

  void _handleFileAction(BuildContext context, String action, StoredFile file) {
    switch (action) {
      case 'open':
        _openFile(context, file);
        break;
      case 'share':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sharing ${file.displayName}...')),
        );
        break;
      case 'rename':
        _showRenameDialog(context, file);
        break;
      case 'delete':
        _showDeleteConfirmation(context, file);
        break;
    }
  }

  void _showRenameDialog(BuildContext context, StoredFile file) {
    final controller = TextEditingController(text: file.displayName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename File'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter new file name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // In a real app, you would update the file name
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Renamed to ${controller.text}')),
              );
              Navigator.pop(context);
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, StoredFile file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File'),
        content: Text('Are you sure you want to delete "${file.displayName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              FileStore.instance.deleteFile(file);
              setState(() {
                _updateDisplayedFiles();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${file.displayName} deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return CustomBottomNavigationBar(
      bottomBarItems: [
        CustomBottomNavigationItem(
          title: 'Home',
          routeName: AppRoutes.activityOverviewScreenInitialPage,
          activeIconData: Icons.home,
          inactiveIconData: Icons.home_outlined,
        ),
        CustomBottomNavigationItem(
          activeIcon: ImageConstant.imgMenuIconsBlueGray300,
          inactiveIcon: ImageConstant.imgMenuIconsBlueGray300,
          title: 'Calendar',
          routeName: 'calendar_page',
        ),
        CustomBottomNavigationItem(
          activeIcon: ImageConstant.imgMenuIconsBlueGray30032x32,
          inactiveIcon: ImageConstant.imgMenuIconsBlueGray30032x32,
          title: 'Chat',
          routeName: 'chat_page',
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.settings,
          inactiveIconData: Icons.settings_outlined,
          title: 'Settings',
          routeName: 'settings_page',
        ),
      ],
      selectedIndex: 0, // Files page is not in bottom nav, so default to Home
      onChanged: (index) {
        switch (index) {
          case 0:
            NavigatorService.popAndPushNamed(AppRoutes.activityOverviewScreenInitialPage);
            break;
          case 1:
            NavigatorService.popAndPushNamed(AppRoutes.calendarPage);
            break;
          case 2:
            NavigatorService.popAndPushNamed(AppRoutes.chatPage);
            break;
          case 3:
            NavigatorService.popAndPushNamed(AppRoutes.settingsPage);
            break;
        }
      },
      backgroundImage: null,
    );
  }
}