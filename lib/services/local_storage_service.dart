import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService extends ChangeNotifier {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  late SharedPreferences _prefs;
  Set<String> _likedVideos = {};
  List<String> _recentSearches = [];

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final likedList = _prefs.getStringList('liked_videos') ?? [];
    _likedVideos = likedList.toSet();
    _recentSearches = _prefs.getStringList('recent_searches') ?? [];
    notifyListeners();
  }

  // Sauvegarder les vidéos likées
  Future<void> saveLikedVideos(Set<String> videoIds) async {
    _likedVideos = videoIds;
    await _prefs.setStringList('liked_videos', videoIds.toList());
    notifyListeners();
  }

  // Ajouter un like
  Future<void> addLike(String videoId) async {
    _likedVideos.add(videoId);
    await saveLikedVideos(_likedVideos);
  }

  // Retirer un like
  Future<void> removeLike(String videoId) async {
    _likedVideos.remove(videoId);
    await saveLikedVideos(_likedVideos);
  }

  // Récupérer les vidéos likées
  Set<String> getLikedVideos() {
    return _likedVideos;
  }

  // Vérifier si une vidéo est likée
  bool isLiked(String videoId) {
    return _likedVideos.contains(videoId);
  }

  // Sauvegarder les vidéos visionnées
  Future<void> saveWatchedVideo(String videoId) async {
    final watched = _prefs.getStringList('watched_videos') ?? [];
    if (!watched.contains(videoId)) {
      watched.add(videoId);
      await _prefs.setStringList('watched_videos', watched);
    }
  }

  // Récupérer les vidéos visionnées
  Future<List<String>> getWatchedVideos() async {
    return _prefs.getStringList('watched_videos') ?? [];
  }

  // Sauvegarder les recherches récentes
  Future<void> saveRecentSearch(String query) async {
    _recentSearches.remove(query);
    _recentSearches.insert(0, query);
    
    if (_recentSearches.length > 10) {
      _recentSearches.removeLast();
    }
    
    await _prefs.setStringList('recent_searches', _recentSearches);
    notifyListeners();
  }

  // Récupérer les recherches récentes
  List<String> getRecentSearches() {
    return _recentSearches;
  }

  // Effacer toutes les données
  Future<void> clearAllData() async {
    await _prefs.clear();
    _likedVideos.clear();
    _recentSearches.clear();
    notifyListeners();
  }
}