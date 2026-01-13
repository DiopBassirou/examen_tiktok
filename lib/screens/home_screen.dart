import 'package:examen_tiktok/widgets/bottom_nav_bar.dart';
import 'package:examen_tiktok/widgets/video_overlay_widget.dart';
import 'package:examen_tiktok/widgets/video_player_widget.dart';
import 'package:examen_tiktok/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:examen_tiktok/models/video_model.dart';
import 'package:examen_tiktok/services/mock_data_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  final MockDataService _dataService = MockDataService();
  List<Video> _videos = [];
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    final videos = await _dataService.getVideos();
    setState(() {
      _videos = videos;
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  void _onDoubleTap() {
    final video = _videos[_currentPage];
    if (!video.isLiked) {
      setState(() {
        _videos[_currentPage] = video.copyWith(
          isLiked: true,
          likes: video.likes + 1,
        );
      });
      _dataService.likeVideo(video.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        if (Navigator.of(context).canPop()) return true;
        final exit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Quitter l\'application'),
            content: const Text('Voulez-vous vraiment quitter ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Non'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Oui'),
              ),
            ],
          ),
        );
        return exit ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: _videos.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFFE2C55)),
              )
            : Stack(
                children: [
                  // Vidéos avec PageView vertical
                  PageView.builder(
                    controller: _pageController,
                    scrollDirection: Axis.vertical,
                    onPageChanged: _onPageChanged,
                    itemCount: _videos.length,
                    itemBuilder: (context, index) {
                      final video = _videos[index];
                      return GestureDetector(
                        onDoubleTap: _onDoubleTap,
                        child: Stack(
                          children: [
                            // Lecteur vidéo
                            VideoPlayerWidget(
                              videoUrl: video.videoUrl,
                              isPlaying: index == _currentPage,
                            ),
                            // Overlay avec informations et boutons
                            VideoOverlayWidget(
                              video: video,
                              onLikePressed: () {
                                setState(() {
                                  _videos[index] = video.copyWith(
                                    isLiked: !video.isLiked,
                                    likes: video.isLiked
                                        ? video.likes - 1
                                        : video.likes + 1,
                                  );
                                });
                                if (!video.isLiked) {
                                  _dataService.likeVideo(video.id);
                                }
                              },
                              onCommentPressed: () {
                                _showCommentsBottomSheet(context, video);
                              },
                              onSharePressed: () async {
                                await _dataService.shareVideo(context, video);
                              },
                              onProfilePressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ProfileScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // En-tête avec onglets
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 10,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildTab('Pour toi', isActive: true),
                        const SizedBox(width: 30),
                        _buildTab('Abonnements', isActive: false),
                      ],
                    ),
                  ),
                ],
              ),
        bottomNavigationBar: const CustomBottomNavBar(selectedIndex: 0),
      ),
    );
  }

  Widget _buildTab(String text, {bool isActive = false}) {
    return Column(
      children: [
        Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white54,
            fontSize: 16,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        if (isActive)
          Container(
            margin: const EdgeInsets.only(top: 5),
            height: 3,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }

  void _showCommentsBottomSheet(BuildContext context, Video video) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: _CommentsSheet(
                video: video,
                dataService: _dataService,
                scrollController: scrollController,
                onCommentAdded: () {
                  setState(() {
                    final idx = _videos.indexWhere((v) => v.id == video.id);
                    if (idx != -1) {
                      _videos[idx] = _videos[idx].copyWith(
                        comments: _videos[idx].comments + 1,
                      );
                    }
                  });
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  final Video video;
  final MockDataService dataService;
  final ScrollController scrollController;
  final VoidCallback onCommentAdded;

  const _CommentsSheet({
    required this.video,
    required this.dataService,
    required this.scrollController,
    required this.onCommentAdded,
  });

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  List<Comment> commentsList = [];
  bool loading = true;
  late TextEditingController _commentController;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() {
      loading = true;
    });
    final fetched = await widget.dataService.getComments(widget.video.id);
    setState(() {
      commentsList = fetched;
      loading = false;
    });
  }

  void _addComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final newComment = Comment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'me',
      username: 'Vous',
      userAvatar: 'https://randomuser.me/api/portraits/lego/1.jpg',
      text: text,
      likes: 0,
      timestamp: DateTime.now(),
    );
    setState(() {
      commentsList.insert(0, newComment);
      _commentController.clear();
    });
    widget.onCommentAdded();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 10, bottom: 20),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white30,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                '${widget.video.comments} commentaires',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        Expanded(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFFFE2C55)),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        controller: widget.scrollController,
                        itemCount: commentsList.length,
                        itemBuilder: (context, index) {
                          final comment = commentsList[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: NetworkImage(comment.userAvatar),
                            ),
                            title: Text(
                              comment.username,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              comment.text,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            trailing: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.favorite,
                                    color: comment.isLiked
                                        ? const Color(0xFFFE2C55)
                                        : Colors.white54,
                                    size: 20,
                                  ),
                                  onPressed: () {},
                                ),
                                Text(
                                  '${comment.likes}',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
                        top: 8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Ajouter un commentaire...',
                                hintStyle: const TextStyle(
                                  color: Colors.white54,
                                ),
                                filled: true,
                                fillColor: Colors.white10,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFE2C55),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: _addComment,
                            child: const Text('Publier'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
