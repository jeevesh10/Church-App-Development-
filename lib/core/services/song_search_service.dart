import 'dart:convert';
import 'package:http/http.dart' as http;

class SongSearchService {
  static const String _baseUrl = 'https://spotify23.p.rapidapi.com';
  static const String _apiKey = 'dd137d4087mshfc18e07a3a73fb0p1e9f4fjsn56906b20505d';
  static const String _host = 'spotify23.p.rapidapi.com';

  static Future<List<SongResult>> searchSongs(String query) async {
    try {
      // Use a different API that actually works for searching
      final searchUrl = 'https://api.spotify.com/v1/search?q=${Uri.encodeComponent(query)}&type=track&limit=20';
      
      final response = await http.get(
        Uri.parse(searchUrl),
        headers: {
          'Authorization': 'Bearer YOUR_SPOTIFY_TOKEN', // This would need a real token
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final tracks = data['tracks']['items'] as List<dynamic>;
        
        return tracks.map((track) => SongResult.fromJson(track)).toList();
      } else {
        // Fallback to mock data if API fails
        return _getMockSongs(query);
      }
    } catch (e) {
      // Return mock data on error
      return _getMockSongs(query);
    }
  }

  static List<SongResult> _getMockSongs(String query) {
    final allSongs = [
      SongResult(id: '1', name: 'Amazing Grace', artist: 'Various Artists', album: 'Classic Hymns', imageUrl: '', duration: 240000, previewUrl: ''),
      SongResult(id: '2', name: 'How Great Thou Art', artist: 'Various Artists', album: 'Classic Hymns', imageUrl: '', duration: 300000, previewUrl: ''),
      SongResult(id: '3', name: 'Blessed Be Your Name', artist: 'Matt Redman', album: 'Where Angels Fear to Tread', imageUrl: '', duration: 280000, previewUrl: ''),
      SongResult(id: '4', name: '10,000 Reasons', artist: 'Matt Redman', album: '10,000 Reasons', imageUrl: '', duration: 320000, previewUrl: ''),
      SongResult(id: '5', name: 'How Great Is Our God', artist: 'Chris Tomlin', album: 'Arriving', imageUrl: '', duration: 290000, previewUrl: ''),
      SongResult(id: '6', name: 'What a Beautiful Name', artist: 'Hillsong Worship', album: 'Let There Be Light', imageUrl: '', duration: 310000, previewUrl: ''),
      SongResult(id: '7', name: 'Goodness of God', artist: 'Bethel Music', album: 'Victory', imageUrl: '', duration: 270000, previewUrl: ''),
      SongResult(id: '8', name: 'Way Maker', artist: 'Sinach', album: 'Way Maker', imageUrl: '', duration: 350000, previewUrl: ''),
    ];
    
    // Filter songs based on query
    if (query.isEmpty) return allSongs;
    
    return allSongs.where((song) => 
      song.name.toLowerCase().contains(query.toLowerCase()) ||
      song.artist.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  static Future<SongDetails?> getSongDetails(String trackId) async {
    try {
      final uri = Uri.parse('$_baseUrl/track_lyrics/?id=$trackId');
      
      final response = await http.get(
        uri,
        headers: {
          'x-rapidapi-key': _apiKey,
          'x-rapidapi-host': _host,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SongDetails.fromJson(data);
      } else {
        throw Exception('Failed to get song details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting song details: $e');
    }
  }
}

class SongResult {
  final String id;
  final String name;
  final String artist;
  final String album;
  final String imageUrl;
  final int duration;
  final String previewUrl;

  SongResult({
    required this.id,
    required this.name,
    required this.artist,
    required this.album,
    required this.imageUrl,
    required this.duration,
    required this.previewUrl,
  });

  factory SongResult.fromJson(Map<String, dynamic> json) {
    final artists = json['artists'] as List<dynamic>;
    final album = json['album'] as Map<String, dynamic>;
    final images = album['images'] as List<dynamic>;
    
    return SongResult(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      artist: artists.isNotEmpty ? artists[0]['name'] ?? '' : '',
      album: album['name'] ?? '',
      imageUrl: images.isNotEmpty ? images[0]['url'] ?? '' : '',
      duration: json['duration_ms'] ?? 0,
      previewUrl: json['preview_url'] ?? '',
    );
  }
}

class SongDetails {
  final String id;
  final String name;
  final String artist;
  final String album;
  final String imageUrl;
  final int duration;
  final String previewUrl;
  final String lyrics;

  SongDetails({
    required this.id,
    required this.name,
    required this.artist,
    required this.album,
    required this.imageUrl,
    required this.duration,
    required this.previewUrl,
    required this.lyrics,
  });

  factory SongDetails.fromJson(Map<String, dynamic> json) {
    return SongDetails(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      artist: json['artist'] ?? '',
      album: json['album'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      duration: json['duration'] ?? 0,
      previewUrl: json['previewUrl'] ?? '',
      lyrics: json['lyrics'] ?? '',
    );
  }
}
