import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({Key? key}) : super(key: key);

  @override
  _PersonalInfoPageState createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'John Doe');
  final _emailController = TextEditingController(text: 'john.doe@example.com');
  final _phoneController = TextEditingController(text: '+1 (555) 123-4567');
  final _addressController =
      TextEditingController(text: '123 Church Street, City, State 12345');
  final _bioController =
      TextEditingController(text: 'Member of the church community');

  String _selectedGender = 'Male';
  DateTime _selectedDate = DateTime(1990, 1, 1);
  bool _isEditing = false;
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
        statusText: 'Personal Information',
        actionIconPath: ImageConstant.imgMoreHoriz,
        onActionTap: () {
          NavigatorService.pushNamed(AppRoutes.profilePage);
        },
        backgroundColor: appTheme.whiteCustom,
      ),
      backgroundColor: appTheme.white_A700,
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.h),
          child: Column(
            children: [
              _buildProfileImageSection(),
              SizedBox(height: 24.h),
              _buildPersonalInfoForm(),
              SizedBox(height: 24.h),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildProfileImageSection() {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 120.h,
              width: 120.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Color(0xFF2E6AFE),
                  width: 3.h,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(60.h),
                child: _profileImagePath != null
                    ? Image.file(
                        File(_profileImagePath!),
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        ImageConstant.imgEllipse1,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: _changeProfileImage,
                child: Container(
                  height: 36.h,
                  width: 36.h,
                  decoration: BoxDecoration(
                    color: Color(0xFF2E6AFE),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: appTheme.whiteCustom,
                      width: 2.h,
                    ),
                  ),
                  child: Icon(
                    Icons.camera_alt,
                    color: appTheme.whiteCustom,
                    size: 18.h,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Text(
          'Tap to change profile picture',
          style: TextStyleHelper.instance.body12RegularActor.copyWith(
            color: appTheme.blue_gray_300,
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Details',
            style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
              fontWeight: FontWeight.w700,
              color: Color(0xFF2E6AFE),
            ),
          ),
          SizedBox(height: 16.h),
          _buildInputField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person_outline,
            enabled: _isEditing,
          ),
          SizedBox(height: 16.h),
          _buildInputField(
            controller: _emailController,
            label: 'Email Address',
            icon: Icons.email_outlined,
            enabled: _isEditing,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: 16.h),
          _buildInputField(
            controller: _phoneController,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
            enabled: _isEditing,
            keyboardType: TextInputType.phone,
          ),
          SizedBox(height: 16.h),
          _buildDateField(),
          SizedBox(height: 16.h),
          _buildGenderField(),
          SizedBox(height: 16.h),
          _buildInputField(
            controller: _addressController,
            label: 'Address',
            icon: Icons.location_on_outlined,
            enabled: _isEditing,
            maxLines: 2,
          ),
          SizedBox(height: 16.h),
          _buildInputField(
            controller: _bioController,
            label: 'Bio',
            icon: Icons.info_outline,
            enabled: _isEditing,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool enabled = true,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(12.h),
        border: Border.all(
          color: enabled
              ? Color(0xFF2E6AFE).withOpacity(0.2)
              : appTheme.blue_gray_300.withOpacity(0.2),
          width: 1.h,
        ),
      ),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: TextStyleHelper.instance.body14RegularActor,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyleHelper.instance.body12RegularActor.copyWith(
            color: appTheme.blue_gray_300,
          ),
          prefixIcon: Icon(
            icon,
            color: Color(0xFF2E6AFE),
            size: 20.h,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.h,
            vertical: 12.h,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDateField() {
    return GestureDetector(
      onTap: _isEditing ? _selectDate : null,
      child: Container(
        height: 56.h,
        decoration: BoxDecoration(
          color: appTheme.whiteCustom,
          borderRadius: BorderRadius.circular(12.h),
          border: Border.all(
            color: _isEditing
                ? Color(0xFF2E6AFE).withOpacity(0.2)
                : appTheme.blue_gray_300.withOpacity(0.2),
            width: 1.h,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.h),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: Color(0xFF2E6AFE),
                size: 20.h,
              ),
              SizedBox(width: 12.h),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date of Birth',
                      style:
                          TextStyleHelper.instance.body12RegularActor.copyWith(
                        color: appTheme.blue_gray_300,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      style: TextStyleHelper.instance.body14RegularActor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderField() {
    return Container(
      decoration: BoxDecoration(
        color: appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(12.h),
        border: Border.all(
          color: _isEditing
              ? Color(0xFF2E6AFE).withOpacity(0.2)
              : appTheme.blue_gray_300.withOpacity(0.2),
          width: 1.h,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.h),
        child: Row(
          children: [
            Icon(
              Icons.person_outline,
              color: Color(0xFF2E6AFE),
              size: 20.h,
            ),
            SizedBox(width: 12.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gender',
                    style: TextStyleHelper.instance.body12RegularActor.copyWith(
                      color: appTheme.blue_gray_300,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedGender,
                      isExpanded: true,
                      style: TextStyleHelper.instance.body14RegularActor,
                      items: ['Male', 'Female', 'Other'].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: _isEditing
                          ? (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  _selectedGender = newValue;
                                });
                              }
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isEditing ? _saveChanges : _toggleEdit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2E6AFE),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.h),
              ),
              padding: EdgeInsets.symmetric(vertical: 16.h),
            ),
            child: Text(
              _isEditing ? 'Save Changes' : 'Edit Profile',
              style: TextStyleHelper.instance.body12BoldAlmarai.copyWith(
                fontSize: 14.fSize,
                color: appTheme.whiteCustom,
              ),
            ),
          ),
        ),
        if (_isEditing) ...[
          SizedBox(width: 12.h),
          Expanded(
            child: OutlinedButton(
              onPressed: _cancelEdit,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Color(0xFF2E6AFE)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.h),
                ),
                padding: EdgeInsets.symmetric(vertical: 16.h),
              ),
              child: Text(
                'Cancel',
                style: TextStyleHelper.instance.body12BoldAlmarai.copyWith(
                  fontSize: 14.fSize,
                  color: Color(0xFF2E6AFE),
                ),
              ),
            ),
          ),
        ],
      ],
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
          activeIconData: Icons.calendar_today,
          inactiveIconData: Icons.calendar_today_outlined,
          title: 'Calendar',
          routeName: AppRoutes.calendarPage,
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.smart_toy,
          inactiveIconData: Icons.smart_toy_outlined,
          title: 'Chat',
          routeName: AppRoutes.chatPage,
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.settings,
          inactiveIconData: Icons.settings_outlined,
          title: 'Settings',
          routeName: AppRoutes.settingsPage,
        ),
      ],
      selectedIndex: 0,
      onChanged: (index) {
        switch (index) {
          case 0:
            NavigatorService.popAndPushNamed(
                AppRoutes.activityOverviewScreenInitialPage);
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

  void _changeProfileImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _profileImagePath = result.files.single.path;
        });

        // Save the image path to shared preferences
        await _saveProfileImagePath(_profileImagePath!);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile picture updated successfully!'),
            backgroundColor: Color(0xFF2E6AFE),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting image: $e'),
          backgroundColor: Color(0xFFFF4842),
        ),
      );
    }
  }

  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = true;
    });
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
    });
    // Reload saved data instead of resetting to defaults
    _loadProfileData();
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isEditing = false;
      });
      _saveProfileData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Color(0xFF2E6AFE),
        ),
      );
    }
  }

  Future<void> _loadProfileData() async {
    try {
      await ProfileService.instance.loadProfileData();
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Load profile image path
      _profileImagePath = ProfileService.instance.profileImagePath;

      // Load other profile data
      _nameController.text = ProfileService.instance.userName;
      _emailController.text = ProfileService.instance.userEmail;
      _phoneController.text = ProfileService.instance.userPhone;
      _addressController.text = prefs.getString('profile_address') ??
          '123 Church Street, City, State 12345';
      _bioController.text =
          prefs.getString('profile_bio') ?? 'Member of the church community';
      _selectedGender = prefs.getString('profile_gender') ?? 'Male';

      // Load date of birth
      String? dateString = prefs.getString('profile_dob');
      if (dateString != null) {
        _selectedDate = DateTime.parse(dateString);
      }

      setState(() {});
    } catch (e) {
      print('Error loading profile data: $e');
    }
  }

  Future<void> _saveProfileData() async {
    try {
      await ProfileService.instance.saveProfileData(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        imagePath: _profileImagePath,
      );
      
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_address', _addressController.text);
      await prefs.setString('profile_bio', _bioController.text);
      await prefs.setString('profile_gender', _selectedGender);
      await prefs.setString('profile_dob', _selectedDate.toIso8601String());
    } catch (e) {
      print('Error saving profile data: $e');
    }
  }

  Future<void> _saveProfileImagePath(String imagePath) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', imagePath);
    } catch (e) {
      print('Error saving profile image path: $e');
    }
  }
}
