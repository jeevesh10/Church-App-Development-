import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';

class ScheduleMatrixPage extends StatelessWidget {
  const ScheduleMatrixPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final positions = ['Lead Vocal', 'Acoustic', 'Drums', 'Keys'];
    final people = ['Alex', 'Sam', 'Jamie', 'Taylor'];

    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
        username: ProfileService.instance.userEmail,
        statusText: 'Schedule Matrix',
        actionIconPath: ImageConstant.imgSearch,
        onActionTap: () {},
        backgroundColor: appTheme.whiteCustom,
      ),
      backgroundColor: appTheme.white_A700,
      body: Padding(
        padding: EdgeInsets.all(16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF2E6AFE)),
                  child: Text('Auto-Schedule'),
                ),
                SizedBox(width: 8.h),
                OutlinedButton(
                  onPressed: () {},
                  child: Text('Filter: Available'),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Container(
                  padding: EdgeInsets.all(12.h),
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
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text('Position')),
                      ...people.map((p) => DataColumn(label: Text(p))).toList(),
                    ],
                    rows: positions.map((pos) {
                      return DataRow(
                        cells: [
                          DataCell(Text(pos)),
                          ...people
                              .map((p) => DataCell(_slot(context, pos, p)))
                              .toList(),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slot(BuildContext context, String position, String person) {
    return Row(
      children: [
        Checkbox(value: person.hashCode % 2 == 0, onChanged: (_) {}),
        Icon(Icons.info_outline, size: 16.h, color: appTheme.blue_gray_300),
      ],
    );
  }
}
