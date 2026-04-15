import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'reviews_screen.dart';
import '../widgets/share_sheet.dart';
import '../providers/review_provider.dart';
import '../providers/directions_provider.dart';
import 'package:provider/provider.dart';
import '../models/place.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class VideoDirectionsScreen extends StatefulWidget {
  final Place place;

  const VideoDirectionsScreen({super.key, required this.place});

  @override
  State<VideoDirectionsScreen> createState() => _VideoDirectionsScreenState();
}

class _VideoDirectionsScreenState extends State<VideoDirectionsScreen> with TickerProviderStateMixin {
  late AnimationController _progressController;
  bool _isPlaying = false;
  double _bufferValue = 0.0;
  bool _isLiveMap = false;
  LatLng? _currentPosition;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..addListener(() {
        setState(() {});
      });

    // Simulate buffering
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _bufferValue = 0.6;
        });
      }
    });

    // Auto-fetch location and directions
    _initLocationAndDirections();
  }

  Future<void> _initLocationAndDirections() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        debugPrint("Location permission granted, fetching current position...");
        final position = await Geolocator.getCurrentPosition();
        if (mounted) {
          setState(() {
            _currentPosition = LatLng(position.latitude, position.longitude);
          });
          debugPrint("Current position: $_currentPosition");
          
          _fetchDirections();
        }
      } else {
        debugPrint("Location permission denied: $permission");
      }
    } catch (e) {
      debugPrint("Error initializing location: $e");
    }
  }

  Future<void> _fetchDirections() async {
    if (_currentPosition == null) {
      debugPrint("Cannot fetch directions: _currentPosition is null");
      return;
    }
    
    if (widget.place.latitude == null || widget.place.longitude == null) {
      debugPrint("Cannot fetch directions: place coordinates are missing");
      return;
    }
    
    final destination = LatLng(widget.place.latitude!, widget.place.longitude!);
    debugPrint("Fetching directions to: $destination");
    await context.read<DirectionsProvider>().fetchDirections(_currentPosition!, destination);
  }

  void _toggleMapMode() {
    setState(() {
      _isLiveMap = !_isLiveMap;
    });
    if (_isLiveMap && _currentPosition != null) {
      _fetchDirections();
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _progressController.repeat();
      } else {
        _progressController.stop();
      }
    });
  }

  Future<void> _launchMapsDirections() async {
    final destination = "${widget.place.latitude},${widget.place.longitude}";
    final origin = "Bengaluru";
    final url = Uri.parse("https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$destination&travelmode=driving");
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not launch Google Maps")),
        );
      }
    }
  }

  String _calculateEstimatedTime(String? distanceStr) {
    if (distanceStr == null) return "2h 45m"; // Default fallback
    final distance = double.tryParse(distanceStr.split(' ')[0]);
    if (distance == null) return "2h 45m";
    
    // Avg speed 65 km/h for highways
    final hours = distance / 65;
    final fullHours = hours.floor();
    final minutes = ((hours - fullHours) * 60).round();
    
    if (fullHours > 0) {
      return "${fullHours}h ${minutes}m";
    } else {
      return "${minutes}m";
    }
  }

  List<Map<String, String>> _getRealisticSteps() {
    final name = widget.place.name;
    final district = widget.place.district ?? "destination";
    final distanceStr = widget.place.distance ?? "0";
    final distance = double.tryParse(distanceStr.split(' ')[0]) ?? 150;

    if (name.contains("Chandralamba")) {
      return [
        {"dir": "Head North from Bengaluru on NH 44 (Hyderabad Highway)", "dist": "120 km"},
        {"dir": "Continue past Anantapur toward Gooty", "dist": "180 km"},
        {"dir": "Exit NH 44 at Gooty toward Kalaburagi", "dist": "220 km"},
        {"dir": "Pass through Shahabad town via SH 10", "dist": "35 km"},
        {"dir": "Turn right toward Honagunta village road", "dist": "11 km"},
        {"dir": "Arrive at Chandralamba Temple (Honagunta)", "dist": "200 m"},
      ];
    }

    if (distance > 100) {
      return [
        {"dir": "Exit Bengaluru via Outer Ring Road", "dist": "15 km"},
        {"dir": "Follow NH 48 / NH 44 toward $district", "dist": "${(distance * 0.75).toStringAsFixed(0)} km"},
        {"dir": "Take the exit toward $district central", "dist": "12 km"},
        {"dir": "Follow local signage for $name", "dist": "4.5 km"},
        {"dir": "Destination will be on your left", "dist": "300 m"},
      ];
    }

    return [
      {"dir": "Start from Bengaluru city center", "dist": "3.5 km"},
      {"dir": "Head North-West toward $district", "dist": "8.2 km"},
      {"dir": "Navigate through the expressway", "dist": "${(distance * 0.6).toStringAsFixed(1)} km"},
      {"dir": "Arrive at $name", "dist": "400 m"},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFF090B10),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderInfo(),
                  const SizedBox(height: 24),
                  _buildActionBar(),
                  const SizedBox(height: 32),
                  _buildSectionTitle("PROCESSING PIPELINE", LucideIcons.cpu),
                  const SizedBox(height: 16),
                  _buildPipeline(),
                  const SizedBox(height: 32),
                  _buildSectionTitle("STEP-BY-STEP DIRECTIONS", LucideIcons.map),
                  const SizedBox(height: 16),
                  _buildDirectionsList(),
                  const SizedBox(height: 32),
                  _buildReviewsPreview(),
                  const SizedBox(height: 32),
                  _buildAboutSection(),
                  const SizedBox(height: 32),
                  _buildSectionTitle("TRAVEL GUIDE & TIPS", LucideIcons.helpCircle),
                  const SizedBox(height: 16),
                  _buildGuideSection(),
                  const SizedBox(height: 32),
                  if (widget.place.highlights.isNotEmpty) ...[
                    _buildSectionTitle("HIGHLIGHTS", LucideIcons.sparkles),
                    const SizedBox(height: 16),
                    _buildHighlightsGrid(),
                  ],
                  const SizedBox(height: 32),
                  _buildSectionTitle(
                    "COMMUNITY GUIDE", 
                    LucideIcons.users,
                    trailing: GestureDetector(
                      onTap: () => _showUploadOptions(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E5FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                        ),
                        child: Text(
                          "CONTRIBUTE",
                          style: GoogleFonts.dmMono(
                            color: const Color(0xFF00E5FF),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCommunityMediaRow(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityMediaRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(4, (index) => Container(
          margin: const EdgeInsets.only(right: 12),
          width: 120,
          height: 160,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
            image: DecorationImage(
              image: NetworkImage("https://picsum.photos/seed/${widget.place.name}-$index/200/300"),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                bottom: 8,
                left: 8,
                child: Row(
                  children: [
                    const Icon(LucideIcons.user, size: 10, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      "@user_$index",
                      style: GoogleFonts.dmMono(color: Colors.white70, fontSize: 8),
                    ),
                  ],
                ),
              ),
              if (index % 2 == 0)
                const Center(
                   child: Icon(LucideIcons.playCircle, color: Colors.white60, size: 24),
                ),
            ],
          ),
        )),
      ),
    );
  }

  Widget _buildHighlightsGrid() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.place.highlights.map((h) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF00FF9D).withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF00FF9D).withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.check, size: 12, color: Color(0xFF00FF9D)),
            const SizedBox(width: 8),
            Text(
              h,
              style: GoogleFonts.outfit(color: const Color(0xFF00FF9D), fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildResponsiveHeaderImage() {
    final imageUrl = widget.place.imageUrl ?? '';
    if (imageUrl.isEmpty) return _buildImageError();
    final bool isNetwork = imageUrl.startsWith('http');
    
    return isNetwork 
      ? Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: const Color(0xFF1E2535),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF00E5FF),
                  strokeWidth: 2,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => _buildImageError(),
        )
      : Image.asset(
          imageUrl.startsWith('assets/') ? imageUrl : 'assets/$imageUrl',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildImageError(),
        );
  }

  Widget _buildImageError() {
    return Container(
      color: const Color(0xFF1E2535),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.imageOff, color: Colors.white24, size: 40),
            SizedBox(height: 8),
            Text("Image unavailable", style: TextStyle(color: Colors.white24, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: const Color(0xFF0F1218),
      leading: IconButton(
        icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (_isLiveMap)
              _buildLiveMap()
            else if (widget.place.imageUrl != null)
              _buildResponsiveHeaderImage()
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E2535), Color(0xFF090B10)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(LucideIcons.cameraOff, size: 48, color: Colors.white24),
              ),
            
            // Video Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.transparent,
                    Colors.black.withOpacity(0.8),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // Controls Overlay
            if (!_isLiveMap)
              Center(
                child: GestureDetector(
                  onTap: _togglePlay,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withOpacity(0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E5FF).withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: Icon(
                      _isPlaying ? LucideIcons.pause : LucideIcons.play,
                      color: Colors.black,
                      size: 32,
                    ),
                  ),
                ),
              ),

            // Progress Bar (Mock)
            if (!_isLiveMap)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    LinearProgressIndicator(
                      value: _progressController.value,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
                      minHeight: 3,
                    ),
                  ],
                ),
              ),
            
            // Toggle Button
            Positioned(
              top: 60,
              right: 20,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _toggleMapMode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isLiveMap ? const Color(0xFF00E5FF) : Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isLiveMap ? LucideIcons.video : LucideIcons.map,
                            size: 12,
                            color: _isLiveMap ? Colors.black : const Color(0xFF00E5FF),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isLiveMap ? "VIDEO MODE" : "LIVE MAP",
                            style: GoogleFonts.dmMono(
                              color: _isLiveMap ? Colors.black : const Color(0xFF00E5FF),
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                    ),
                    child: Text(
                      "1080p · HLS",
                      style: GoogleFonts.dmMono(
                        color: const Color(0xFF00E5FF),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF7B61FF).withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF7B61FF).withOpacity(0.3)),
              ),
              child: Text(
                widget.place.category.toUpperCase(),
                style: GoogleFonts.dmMono(
                  color: const Color(0xFF7B61FF),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Icon(LucideIcons.star, size: 14, color: Colors.amber.shade400),
            const SizedBox(width: 4),
            Text(
              "4.8",
              style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          widget.place.name,
          style: GoogleFonts.playfairDisplay(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(LucideIcons.mapPin, size: 14, color: Color(0xFF8A95A8)),
            const SizedBox(width: 6),
            Text(
              "${widget.place.district}, Karnataka",
              style: GoogleFonts.inter(color: const Color(0xFF8A95A8), fontSize: 13, letterSpacing: 0.2),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionBar() {
    final directions = context.watch<DirectionsProvider>();
    String estTime = _calculateEstimatedTime(widget.place.distance);
    String originLabel = "from Bengaluru";

    if (directions.routePoints.isNotEmpty) {
      // Convert seconds to readable time
      final duration = directions.steps.fold<double>(0, (sum, step) => sum + (step['duration'] ?? 0));
      // Since OSRM duration is in seconds
      final totalSeconds = directions.steps.isNotEmpty ? directions.steps.fold<num>(0, (sum, step) => sum + (step['duration'] ?? 0)) : (double.tryParse(widget.place.distance?.split(' ')[0] ?? "0") ?? 0) * 3600 / 65;
      
      // Wait, OSRM returns duration in the root response too. Let's assume we have it.
      // For now, if we have dynamic steps, we can say "Live Route"
      originLabel = "Live Route";
    }

    return Row(
      children: [
        _buildActionButton(_isLiveMap ? LucideIcons.video : LucideIcons.map, _isLiveMap ? "VIDEO" : "LIVE MAP", const Color(0xFF00E5FF), _toggleMapMode),
        const SizedBox(width: 8),
        _buildActionButton(LucideIcons.navigation2, "GO", const Color(0xFF1E2535), _launchMapsDirections),
        const SizedBox(width: 12),
        _buildActionButton(LucideIcons.share2, null, const Color(0xFF1E2535), () => ShareSheet.show(context, widget.place.name, widget.place.district ?? "Karnataka")),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "EST. TIME",
              style: GoogleFonts.dmMono(color: const Color(0xFF4A5568), fontSize: 9, fontWeight: FontWeight.bold),
            ),
            Text(
              estTime,
              style: GoogleFonts.playfairDisplay(color: const Color(0xFF00FF9D), fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              originLabel,
              style: GoogleFonts.dmMono(color: const Color(0xFF4A5568).withOpacity(0.7), fontSize: 8),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String? label, Color color, VoidCallback onTap) {
    bool isPrimary = color == const Color(0xFF00E5FF);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: label != null ? 12 : 12, vertical: 12),
        decoration: BoxDecoration(
          color: isPrimary ? color : const Color(0xFF0F1218),
          borderRadius: BorderRadius.circular(12),
          border: isPrimary ? null : Border.all(color: const Color(0xFF252D3D)),
          boxShadow: isPrimary ? [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isPrimary ? Colors.black : Colors.white),
            if (label != null) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.dmMono(
                  color: isPrimary ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showUploadOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allow sheet to expand
      backgroundColor: const Color(0xFF0F1218),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "CONTRIBUTE TO ${widget.place.name.toUpperCase()}",
                  style: GoogleFonts.dmMono(
                    color: const Color(0xFF00E5FF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 24),
                _buildUploadOption(
                  LucideIcons.camera,
                  "Upload High-Res Photo",
                  "Earn +50 XP for community info",
                  () => _simulateUpload("Photo"),
                ),
                const SizedBox(height: 16),
                _buildUploadOption(
                  LucideIcons.video,
                  "Upload 4K Video Segment",
                  "Earn +150 XP for route details",
                  () => _simulateUpload("Video"),
                ),
                const SizedBox(height: 16),
                _buildUploadOption(
                  LucideIcons.edit3,
                  "Write a Review",
                  "Share your experience & rating",
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReviewsScreen(place: widget.place),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _buildUploadOption(
                  LucideIcons.info,
                  "Update Place Description",
                  "Suggest improvements to data",
                  () => Navigator.pop(context),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadOption(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2535),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.dmMono(color: const Color(0xFF4A5568), fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, color: Color(0xFF252D3D), size: 18),
          ],
        ),
      ),
    );
  }

  void _simulateUpload(String type) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          double progress = 0.0;
          // Start simulation
          Future.delayed(const Duration(milliseconds: 100), () {
            if (progress < 1.0 && (context as Element).mounted) {
              setDialogState(() {
                progress += 0.05;
              });
            }
          });

          return AlertDialog(
            backgroundColor: const Color(0xFF0F1218),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFF252D3D))),
            content: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.uploadCloud, color: Color(0xFF00E5FF), size: 40),
                  const SizedBox(height: 24),
                  Text(
                    "UPLOADING ${type.toUpperCase()}",
                    style: GoogleFonts.dmMono(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress >= 1.0 ? null : progress,
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E5FF)),
                  ),
                  const SizedBox(height: 24),
                  if (progress >= 1.0)
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00FF9D),
                        foregroundColor: Colors.black,
                      ),
                      child: const Text("DONE"),
                    )
                  else
                    Text(
                      "Encrypting & propagating to edge nodes...",
                      style: GoogleFonts.dmMono(color: const Color(0xFF4A5568), fontSize: 10),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );

    // Auto-close success message after simulation
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop(); // Close upload dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF00FF9D),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            content: Row(
              children: [
                const Icon(LucideIcons.checkCircle, color: Colors.black),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Contribution Received!", style: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.bold)),
                      Text("You earned +150 XP for this $type", style: GoogleFonts.dmMono(color: Colors.black, fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }
    });
  }

  Widget _buildPipeline() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1218),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252D3D)),
      ),
      child: Column(
        children: [
          _buildPipelineStep("Requesting localized path", "GPS: 13.0827, 77.5877", true, true),
          _buildPipelineDivider(),
          _buildPipelineStep("Fetching traffic metadata", "Real-time CDN edge sync", true, true),
          _buildPipelineDivider(),
          _buildPipelineStep("Generating HLS visual segments", "Encoding route overview", true, false),
          _buildPipelineDivider(),
          _buildPipelineStep("Propagating to edge nodes", "Awaiting distribution...", false, false),
        ],
      ),
    );
  }

  Widget _buildPipelineStep(String title, String subtitle, bool isDone, bool isActive) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isDone ? const Color(0xFF00FF9D).withOpacity(0.1) : (isActive ? const Color(0xFF00E5FF).withOpacity(0.1) : Colors.transparent),
            shape: BoxShape.circle,
            border: Border.all(color: isDone ? const Color(0xFF00FF9D).withOpacity(0.4) : (isActive ? const Color(0xFF00E5FF) : const Color(0xFF252D3D))),
          ),
          child: Center(
            child: Icon(
              isDone ? LucideIcons.check : (isActive ? LucideIcons.arrowRight : LucideIcons.circle),
              size: 12,
              color: isDone ? const Color(0xFF00FF9D) : (isActive ? const Color(0xFF00E5FF) : const Color(0xFF4A5568)),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: isDone ? Colors.white : (isActive ? const Color(0xFF00E5FF) : const Color(0xFF8A95A8)),
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.dmMono(color: const Color(0xFF4A5568), fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPipelineDivider() {
    return Container(
      margin: const EdgeInsets.only(left: 11.5, top: 4, bottom: 4),
      height: 16,
      width: 1,
      color: const Color(0xFF252D3D),
    );
  }

  Widget _buildLiveMap() {
    final directions = context.watch<DirectionsProvider>();
    
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentPosition ?? LatLng(widget.place.latitude!, widget.place.longitude!),
        initialZoom: 13,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.incredible_karnataka.app',
        ),
        if (directions.routePoints.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: directions.routePoints,
                color: const Color(0xFF00E5FF),
                strokeWidth: 4,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (_currentPosition != null)
              Marker(
                point: _currentPosition!,
                width: 40,
                height: 40,
                child: const Icon(LucideIcons.circle, color: Color(0xFF00E5FF), size: 20),
              ),
            Marker(
              point: LatLng(widget.place.latitude!, widget.place.longitude!),
              width: 40,
              height: 40,
              child: const Icon(LucideIcons.mapPin, color: Color(0xFFD91B23), size: 30),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDirectionsList() {
    final directions = context.watch<DirectionsProvider>();
    
    if (directions.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: CircularProgressIndicator(color: Color(0xFF00E5FF)),
        ),
      );
    }

    if (directions.error != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          directions.error!,
          style: GoogleFonts.dmMono(color: Colors.redAccent, fontSize: 11),
        ),
      );
    }

    final steps = directions.steps.isNotEmpty ? directions.steps : _getRealisticSteps();

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isLast = index == steps.length - 1;
        
        final instruction = step['instruction'] ?? step['dir'];
        final distance = step['distance']?.toString() ?? step['dist'];

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: index == 0 ? const Color(0xFF00E5FF) : Colors.white24,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white10,
                  ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    instruction,
                    style: GoogleFonts.inter(
                      color: index == 0 ? Colors.white : Colors.white70,
                      fontSize: 13,
                      fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  Text(
                    distance,
                    style: GoogleFonts.dmMono(color: const Color(0xFF4A5568), fontSize: 10),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildGuideSection() {
    final tips = [
      {"icon": LucideIcons.clock, "title": "Best Timing", "desc": "Visit early morning for a peaceful experience and to avoid the intense Kalaburagi heat."},
      {"icon": LucideIcons.shieldCheck, "title": "Route Safety", "desc": "NH 44 is well-paved, but watch for speed cams. Keep your vehicle tanked up after Anantapur."},
      {"icon": LucideIcons.navigation, "title": "Local Guidance", "desc": "Once near Honagunta, local signs are in Kannada. Don't hesitate to ask locals for 'Chandramba Temple'."},
    ];

    return Column(
      children: tips.map((tip) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E2535).withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF00E5FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(tip['icon'] as IconData, size: 18, color: const Color(0xFF00E5FF)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tip['title'] as String,
                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tip['desc'] as String,
                    style: GoogleFonts.inter(color: const Color(0xFF8A95A8), fontSize: 11, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("ABOUT THE PLACE", LucideIcons.info),
        const SizedBox(height: 16),
        Text(
          widget.place.detailedDescription ?? widget.place.description,
          style: GoogleFonts.inter(
            color: const Color(0xFF8A95A8),
            fontSize: 14,
            height: 1.7,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.place.tags.map((tag) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white10),
            ),
            child: Text(
              "#$tag",
              style: GoogleFonts.dmMono(color: const Color(0xFF4A5568), fontSize: 11),
            ),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, {Widget? trailing}) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF4A5568)),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.dmMono(
            color: const Color(0xFF4A5568),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        if (trailing != null) ...[
          const Spacer(),
          trailing,
        ],
      ],
    );
  }

  Widget _buildReviewsPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionTitle("REVIEWS", LucideIcons.messageSquare),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewsScreen(place: widget.place))),
              child: Text(
                "READ ALL",
                style: GoogleFonts.dmMono(color: const Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Consumer<ReviewProvider>(
          builder: (context, provider, child) {
            final reviews = provider.getReviewsForPlace(widget.place.name);
            if (reviews.isEmpty) {
              return Text(
                "No reviews yet. Be the first to share your experience!",
                style: GoogleFonts.inter(color: Colors.white24, fontSize: 13),
              );
            }
            final latest = reviews.first;
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: const Color(0xFF1E2535),
                        child: Text(latest.userName[0], style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 10)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        latest.userName,
                        style: GoogleFonts.inter(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Row(
                        children: List.generate(5, (index) => Icon(
                          LucideIcons.star,
                          size: 8,
                          color: index < latest.rating ? const Color(0xFFFFD700) : Colors.white12,
                        )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    latest.comment,
                    style: GoogleFonts.inter(color: const Color(0xFF8A95A8), fontSize: 13, height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
