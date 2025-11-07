import '../../../core/app_export.dart';
import './song_item_model.dart';

class ActivityOverviewModel extends Equatable {
  ActivityOverviewModel({this.songList}) {
    songList =
        songList ??
        [
          SongItemModel(
            image: ImageConstant.imgRectangle2,
            title: 'No Pressure',
            artist: 'Sarkodie',
          ),
          SongItemModel(
            image: ImageConstant.imgRectangle2,
            title: 'No Pressure',
            artist: 'Sarkodie',
          ),
          SongItemModel(
            image: ImageConstant.imgRectangle2142x142,
            title: 'No Pressure',
            artist: 'Sarkodie',
          ),
        ];
  }

  List<SongItemModel>? songList;

  ActivityOverviewModel copyWith({List<SongItemModel>? songList}) {
    return ActivityOverviewModel(songList: songList ?? this.songList);
  }

  @override
  List<Object?> get props => [songList];
}
