import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import '../providers/video_provider.dart';

const Color orangeAccent = Color(0xFFF59E51);
const Color yellowAccent = Color(0xFFF8D299);

class VideoPlayerScreen extends StatefulWidget {
  final VideoModel? videoModel;
  final String videoTitle;
  final String author;
  final String thumbnail;
  final String views;
  final String time;

  const VideoPlayerScreen({
    super.key,
    this.videoModel,
    required this.videoTitle,
    required this.author,
    required this.thumbnail,
    required this.views,
    required this.time,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  Color get bgColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF0F0F0F) : Colors.white;
  Color get textColor => Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;
  Color get subtleText => Theme.of(context).brightness == Brightness.dark ? Colors.white54 : Colors.black54;
  Color get borderColor => Theme.of(context).brightness == Brightness.dark ? Colors.white10 : const Color(0xFFE0E0E0);
  Color get surfaceColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : const Color(0xFFF9F9F9);

  VideoPlayerController? _videoController;
  bool _isPlaying = false;
  bool _isLiked = false;
  bool _isSubscribed = false;
  double _volume = 0.8;
  bool _isMuted = false;
  String _playbackSpeed = "1x";
  String _quality = "1080p";
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    if (widget.videoModel != null) {
      final vPath = widget.videoModel!.videoPath;
      final playUrl = vPath.startsWith('http') 
          ? vPath 
          : 'http://127.0.0.1:3001/api/videos/${widget.videoModel!.id}/stream';

      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(playUrl),
      )..initialize().then((_) {
          setState(() {
            _videoController!.play();
            _isPlaying = true;
          });
        });

      _videoController!.addListener(() {
        if (mounted) setState(() {});
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<VideoProvider>().recordView(widget.videoModel!.id);
      });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _videoController?.play();
      } else {
        _videoController?.pause();
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildVideoPlayerArea(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  _buildVideoMetadata(),
                  const SizedBox(height: 16),
                  _buildChannelRow(),
                  const SizedBox(height: 16),
                  _buildActionButtons(),
                  const SizedBox(height: 24),
                  _buildUpNextSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayerArea() {
    final elapsed = _videoController?.value.position ?? Duration.zero;
    final total = _videoController?.value.duration ?? const Duration(seconds: 1);
    final isInitialized = _videoController?.value.isInitialized ?? false;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isInitialized)
              VideoPlayer(_videoController!)
            else
              widget.thumbnail.startsWith("http")
                  ? Image.network(widget.thumbnail, fit: BoxFit.cover, errorBuilder: (c, e, s) => _buildPlayerImagePlaceholder())
                  : Image.file(File(widget.thumbnail), fit: BoxFit.cover, errorBuilder: (c, e, s) => _buildPlayerImagePlaceholder()),
            
            if (_showControls) ...[
              Container(color: Colors.black.withOpacity(0.3)),
              _buildPlayerOverlays(elapsed, total),
            ],
            if (!_showControls)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(
                  value: total.inMilliseconds > 0 ? elapsed.inMilliseconds / total.inMilliseconds : 0,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(orangeAccent),
                  minHeight: 2,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerOverlays(Duration elapsed, Duration total) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(LucideIcons.chevronDown, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            const Spacer(),
            _buildSettingsMenu(),
          ],
        ),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(icon: const Icon(LucideIcons.skipBack, color: Colors.white, size: 28), onPressed: () {}),
            const SizedBox(width: 24),
            GestureDetector(
              onTap: _togglePlay,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                child: Icon(
                  _isPlaying ? LucideIcons.pause : LucideIcons.play,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(width: 24),
            IconButton(icon: const Icon(LucideIcons.skipForward, color: Colors.white, size: 28), onPressed: () {}),
          ],
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            children: [
              Text(_formatDuration(elapsed), style: GoogleFonts.dmSans(color: Colors.white, fontSize: 11)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                  ),
                  child: Slider(
                    value: total.inMilliseconds > 0 ? elapsed.inMilliseconds / total.inMilliseconds : 0.0,
                    activeColor: orangeAccent,
                    inactiveColor: Colors.white30,
                    onChanged: (val) {
                      if (total.inMilliseconds > 0) {
                        _videoController?.seekTo(Duration(milliseconds: (val * total.inMilliseconds).toInt()));
                      }
                    },
                  ),
                ),
              ),
              Text(_formatDuration(total), style: GoogleFonts.dmSans(color: Colors.white70, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(LucideIcons.settings, color: Colors.white, size: 20),
      color: bgColor,
      onSelected: (val) {
        if (val.startsWith("speed_")) {
          setState(() => _playbackSpeed = val.split("_")[1]);
        } else if (val.startsWith("quality_")) {
          setState(() => _quality = val.split("_")[1]);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Row(
            children: [
              Icon(LucideIcons.gauge, size: 16, color: textColor),
              const SizedBox(width: 12),
              Text("Speed: $_playbackSpeed", style: TextStyle(color: textColor)),
            ],
          ),
        ),
        PopupMenuItem(value: "speed_0.5x", child: Text("  0.5x", style: TextStyle(color: textColor))),
        PopupMenuItem(value: "speed_1x", child: Text("  1x (Normal)", style: TextStyle(color: textColor))),
        PopupMenuItem(value: "speed_1.5x", child: Text("  1.5x", style: TextStyle(color: textColor))),
        PopupMenuItem(value: "speed_2x", child: Text("  2x", style: TextStyle(color: textColor))),
      ],
    );
  }

  Widget _buildVideoMetadata() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.videoTitle,
          style: GoogleFonts.syne(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              "${widget.views} • ${widget.time}",
              style: GoogleFonts.dmSans(
                color: subtleText,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        if (widget.videoModel != null && widget.videoModel!.id.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.globe, size: 16, color: subtleText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.videoModel!.videoPath,
                    style: GoogleFonts.dmSans(color: subtleText, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {},
                  child: Text(
                    "Copy URL",
                    style: GoogleFonts.dmSans(color: orangeAccent, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                )
              ],
            ),
          )
        ]
      ],
    );
  }

  Widget _buildChannelRow() {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: surfaceColor,
          backgroundImage: NetworkImage("https://i.pravatar.cc/150?u=${widget.author}"),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.author,
                style: GoogleFonts.dmSans(color: textColor, fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Text(
                "2.4M subscribers",
                style: GoogleFonts.dmSans(color: subtleText, fontSize: 12),
              ),
            ],
          ),
        ),
        ElevatedButton(
          onPressed: () => setState(() => _isSubscribed = !_isSubscribed),
          style: ElevatedButton.styleFrom(
            backgroundColor: _isSubscribed ? surfaceColor : textColor,
            foregroundColor: _isSubscribed ? textColor : bgColor,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            minimumSize: const Size(0, 36),
          ),
          child: Text(
            _isSubscribed ? "Subscribed" : "Subscribe",
            style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildActionPill(
            child: Row(
              children: [
                _buildActionIcon(
                  _isLiked ? LucideIcons.thumbsUp : LucideIcons.thumbsUp,
                  _isLiked ? "Liked" : (widget.videoModel?.likes.toString() ?? "124K"),
                  isSelected: _isLiked,
                  onTap: () {
                    setState(() => _isLiked = !_isLiked);
                    if (_isLiked && widget.videoModel != null) {
                      context.read<VideoProvider>().likeVideo(widget.videoModel!.id);
                    }
                  },
                ),
                Container(width: 1, height: 20, color: borderColor, margin: const EdgeInsets.symmetric(horizontal: 10)),
                _buildActionIcon(LucideIcons.thumbsDown, "", onTap: () {}),
              ],
            ),
          ),
          _buildPillItem(LucideIcons.share2, "Share"),
          _buildPillItem(LucideIcons.download, "Download"),
          _buildPillItem(LucideIcons.plus, "Save"),
        ],
      ),
    );
  }

  Widget _buildActionPill({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }

  Widget _buildActionIcon(IconData icon, String label, {bool isSelected = false, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isSelected ? orangeAccent : textColor),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPillItem(IconData icon, String label) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildUpNextSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Up Next",
          style: GoogleFonts.syne(color: textColor, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 16),
        _buildRelatedVideo(
          "Badami Caves: The Heart of Chalukyas",
          "Heritage India",
          "24K views",
          "https://upload.wikimedia.org/wikipedia/commons/thumb/c/c3/Badami_Cave_Temples.jpg/400px-Badami_Cave_Temples.jpg",
        ),
        _buildRelatedVideo(
          "Gokarna: The Pristine Beaches of Karnataka",
          "Beach Trails",
          "45K views",
          "https://upload.wikimedia.org/wikipedia/commons/thumb/b/be/Om_beach_Gokarna.jpg/400px-Om_beach_Gokarna.jpg",
        ),
        _buildRelatedVideo(
          "Mysuru Dasara Highlights 2025",
          "Cultural Connect",
          "1.2M views",
          "https://upload.wikimedia.org/wikipedia/commons/thumb/e/ef/Mysore_Palace_Morning.jpg/400px-Mysore_Palace_Morning.jpg",
        ),
      ],
    );
  }

  Widget _buildRelatedVideo(String title, String author, String views, String thumb) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 140,
              height: 80,
              child: Image.network(thumb, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(color: textColor, fontWeight: FontWeight.bold, fontSize: 14, height: 1.2),
                ),
                const SizedBox(height: 6),
                Text(
                  "$author",
                  style: GoogleFonts.dmSans(color: subtleText, fontSize: 12),
                ),
                Text(
                  "$views",
                  style: GoogleFonts.dmSans(color: subtleText, fontSize: 11),
                ),
              ],
            ),
          ),
          Icon(LucideIcons.moreVertical, size: 16, color: subtleText),
        ],
      ),
    );
  }

  Widget _buildPlayerImagePlaceholder() {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.playCircle, color: Colors.white24, size: 64),
            const SizedBox(height: 12),
            Text("StreamVault", style: GoogleFonts.syne(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
