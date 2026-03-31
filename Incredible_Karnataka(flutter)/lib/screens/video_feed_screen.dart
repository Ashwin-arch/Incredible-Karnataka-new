import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/video_provider.dart';
import 'video_player_screen.dart';
import 'video_upload_screen.dart';

const Color orangeAccent = Color(0xFFF59E51);
const Color yellowAccent = Color(0xFFF8D299);

class VideoFeedScreen extends StatefulWidget {
  const VideoFeedScreen({super.key});

  @override
  State<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends State<VideoFeedScreen> {
  Color get bgColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF0F0F0F) : Colors.white;
  Color get textColor => Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;
  Color get subtleText => Theme.of(context).brightness == Brightness.dark ? Colors.white54 : Colors.black54;
  Color get borderColor => Theme.of(context).brightness == Brightness.dark ? Colors.white10 : const Color(0xFFE0E0E0);
  Color get surfaceColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : Colors.grey.shade100;

  final List<String> _categories = [
    "All", "Trending", "Nature", "Heritage", "Festivals", "Food", "Adventure", "Temple"
  ];
  int _selectedCategory = 0;

  @override
  Widget build(BuildContext context) {
    final videoProvider = context.watch<VideoProvider>();
    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          _buildCategoryFilter(),
          _buildVideoFeed(videoProvider),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 70.0), // Moves it up above the bottom nav bar
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const VideoUploadScreen()));
          },
          backgroundColor: orangeAccent,
          elevation: 4,
          child: const Icon(LucideIcons.plus, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      pinned: false,
      backgroundColor: bgColor,
      elevation: 0,
      iconTheme: IconThemeData(color: textColor),
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: orangeAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(LucideIcons.playCircle, color: orangeAccent, size: 22),
          ),
          const SizedBox(width: 8),
          Text(
            "Stream",
            style: GoogleFonts.syne(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: textColor,
            ),
          ),
          Text(
            "Vault",
            style: GoogleFonts.syne(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: orangeAccent,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(icon: Icon(LucideIcons.cast, size: 20, color: textColor), onPressed: () {}),
        IconButton(icon: Icon(LucideIcons.bell, size: 20, color: textColor), onPressed: () {}),
        IconButton(icon: Icon(LucideIcons.search, size: 20, color: textColor), onPressed: () {}),
        const Padding(
          padding: EdgeInsets.only(right: 16.0, left: 4),
          child: CircleAvatar(
            radius: 14,
            backgroundImage: NetworkImage("https://i.pravatar.cc/150?u=ashwin"),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    return SliverToBoxAdapter(
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final isSelected = _selectedCategory == index;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.only(left: index == 0 ? 16 : 8, right: index == _categories.length - 1 ? 16 : 0),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(colors: [orangeAccent, yellowAccent])
                      : null,
                  color: isSelected ? null : surfaceColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? Colors.transparent : borderColor),
                ),
                alignment: Alignment.center,
                child: Text(
                  _categories[index],
                  style: GoogleFonts.dmSans(
                    color: isSelected ? Colors.white : textColor,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildVideoFeed(VideoProvider videoProvider) {
    final List<Map<String, String>> dummyVideos = [
      {
        "title": "Hampi Ruins at Dawn: A Cinematic Journey",
        "thumbnail": "https://upload.wikimedia.org/wikipedia/commons/thumb/5/52/Hampi_chariot.jpg/800px-Hampi_chariot.jpg",
        "author": "Karnataka Heritage",
        "views": "142K views",
        "time": "2 months ago",
        "duration": "12:45"
      },
      {
        "title": "Jog Falls: The Majestic Might of Monsoons",
        "thumbnail": "https://upload.wikimedia.org/wikipedia/commons/thumb/e/e0/Jog_Falls_Karnataka_India.jpg/800px-Jog_Falls_Karnataka_India.jpg",
        "author": "Nature India",
        "views": "89K views",
        "time": "1 week ago",
        "duration": "08:20"
      },
    ];

    final allVideos = [...videoProvider.uploadedVideos, ...dummyVideos];

    if (allVideos.isEmpty && !videoProvider.isLoading) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.videoOff, size: 48, color: subtleText),
              const SizedBox(height: 16),
              Text("No videos yet", style: GoogleFonts.dmSans(fontSize: 16, color: textColor)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const VideoUploadScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: orangeAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text("Upload First Video", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final video = allVideos[index];
          return _buildVideoCard(video);
        },
        childCount: allVideos.length,
      ),
    );
  }

  Widget _buildVideoCard(dynamic video) {
    final String title = video is VideoModel ? video.title : video["title"]!;
    final String author = video is VideoModel ? video.author : video["author"]!;
    final String baseThumb = video is VideoModel ? video.thumbnailPath : video["thumbnail"]!;
    final String thumb = baseThumb.startsWith('http') ? baseThumb : "http://127.0.0.1:3001$baseThumb";
    final String viewsStr = video is VideoModel ? "${video.views} views" : video["views"]!;
    final String time = video is VideoModel ? video.time : video["time"]!;
    final String duration = video is VideoModel ? video.duration : video["duration"]!;
    final String status = video is VideoModel ? (video.status ?? 'READY') : 'READY';

    return GestureDetector(
      onTap: status == 'PROCESSING' ? () {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video is still processing in the background...')));
      } : () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPlayerScreen(
              videoModel: video is VideoModel ? video : null,
              videoTitle: title,
              author: author,
              thumbnail: thumb,
              views: viewsStr,
              time: time,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.dark 
                  ? Colors.black.withOpacity(0.5) 
                  : Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: thumb.isEmpty
                      ? Container(color: surfaceColor, child: const Icon(LucideIcons.image, color: Colors.grey))
                      : Image.network(
                      thumb,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(color: surfaceColor, child: const Icon(LucideIcons.imageOff, color: Colors.grey)),
                    ),
                  ),
                ),
                if (status == 'PROCESSING')
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(color: orangeAccent),
                            const SizedBox(height: 8),
                            Text("Processing HLS...", style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      duration,
                      style: GoogleFonts.dmSans(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: surfaceColor,
                    backgroundImage: NetworkImage("https://i.pravatar.cc/150?u=$author"),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.syne(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "$author • $viewsStr • $time",
                          style: GoogleFonts.dmSans(
                            color: subtleText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(LucideIcons.moreVertical, size: 20, color: subtleText),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
