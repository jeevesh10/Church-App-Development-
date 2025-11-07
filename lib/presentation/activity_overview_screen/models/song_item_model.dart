import '../../../core/app_export.dart';

class SongItemModel extends Equatable {
  SongItemModel({this.image, this.title, this.artist, this.id}) {
    image = image ?? ImageConstant.imgRectangle2;
    title = title ?? 'No Pressure';
    artist = artist ?? 'Sarkodie';
    id = id ?? '';
  }

  String? image;
  String? title;
  String? artist;
  String? id;

  SongItemModel copyWith({
    String? image,
    String? title,
    String? artist,
    String? id,
  }) {
    return SongItemModel(
      image: image ?? this.image,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      id: id ?? this.id,
    );
  }

  @override
  List<Object?> get props => [image, title, artist, id];
}
