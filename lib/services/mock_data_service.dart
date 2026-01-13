import 'package:examen_tiktok/models/video_model.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class MockDataService {
  // Données mockées
  final List<Video> _mockVideos = [
    Video(
      id: '1',
      title: 'Dance Challenge',
      description: 'Essaye ce défi de danse ! 💃',
      videoUrl: 'assets/videos/video1.mp4',
      thumbnailUrl: 'https://i.ytimg.com/vi/YE7VzlLtp-4/maxresdefault.jpg',
      music: 'Son original - User123',
      creator: 'dancer_girl',
      creatorAvatar: 'https://randomuser.me/api/portraits/women/1.jpg',
      likes: 24500,
      comments: 1240,
      shares: 560,
      views: 1250000,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      hashtags: ['danse', 'challenge', 'fun'],
      duration: const Duration(seconds: 15),
    ),
    Video(
      id: '2',
      title: 'Recette rapide',
      description: 'Pâtes carbonara en 5 minutes 🍝',
      videoUrl: 'assets/videos/video2.mp4',
      thumbnailUrl: 'https://i.ytimg.com/vi/9WvTP3hX83s/maxresdefault.jpg',
      music: 'Cooking Music - Chef',
      creator: 'cooking_master',
      creatorAvatar: 'https://randomuser.me/api/portraits/men/2.jpg',
      likes: 18900,
      comments: 890,
      shares: 320,
      views: 980000,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      hashtags: ['cuisine', 'recette', 'food'],
      duration: const Duration(seconds: 30),
    ),Video(
    id: '6',
    title: 'Dance Challenge 2024',
    description: 'Nouveau défi viral à essayer absolument! 💃🕺\nTag @tesamis pour les défier!',
    videoUrl: 'assets/videos/video6.mp4',
    thumbnailUrl: 'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=500',
    music: 'SON ORIGINAL - dance.queen',
    creator: 'dancer_girl',
    creatorAvatar: 'https://randomuser.me/api/portraits/women/44.jpg',
    likes: 125600,
    comments: 8420,
    shares: 2560,
    views: 3250000,
    timestamp: DateTime.now().subtract(const Duration(hours: 5)),
    hashtags: ['dancechallenge', 'viral', 'tendance', 'pourtoi'],
    duration: const Duration(seconds: 18),
  ),
  Video(
    id: '7',
    title: 'Recette express 🍝',
    description: 'Pâtes carbonara authentique en moins de 10min!\nRECETTE EN COMMENTAIRE 👇',
    videoUrl: 'assets/videos/video7.mp4',
    thumbnailUrl: 'https://images.unsplash.com/photo-1551183053-bf91a1d81141?w=500',
    music: 'Cuisine Italienne - Amore',
    creator: 'chef_antoine',
    creatorAvatar: 'https://randomuser.me/api/portraits/men/32.jpg',
    likes: 89200,
    comments: 3420,
    shares: 1560,
    views: 1980000,
    timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 3)),
    hashtags: ['cuisine', 'recettefacile', 'foodtiktok', 'italie'],
    duration: const Duration(seconds: 32),
  ),
  Video(
    id: '3',
    title: 'Workout du matin 💪',
    description: 'Routine fitness de 15min pour bien commencer la journée!\n#fitness #sport',
    videoUrl: 'assets/videos/video3.mp4',
    thumbnailUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=500',
    music: 'Workout Music - Motivation',
    creator: 'fit_life',
    creatorAvatar: 'https://randomuser.me/api/portraits/women/67.jpg',
    likes: 156800,
    comments: 5620,
    shares: 3210,
    views: 4250000,
    timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
    hashtags: ['fitness', 'sport', 'health', 'motivation'],
    duration: const Duration(seconds: 28),
  ),
  Video(
    id: '4',
    title: 'Tuto maquillage ✨',
    description: 'Make-up naturel pour tous les jours\nProduits en bio',
    videoUrl: 'assets/videos/video4.mp4',
    thumbnailUrl: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=500',
    music: 'Beauty Vlog - Glam',
    creator: 'beauty_tips',
    creatorAvatar: 'https://randomuser.me/api/portraits/women/22.jpg',
    likes: 231500,
    comments: 12400,
    shares: 5420,
    views: 6580000,
    timestamp: DateTime.now().subtract(const Duration(days: 4)),
    hashtags: ['beauty', 'makeup', 'tutorial', 'glam'],
    duration: const Duration(seconds: 42),
  ),
  Video(
    id: '5',
    title: 'Comédie du jour 😂',
    description: 'Quand ton ami essaie de cuisiner...\nRIP la cuisine 🔥',
    videoUrl: 'assets/videos/video5.mp4',
    thumbnailUrl: 'https://images.unsplash.com/photo-1551698618-1dfe5d97d256?w=500',
    music: 'Comedy Sound - LOL',
    creator: 'funny_guy',
    creatorAvatar: 'https://randomuser.me/api/portraits/men/75.jpg',
    likes: 456200,
    comments: 25600,
    shares: 15420,
    views: 12500000,
    timestamp: DateTime.now().subtract(const Duration(hours: 12)),
    hashtags: ['comedy', 'humour', 'fun', 'rire'],
    duration: const Duration(seconds: 22),
  ),
    // Ajouter plus de vidéos...
  ];

  final List<String> _trendingHashtags = [
    '#danse',
    '#comédie',
    '#tutoriel',
    '#voyage',
    '#mode',
    '#sport',
    '#musique',
    '#art',
    '#jeux',
    '#animaux',
  ];

  // Méthodes
  Future<List<Video>> getVideos() async {
    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // Simulation réseau
    return _mockVideos;
  }

  Future<List<Video>> getTrendingVideos() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockVideos;
  }

  Future<void> likeVideo(String videoId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Simulation de like
  }

  Future<void> shareVideo(BuildContext context, Video video) async {
    await Share.share(
      'Regarde cette vidéo TikTok! ${video.title}',
      subject: 'TikTok Video',
    );
  }

  Future<List<Comment>> getComments(String videoId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Comment(
        id: '1',
        userId: 'user1',
        username: 'user123',
        userAvatar: 'https://randomuser.me/api/portraits/men/1.jpg',
        text: 'Incroyable vidéo !',
        likes: 124,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        isLiked: false,
      ),
      Comment(
        id: '2',
        userId: 'user2',
        username: 'dance_lover',
        userAvatar: 'https://randomuser.me/api/portraits/women/2.jpg',
        text: 'J\'adore la choré !',
        likes: 89,
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        isLiked: true,
      ),
    ];
  }

  List<String> getTrendingHashtags() {
    return _trendingHashtags;
  }
}

class Comment {
  final String id;
  final String userId;
  final String username;
  final String userAvatar;
  final String text;
  final int likes;
  final DateTime timestamp;
  bool isLiked;

  Comment({
    required this.id,
    required this.userId,
    required this.username,
    required this.userAvatar,
    required this.text,
    required this.likes,
    required this.timestamp,
    this.isLiked = false,
  });
}
