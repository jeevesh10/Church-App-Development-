import 'package:flutter/material.dart';

import '../core/app_export.dart';
import './custom_image_view.dart';

/**
 * CustomBottomNavigationBar - A customizable bottom navigation bar component
 *
 * Features:
 * - Support for icon and text combinations
 * - Active/inactive states with different styling
 * - Optional background image support
 * - Responsive design with SizeUtils
 * - Navigation routing support
 *
 * @param bottomBarItems - List of navigation items with icons, labels, and routes
 * @param selectedIndex - Currently selected tab index (default: 0)
 * @param onChanged - Callback function when tab is selected, provides index
 * @param backgroundImage - Optional background image path for the bottom bar
 */
class CustomBottomNavigationBar extends StatelessWidget {
  CustomBottomNavigationBar({
    Key? key,
    required this.bottomBarItems,
    required this.onChanged,
    this.selectedIndex = 0,
    this.backgroundImage,
  }) : super(key: key);

  /// List of bottom navigation bar items
  final List<CustomBottomNavigationItem> bottomBarItems;

  /// Currently selected tab index
  final int selectedIndex;

  /// Callback function triggered when a tab is selected
  final Function(int) onChanged;

  /// Optional background image path
  final String? backgroundImage;

  @override
  Widget build(BuildContext context) {
    // Remove decorative background image to keep bar clean and avoid overlapping UI
    return Container(
      width: double.infinity,
      decoration: null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.only(
              top: 8.h,
              right: 34.h,
              bottom: 8.h,
              left: 34.h,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                bottomBarItems.length,
                (index) => _buildBottomBarItem(
                  item: bottomBarItems[index],
                  isSelected: selectedIndex == index,
                  onTap: () => onChanged(index),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds individual bottom bar item widget
  Widget _buildBottomBarItem({
    required CustomBottomNavigationItem item,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.h),
      child: Padding(
        padding: EdgeInsets.all(4.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Render either a Material Icon or an image asset
            if (item.activeIconData != null || item.inactiveIconData != null)
              Icon(
                isSelected ? (item.activeIconData ?? item.inactiveIconData) : (item.inactiveIconData ?? item.activeIconData),
                size: isSelected ? 28.h : 26.h,
                color: isSelected ? const Color(0xFF353E4A) : appTheme.blue_gray_300,
              )
            else
              CustomImageView(
                imagePath: isSelected ? item.activeIcon : item.inactiveIcon,
                height: isSelected ? 32.h : 28.h,
                width: isSelected ? 32.h : 28.h,
              ),
            SizedBox(height: isSelected ? 3.h : 7.h),
            Text(
              item.title ?? "",
              style: TextStyleHelper.instance.label9RegularSourceSansPro
                  .copyWith(
                    color:
                        isSelected ? Color(0xFF353E4A) : appTheme.blue_gray_300,
                    height: 1.33,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Data model for bottom navigation bar items
class CustomBottomNavigationItem {
  CustomBottomNavigationItem({
    this.activeIcon = '',
    this.inactiveIcon = '',
    this.title,
    this.routeName,
    this.activeIconData,
    this.inactiveIconData,
  });

  /// Icon path for active state
  final String activeIcon;

  /// Icon path for inactive state
  final String inactiveIcon;

  /// Title text displayed below the icon
  final String? title;

  /// Route name for navigation
  final String? routeName;

  /// Optional Material icon data (used if provided instead of images)
  final IconData? activeIconData;
  final IconData? inactiveIconData;
}
