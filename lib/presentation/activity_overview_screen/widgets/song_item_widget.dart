import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_image_view.dart';
import '../models/song_item_model.dart';

class SongItemWidget extends StatelessWidget {
  final SongItemModel songItemModel;

  SongItemWidget({Key? key, required this.songItemModel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomImageView(
          imagePath: songItemModel.image,
          height: 142.h,
          width: 142.h,
          radius: BorderRadius.circular(8.h),
        ),
        SizedBox(height: 10.h),
        Text(
          songItemModel.title ?? '',
          style: TextStyleHelper.instance.body14ExtraBoldAvenir.copyWith(
            height: 1.36,
          ),
        ),
        Text(
          songItemModel.artist ?? '',
          style: TextStyleHelper.instance.body12ExtraBoldAvenir.copyWith(
            height: 1.33,
          ),
        ),
      ],
    );
  }
}
