import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';

class SignupSheetPage extends StatelessWidget {
  const SignupSheetPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final openings = [
      {'position': 'Lead Vocal', 'date': 'Sun 9:00 AM'},
      {'position': 'Acoustic', 'date': 'Sun 9:00 AM'},
      {'position': 'Bass', 'date': 'Sun 9:00 AM'},
    ];

    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
        statusText: 'Signup Sheet',
        actionIconPath: ImageConstant.imgSearch,
        onActionTap: () {},
        backgroundColor: appTheme.whiteCustom,
      ),
      backgroundColor: appTheme.white_A700,
      body: ListView.separated(
        padding: EdgeInsets.all(16.h),
        itemBuilder: (context, index) {
          final open = openings[index];
          return Container(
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(open['position'] as String, style: TextStyleHelper.instance.title16BoldAlmarai),
                      SizedBox(height: 4.h),
                      Text(
                        open['date'] as String,
                        style: TextStyleHelper.instance.body12RegularActor.copyWith(color: appTheme.blue_gray_300),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2E6AFE)),
                  child: Text('Sign Up'),
                ),
              ],
            ),
          );
        },
        separatorBuilder: (_, __) => SizedBox(height: 12.h),
        itemCount: openings.length,
      ),
    );
  }
}



