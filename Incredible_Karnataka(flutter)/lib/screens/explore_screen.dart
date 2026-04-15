import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/translations.dart';
import '../providers/place_provider.dart';
import '../widgets/glass_card.dart';
import '../models/place.dart';
import '../widgets/place_details_popup.dart';
import '../widgets/auto_scrolling_category_row.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'saved_screen.dart';
import 'ai_pan_screen.dart';
import 'marketplace_screen.dart';

enum LocationStatus {
  initial,
  fetching,
  success,
  disabled,
  denied,
  deniedForever,
  error
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> with WidgetsBindingObserver {
  static bool _hasShowedSpotlight = false;
  LocationStatus _locationStatus = LocationStatus.initial;
  String _currentLocation = 'Detecting location...';
  String selectedCategory = 'all';
  int _currentPage = 0;
  Timer? _sliderTimer;
  final ScrollController _scrollController = ScrollController();
  final PageController _pageController = PageController();
  bool _isScrolling = false;
  Timer? _scrollTimer;
  
  final List<String> _karnatakaQuotes = [
    "One State, Many Worlds.",
    "The land of sandalwood, silk and spices.",
    "Where the past meets the future in a perfect blend of tradition and technology.",
    "The cradle of stone architecture and spiritual wisdom.",
  ];

  final List<Map<String, String>> _sliderItems = [
    {
      'image': 'assets/images/slider/hampi.png',
      'title': 'Hampi Ruins',
      'subtitle': 'Timeless Stone Chariot',
    },
    {
      'image': 'assets/images/slider/mysore.png',
      'title': 'Mysore Palace',
      'subtitle': 'The City of Palaces',
    },
    {
      'image': 'assets/images/slider/western_ghats.png',
      'title': 'Western Ghats',
      'subtitle': 'Misty Peaks & Waterfalls',
    },
    {
      'image': 'assets/images/slider/yakshagana.png',
      'title': 'Yakshagana',
      'subtitle': 'Vibrant Folklore & Art',
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fetchLocation();
    _startSliderTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShowedSpotlight) {
        _showSpotlightModal();
        _hasShowedSpotlight = true;
      }
    });

    _scrollController.addListener(() {
      if (!_isScrolling && mounted) {
        setState(() => _isScrolling = true);
      }
      _scrollTimer?.cancel();
      _scrollTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _isScrolling = false);
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sliderTimer?.cancel();
    _scrollTimer?.cancel();
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _startSliderTimer() {
    _sliderTimer?.cancel();
    _sliderTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController.hasClients) {
        int nextPage = (_currentPage + 1) % _sliderItems.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutQuart,
        );
      }
    });
  }


  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Retry location fetch when user returns from settings
      if (_locationStatus == LocationStatus.disabled || 
          _locationStatus == LocationStatus.denied || 
          _locationStatus == LocationStatus.error) {
        _fetchLocation();
      }
    }
  }

  Future<void> _fetchLocation() async {
    if (mounted) setState(() => _locationStatus = LocationStatus.fetching);
    
    // Fallback coordinates (Bengaluru)
    const double fallbackLat = 12.9716;
    const double fallbackLon = 77.5946;
    const String fallbackName = 'Bengaluru, Karnataka';

    bool serviceEnabled;
    LocationPermission permission;

    try {
      // 1. Service Check
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _useFallback(fallbackLat, fallbackLon, 'Location services disabled. Using Bengaluru.');
        return;
      }

      // 2. Permission Check
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _useFallback(fallbackLat, fallbackLon, 'Permission denied. Showing Bengaluru.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _useFallback(fallbackLat, fallbackLon, 'Permission restricted. Showing Bengaluru.');
        return;
      }

      // 3. Get Position
      // For Web, sometimes high accuracy or short timeouts cause frequent failures
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: kIsWeb ? LocationAccuracy.low : LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 20), // Increased timeout
      );
      
      if (mounted) {
        context.read<PlaceProvider>().updateLocation(ll.LatLng(position.latitude, position.longitude));
      }
      
      // 4. Geocoding (Reverse)
      if (!kIsWeb) {
        try {
          List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
          if (placemarks.isNotEmpty) {
            Placemark place = placemarks[0];
            String city = place.locality?.isNotEmpty == true ? place.locality! : (place.subAdministrativeArea ?? 'Unknown');
            String state = place.administrativeArea ?? '';
            if (mounted) {
              setState(() {
                _currentLocation = state.isNotEmpty ? '$city, $state' : city;
                _locationStatus = LocationStatus.success;
              });
            }
          }
        } catch (e) {
            if (mounted) {
              setState(() {
                _currentLocation = 'Detected Location';
                _locationStatus = LocationStatus.success;
              });
            }
        }
      } else {
        // Web Geocoding via Backend Proxy
        try {
          final response = await http.get(
            Uri.parse('http://localhost:3001/api/reverse-geocode?lat=${position.latitude}&lon=${position.longitude}'),
          ).timeout(const Duration(seconds: 5));

          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            final address = data['address'] ?? {};
            final city = address['city'] ?? address['town'] ?? address['village'] ?? address['suburb'] ?? 'Your Location';
            final state = address['state'] ?? 'Karnataka';
            
            if (mounted) {
              setState(() {
                _currentLocation = '$city, $state';
                _locationStatus = LocationStatus.success;
              });
            }
          } else {
            if (mounted) {
              setState(() {
                _currentLocation = 'Web Location';
                _locationStatus = LocationStatus.success;
              });
            }
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _currentLocation = 'Web Location';
              _locationStatus = LocationStatus.success;
            });
          }
        }
      }
    } catch (e) {
      debugPrint("Location Fetch Error: $e");
      _useFallback(fallbackLat, fallbackLon, 'Bengaluru (Fallback)');
    }
  }

  void _useFallback(double lat, double lon, String message) {
    if (!mounted) return;
    
    // Still update distances so the app works
    context.read<PlaceProvider>().updateLocation(ll.LatLng(lat, lon));
    
    setState(() {
      _currentLocation = message;
      _locationStatus = LocationStatus.success; // Treat fallback as a "success" so it glows orange & shows distances
    });
  }

  void _handleLocationAction() {
    switch (_locationStatus) {
      case LocationStatus.denied:
        _fetchLocation();
        break;
      case LocationStatus.disabled:
        if (!kIsWeb) Geolocator.openLocationSettings();
        break;
      case LocationStatus.deniedForever:
      case LocationStatus.error:
        if (!kIsWeb) Geolocator.openAppSettings();
        break;
      default:
        _fetchLocation();
    }
  }

  void _showLocationInstructions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFF1E152A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'How to enable location?',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'To show you the best of Karnataka near you, we need your location.',
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
            ),
            const SizedBox(height: 24),
            _buildStep(1, 'Open your phone Settings app.'),
            _buildStep(2, 'Tap on "Apps" or "Applications".'),
            _buildStep(3, 'Find and tap on "Incredible Karnataka".'),
            _buildStep(4, 'Tap on "Permissions", then select "Location".'),
            _buildStep(5, 'Choose "Allow while using the app".'),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Geolocator.openAppSettings();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('Go to App Settings', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number.toString(),
                style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tp = Provider.of<TranslationProvider>(context);
    final pp = Provider.of<PlaceProvider>(context);
    
    // Calculate crossAxisCount based on screen width
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 900 ? 3 : (screenWidth > 600 ? 2 : 1);
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildHeader(tp),
          _buildHeroSlider(),
          _buildSearchBar(tp),
          _buildCategories(tp),
          _buildPlaceGrid(pp, tp, crossAxisCount),
          _buildAIItinerarySection(),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Widget _buildHeader(TranslationProvider tp) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: GestureDetector(
                    onTap: _locationStatus != LocationStatus.success ? _handleLocationAction : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _locationStatus == LocationStatus.fetching ? LucideIcons.loader2 : LucideIcons.mapPin, 
                            color: AppColors.tertiary, 
                            size: 12
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _currentLocation.toUpperCase(),
                              style: Theme.of(context).textTheme.labelSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(LucideIcons.bookmark, color: Theme.of(context).colorScheme.onSurface, size: 20),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const SavedScreen()),
                        );
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      icon: Icon(LucideIcons.bell, color: Theme.of(context).colorScheme.onSurface, size: 20),
                      onPressed: () {},
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 16),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: _isScrolling ? 0.0 : 1.0,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AIPanScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.tertiary.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.tertiary.withOpacity(0.3)),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.tertiary.withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            LucideIcons.sparkles, 
                            color: AppColors.tertiary, 
                            size: 16
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              tp.translate('discoverKarnataka').toUpperCase(),
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Container(
              height: 2,
              width: 60,
              decoration: const BoxDecoration(
                gradient: AppColors.gradRajyotsava,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(TranslationProvider tp) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: GlassCard(
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: TextField(
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16),
            decoration: InputDecoration(
              hintText: tp.translate('searchHint').toUpperCase(),
              hintStyle: TextStyle(
                color: Theme.of(context).hintColor.withOpacity(0.5), 
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
              prefixIcon: const Icon(LucideIcons.search, color: AppColors.tertiary, size: 20),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategories(TranslationProvider tp) {
    final categories = [
      {'id': 'all', 'label': 'ALL GEMS', 'icon': LucideIcons.gem},
      {'id': 'market', 'label': 'MARKETPLACE', 'icon': LucideIcons.shoppingBag},
      {'id': 'heritage', 'label': tp.translate('heritage'), 'icon': LucideIcons.castle},
      {'id': 'nature', 'label': tp.translate('nature'), 'icon': LucideIcons.trees},
      {'id': 'food', 'label': tp.translate('food'), 'icon': LucideIcons.utensils},
      {'id': 'adventure', 'label': tp.translate('adventure'), 'icon': LucideIcons.mountain},
    ];

    return SliverToBoxAdapter(
      child: Container(
        height: 60,
        margin: const EdgeInsets.symmetric(vertical: 24),
        child: AutoScrollingCategoryRow(
          children: categories.map((cat) {
            final isSelected = selectedCategory == cat['id'];
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GlassCard(
                borderRadius: 30,
                onTap: () {
                  if (cat['id'] == 'market') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MarketplaceScreen()));
                    return;
                  }
                  setState(() => selectedCategory = cat['id'] as String);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isSelected ? AppColors.tertiary.withOpacity(0.5) : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        cat['icon'] as IconData,
                        size: 16,
                        color: isSelected ? AppColors.tertiary : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        (cat['label'] as String).toUpperCase(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPlaceGrid(PlaceProvider pp, TranslationProvider tp, int crossAxisCount) {
    final filteredPlaces = selectedCategory == 'all'
        ? pp.places
        : pp.places.where((p) => p.category.toLowerCase() == selectedCategory.toLowerCase()).toList();

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: 340, // Consistent height for grid items
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final place = filteredPlaces[index];
            return _buildPlaceCard(place, pp);
          },
          childCount: filteredPlaces.length,
        ),
      ),
    );
  }
  Widget _buildPlaceCard(Place place, PlaceProvider pp) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => PlaceDetailsPopup(place: place),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow.withOpacity(0.8),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image / Header
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: place.getDisplayImage().startsWith('http')
                        ? Image.network(
                            place.getDisplayImage(),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => _buildImagePlaceholder(),
                          )
                        : Image.asset(
                            place.getDisplayImage(),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => _buildImagePlaceholder(),
                          ),
                  ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GlassCard(
                    padding: const EdgeInsets.all(8),
                    borderRadius: 12,
                    onTap: () => pp.toggleSave(place.id ?? 0),
                    child: Icon(
                      pp.isSaved(place.id ?? 0) ? LucideIcons.check : LucideIcons.bookmark,
                      color: pp.isSaved(place.id ?? 0) ? AppColors.yellow : Colors.white,
                      size: 16,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Text(
                      place.category.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Details
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(LucideIcons.mapPin, size: 12, color: Theme.of(context).hintColor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          place.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(LucideIcons.star, color: AppColors.yellow, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            place.rating?.toString() ?? "4.5",
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          place.dynamicDistance ?? place.distance ?? 'Nearby',
                          style: const TextStyle(color: AppColors.orange, fontSize: 11, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildHeroSlider() {
    return SliverToBoxAdapter(
      child: Container(
        height: 500, // Scaled down from 600
        margin: const EdgeInsets.symmetric(vertical: 12), // Reduced from 20
        child: PageView.builder(
          controller: _pageController,
          itemCount: _sliderItems.length,
          onPageChanged: (int page) {
            setState(() {
              _currentPage = page;
            });
          },
          itemBuilder: (context, index) {
            final slide = _sliderItems[index];
            return AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                double value = 1.0;
                if (_pageController.position.haveDimensions) {
                  value = _pageController.page! - index;
                  value = (1 - (value.abs() * 0.2)).clamp(0.0, 1.0);
                }
                return Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    height: Curves.easeOutCubic.transform(value) * 500,
                    width: double.infinity,
                    child: child,
                  ),
                );
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Image.asset(
                      slide['image']!,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => _buildSliderPlaceholder(),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.surface.withOpacity(0.95),
                          AppColors.surface.withOpacity(0.0),
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.center,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 40,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getEditorialPrefix(slide['title']!).toUpperCase(),
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 48,
                            height: 0.9,
                            color: Theme.of(context).brightness == Brightness.light ? AppColors.yellow : Colors.white,
                          ),
                        ),
                        ShaderMask(
                          shaderCallback: (bounds) => AppColors.gradRajyotsava.createShader(bounds),
                          child: Text(
                            slide['title']!.toUpperCase(),
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 48,
                              height: 0.9,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                                Text(
                                  _karnatakaQuotes[index % _karnatakaQuotes.length],
                                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                    fontSize: 18,
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FontStyle.italic,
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
      ),
    );
  }

  String _getHeroMarketingText(String title) {
    switch (title.toLowerCase()) {
      case 'hampi ruins': return 'Walk through the corridors of history';
      case 'mysore palace': return 'Experience the grandeur of royalty';
      case 'western ghats': return 'Find yourself in the cradle of nature';
      case 'yakshagana': return 'Witness the colors of living legend';
      default: return 'Discover the magic of Karnataka';
    }
  }

  String _getEditorialPrefix(String title) {
    switch (title.toLowerCase()) {
      case 'hampi ruins': return 'Ancient';
      case 'mysore palace': return 'Regal';
      case 'western ghats': return 'Pristine';
      case 'yakshagana': return 'Vibrant';
      default: return 'Timeless';
    }
  }

  Widget _buildSliderPlaceholder() {
    return Container(
      color: Colors.white.withOpacity(0.05),
      child: const Center(
        child: Icon(LucideIcons.image, color: Colors.white10, size: 40),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.surfaceLow,
      child: const Center(
        child: Icon(LucideIcons.image, color: AppColors.muted, size: 24),
      ),
    );
  }

  Future<void> _showSpotlightModal() async {
    final random = Random();
    final spotlights = [
      {'title': 'Chikmagalur Mist', 'tag': 'Nature Escape', 'image': 'assets/images/slider/western_ghats.png'},
      {'title': 'Saffron Trails', 'tag': 'Taste of Karnataka', 'image': 'assets/images/slider/mysore.png'},
      {'title': 'Hampi Echoes', 'tag': 'Heritage Soul', 'image': 'assets/images/slider/hampi.png'},
      {'title': 'Coastal Rhythms', 'tag': 'Vibrant Arts', 'image': 'assets/images/slider/yakshagana.png'},
    ];
    final selectedSpotlight = spotlights[random.nextInt(spotlights.length)];
    
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Weekly Spotlight",
      barrierColor: Colors.black.withOpacity(0.8),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "WEEKLY",
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 4),
                          ),
                          ShaderMask(
                            shaderCallback: (bounds) => AppColors.gradRajyotsava.createShader(bounds),
                            child: Text(
                              "SPOTLIGHT",
                              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                fontSize: 28,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.x, color: Colors.white, size: 24),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 380, // Increased height for single card impact
                    width: double.infinity,
                    child: _buildBentoItem(
                      title: selectedSpotlight['title']!,
                      tag: selectedSpotlight['tag']!,
                      image: selectedSpotlight['image']!,
                      flex: 15,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    borderRadius: 20,
                    onTap: () => Navigator.pop(context),
                    child: Center(
                      child: Text(
                        "DISCOVER NOW",
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10 * anim1.value, sigmaY: 10 * anim1.value),
          child: FadeTransition(
            opacity: anim1,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.0).animate(CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic)),
              child: child,
            ),
          ),
        );
      },
    );
  }

  Widget _buildBentoItem({
    required String title,
    required String tag,
    required String image,
    required int flex,
  }) {
    return GlassCard(
      hasGoldLeak: flex == 15, // Updated from 2
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            image,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) => _buildSliderPlaceholder(),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.surface.withOpacity(0.8),
                  AppColors.surface.withOpacity(0.0),
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tag.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 8),
                ),
                const SizedBox(height: 4),
                Text(
                  title.toUpperCase(),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: flex == 15 ? 20 : 14, // Scaled down from 28:18
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIItinerarySection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          hasGoldLeak: true,
          borderRadius: 32,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.yellow.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(LucideIcons.sparkles, color: AppColors.yellow, size: 20),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    "MEET SAAVITRI",
                    style: TextStyle(
                      color: AppColors.yellow,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                "YOUR KARNATAKA GUIDE, POWERED BY AI.",
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontSize: 24,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Explore stories, crafts, hidden gems, and experiences with Saavitri — Karnataka's AI cultural companion.",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AIPanScreen()),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradRajyotsava,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.orange.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      "CHAT WITH SAAVITRI →",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
