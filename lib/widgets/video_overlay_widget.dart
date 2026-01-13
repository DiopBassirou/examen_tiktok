import 'package:examen_tiktok/models/video_model.dart';
import 'package:examen_tiktok/utils/animations.dart';
import 'package:flutter/material.dart';

class VideoOverlayWidget extends StatefulWidget {
  final Video video;
  final VoidCallback onLikePressed;
  final VoidCallback onCommentPressed;
  final VoidCallback onSharePressed;
  final VoidCallback onProfilePressed;

  const VideoOverlayWidget({
    super.key,
    required this.video,
    required this.onLikePressed,
    required this.onCommentPressed,
    required this.onSharePressed,
    required this.onProfilePressed,
  });

  @override
  State<VideoOverlayWidget> createState() => _VideoOverlayWidgetState();
}

class _VideoOverlayWidgetState extends State<VideoOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _likeAnimationController;
  bool _showLikeAnimation = false;

  @override
  void initState() {
    super.initState();
    _likeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  void _triggerLikeAnimation() {
    setState(() {
      _showLikeAnimation = true;
    });
    _likeAnimationController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        setState(() {
          _showLikeAnimation = false;
        });
        _likeAnimationController.reset();
      });
    });
  }

  @override
  void dispose() {
    _likeAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Animation de like avec double-tap
        if (_showLikeAnimation)
          Center(
            child: LikeAnimation(
              controller: _likeAnimationController,
              child: const Icon(
                Icons.favorite,
                size: 120,
                color: Color(0xFFFE2C55),
              ),
            ),
          ),

        // Contenu principal
        Column(
          children: [
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Informations vidéo à gauche
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '@${widget.video.creator}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.video.description,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.music_note, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              widget.video.music,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: widget.video.hashtags.map((hashtag) {
                            return Text(
                              '#$hashtag',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  // Boutons d'interaction à droite
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Bouton profil
                      GestureDetector(
                        onTap: widget.onProfilePressed,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 2),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: CircleAvatar(
                            radius: 25,
                            backgroundImage: NetworkImage(widget.video.creatorAvatar),
                          ),
                        ),
                      ),

                      // Bouton like
                      _buildActionButton(
                        icon: widget.video.isLiked
                            ? Icons.favorite
                            : Icons.favorite_border,
                        count: widget.video.likes,
                        color: widget.video.isLiked ? Color(0xFFFE2C55) : Colors.white,
                        onTap: () {
                          widget.onLikePressed();
                          if (!widget.video.isLiked) {
                            _triggerLikeAnimation();
                          }
                        },
                      ),

                      // Bouton commentaire
                      _buildActionButton(
                        icon: Icons.chat_bubble_outline,
                        count: widget.video.comments,
                        onTap: widget.onCommentPressed,
                      ),

                      // Bouton partage
                      _buildActionButton(
                        icon: Icons.share,
                        count: widget.video.shares,
                        onTap: widget.onSharePressed,
                      ),

                      // Bouton musique
                      Container(
                        margin: const EdgeInsets.only(top: 20),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.music_note,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required int count,
    Color color = Colors.white,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: color, size: 30),
          onPressed: onTap,
        ),
        Text(
          _formatCount(count),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}