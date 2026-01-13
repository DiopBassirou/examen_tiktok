import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:camera/camera.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with TickerProviderStateMixin {
  late CameraController _cameraController;
  late Future<void> _initializeCameraFuture;
  String? _cameraErrorMessage;
  bool _cameraInitialized = false;
  bool _isRecording = false;
  bool _isFrontCamera = true;
  bool _flashOn = false;
  late AnimationController _progressController;
  File? _recordedVideo;
  VideoPlayerController? _videoController;

  final List<Map<String, dynamic>> _effects = [
    {'name': 'Original', 'filter': null},
    {
      'name': 'Sepia',
      'filter': ColorFilter.mode(const Color(0xFF704214), BlendMode.color),
    },
    {
      'name': 'Noir & Blanc',
      'filter': ColorFilter.mode(Colors.grey, BlendMode.saturation),
    },
    {
      'name': 'Vintage',
      'filter': ColorFilter.mode(const Color(0xFFFFE4C4), BlendMode.overlay),
    },
  ];
  int _selectedEffect = 0;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    );
    _initializeCameraFuture = _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty)
        throw CameraException('NoCamera', 'No cameras found');
      final camera = _isFrontCamera ? cameras.first : cameras.last;

      _cameraController = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: true,
      );

      await _cameraController.initialize();
      _cameraInitialized = true;
    } catch (e) {
      _cameraErrorMessage = 'Impossible d\'accéder à la caméra: $e';
    }
  }

  Future<void> _toggleRecording() async {
    if (!_isRecording) {
      // Démarrer l'enregistrement
      await _cameraController.startVideoRecording();
      setState(() {
        _isRecording = true;
      });
      _progressController.forward();
    } else {
      // Arrêter l'enregistrement
      final video = await _cameraController.stopVideoRecording();
      setState(() {
        _isRecording = false;
        _recordedVideo = File(video.path);
      });
      _progressController.reset();

      // Prévisualiser la vidéo
      _videoController = VideoPlayerController.file(_recordedVideo!)
        ..initialize().then((_) {
          setState(() {});
          _videoController!.play();
        });
    }
  }

  Future<void> _switchCamera() async {
    setState(() {
      _isFrontCamera = !_isFrontCamera;
    });
    await _cameraController.dispose();
    await _initializeCamera();
  }

  void _toggleFlash() {
    setState(() {
      _flashOn = !_flashOn;
    });
    _cameraController.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
  }

  void _applyEffect(int index) {
    setState(() {
      _selectedEffect = index;
    });
  }

  @override
  void dispose() {
    if (_cameraInitialized) {
      try {
        _cameraController.dispose();
      } catch (_) {}
    }
    _progressController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder(
        future: _initializeCameraFuture,
        builder: (context, snapshot) {
          if (_cameraErrorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  _cameraErrorMessage!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              children: [
                // Caméra ou prévisualisation
                if (_recordedVideo == null)
                  ColorFiltered(
                    colorFilter:
                        _effects[_selectedEffect]['filter'] ??
                        ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.multiply,
                        ),
                    child: CameraPreview(_cameraController),
                  )
                else
                  VideoPlayer(_videoController!),

                // En-tête
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        _isRecording
                            ? '00:${_progressController.value.toInt()}'
                            : 'Enregistrer',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _flashOn ? Icons.flash_on : Icons.flash_off,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: _toggleFlash,
                      ),
                    ],
                  ),
                ),

                // Effets
                Positioned(
                  top: MediaQuery.of(context).padding.top + 60,
                  left: 10,
                  child: SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _effects.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => _applyEffect(index),
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _selectedEffect == index
                                  ? const Color(0xFFFE2C55)
                                  : Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _effects[index]['name'][0],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _effects[index]['name'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Boutons de contrôle
                Positioned(
                  bottom: 100,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Bouton musique
                      _buildControlButton(
                        icon: Icons.music_note,
                        label: 'Son',
                        onTap: () {
                          // Ajouter de la musique
                        },
                      ),

                      // Bouton enregistrement
                      GestureDetector(
                        onTap: _toggleRecording,
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _isRecording ? Colors.red : Colors.white,
                              width: 3,
                            ),
                            borderRadius: BorderRadius.circular(35),
                          ),
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: _isRecording ? Colors.red : Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),

                      // Bouton flip caméra
                      _buildControlButton(
                        icon: Icons.flip_camera_ios,
                        label: 'Flip',
                        onTap: _switchCamera,
                      ),
                    ],
                  ),
                ),

                // Barre de progression d'enregistrement
                if (_isRecording)
                  Positioned(
                    top: MediaQuery.of(context).padding.top,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(
                      value: _progressController.value,
                      backgroundColor: Colors.transparent,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.red,
                      ),
                    ),
                  ),
              ],
            );
          } else {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFE2C55)),
            );
          }
        },
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.white, size: 30),
          onPressed: onTap,
        ),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}
