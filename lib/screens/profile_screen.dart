import 'dart:io';
import 'package:examen_tiktok/models/user_model.dart';
import 'package:examen_tiktok/models/video_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late User _currentUser;
  List<Video> _userVideos = [];
  bool _isEditing = false;
  final TextEditingController _bioController = TextEditingController();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    // Simuler un chargement
    await Future.delayed(const Duration(milliseconds: 500));
    
    setState(() {
      _currentUser = User(
        id: '1',
        username: 'tiktok_user',
        displayName: 'TikTok Creator',
        bio: '🌟 Contenu original\n🎬 Vidéos quotidiennes\n📸 Follow pour plus!',
        avatarUrl: 'https://randomuser.me/api/portraits/women/32.jpg',
        followers: 125000,
        following: 345,
        totalLikes: 2450000,
        videos: ['1', '2'],
      );
      
      _userVideos = [
        Video(
          id: '1',
          title: 'Ma première vidéo',
          description: 'C\'est le début de l\'aventure TikTok!',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
          thumbnailUrl: 'https://i.ytimg.com/vi/YE7VzlLtp-4/maxresdefault.jpg',
          music: 'Son original',
          creator: 'tiktok_user',
          creatorAvatar: 'https://randomuser.me/api/portraits/women/32.jpg',
          likes: 12500,
          comments: 450,
          shares: 120,
          views: 250000,
          timestamp: DateTime.now().subtract(const Duration(days: 30)),
          hashtags: ['premiere', 'tiktok'],
          duration: const Duration(seconds: 15),
          isLiked: true,
        ),
        Video(
          id: '2',
          title: 'Défi viral',
          description: 'J\'ai relevé le défi !',
          videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
          thumbnailUrl: 'https://i.ytimg.com/vi/9WvTP3hX83s/maxresdefault.jpg',
          music: 'Son viral',
          creator: 'tiktok_user',
          creatorAvatar: 'https://randomuser.me/api/portraits/women/32.jpg',
          likes: 89000,
          comments: 2300,
          shares: 890,
          views: 1250000,
          timestamp: DateTime.now().subtract(const Duration(days: 15)),
          hashtags: ['défi', 'viral'],
          duration: const Duration(seconds: 30),
          isLiked: false,
        ),
      ];
    });
    
    _bioController.text = _currentUser.bio;
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _toggleEditMode() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        // Sauvegarder les modifications
        _saveProfileChanges();
      }
    });
  }

  void _saveProfileChanges() {
    // Simuler la sauvegarde
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil mis à jour'),
        backgroundColor: Color(0xFFFE2C55),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.person_add, color: Colors.white),
          onPressed: () {
            // Ajouter des amis
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              // Menu de paramètres
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête du profil
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Photo de profil
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 45,
                            backgroundImage: _selectedImage != null
                                ? FileImage(_selectedImage!)
                                : NetworkImage(_currentUser.avatarUrl) as ImageProvider,
                          ),
                          if (_isEditing)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFE2C55),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.camera_alt, size: 20),
                                  color: Colors.white,
                                  onPressed: _pickImage,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 30),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatColumn('${_userVideos.length}', 'Vidéos'),
                            _buildStatColumn(
                              _formatNumber(_currentUser.followers),
                              'Followers',
                            ),
                            _buildStatColumn(
                              _formatNumber(_currentUser.following),
                              'Following',
                            ),
                            _buildStatColumn(
                              _formatNumber(_currentUser.totalLikes),
                              'Likes',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Nom d'utilisateur
                  Text(
                    _currentUser.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '@${_currentUser.username}',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Bio
                  if (_isEditing)
                    TextField(
                      controller: _bioController,
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Ajoutez une bio...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey[700]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFFE2C55)),
                        ),
                      ),
                    )
                  else
                    Text(
                      _currentUser.bio,
                      style: TextStyle(
                        color: Colors.grey[300],
                        fontSize: 16,
                      ),
                    ),
                  const SizedBox(height: 20),
                  // Boutons d'action
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _toggleEditMode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[900],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isEditing ? Icons.check : Icons.edit,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(_isEditing ? 'Enregistrer' : 'Modifier le profil'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.bookmark_border,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.qr_code,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            // Onglets (Vidéos/Likes)
            Container(
              height: 50,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey[800]!, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildProfileTab('Vidéos', isActive: true),
                  ),
                  Expanded(
                    child: _buildProfileTab('Likes', isActive: false),
                  ),
                ],
              ),
            ),
            // Grille des vidéos
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
                childAspectRatio: 9 / 16,
              ),
              itemCount: _userVideos.length,
              itemBuilder: (context, index) {
                final video = _userVideos[index];
                return GestureDetector(
                  onTap: () {
                    // Navigation vers la vidéo
                  },
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(video.thumbnailUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 5,
                        left: 5,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 12,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              _formatNumber(video.views),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTab(String text, {bool isActive = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey,
            fontSize: 16,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        if (isActive)
          Container(
            margin: const EdgeInsets.only(top: 8),
            height: 3,
            width: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFFE2C55),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}