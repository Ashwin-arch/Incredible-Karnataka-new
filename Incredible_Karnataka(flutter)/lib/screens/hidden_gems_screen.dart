import 'dart:convert';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/place_provider.dart';
import '../models/place.dart';
import 'package:google_fonts/google_fonts.dart';
import 'video_directions_screen.dart';
import '../widgets/share_sheet.dart';
import '../widgets/place_details_popup.dart';
import '../core/theme.dart';
import '../widgets/glass_card.dart';

class HiddenGemsScreen extends StatefulWidget {
  const HiddenGemsScreen({super.key});

  @override
  State<HiddenGemsScreen> createState() => _HiddenGemsScreenState();
}

class _HiddenGemsScreenState extends State<HiddenGemsScreen> {
  final MapController _mapController = MapController();
  final Set<String> _selectedCategories = {};
  List<dynamic>? _karnatakaBoundary;
  String _currentMapTheme = 'dark';

  @override
  void initState() {
    super.initState();
    _loadBoundary();
  }

  Future<void> _loadBoundary() async {
    try {
      final String response = await rootBundle.loadString('assets/karnataka_boundary.json');
      final data = json.decode(response);
      setState(() {
        _karnatakaBoundary = data['features'];
      });
    } catch (e) {
      debugPrint("Error loading boundary: $e");
    }
  }

  String _getMapUrlTemplate() {
    switch (_currentMapTheme) {
      case 'light':
        return 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png';
      case 'satellite':
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case 'dark':
      default:
        return 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
    }
  }

  Widget _buildMapThemeMenu({bool isCompact = false}) {
    return PopupMenuButton<String>(
      onSelected: (value) => setState(() => _currentMapTheme = value),
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: const Color(0xFF1E293B),
      itemBuilder: (context) => [
        _buildThemeMenuItem('dark', 'Dark Map', LucideIcons.moon),
        _buildThemeMenuItem('light', 'Light Map', LucideIcons.sun),
        _buildThemeMenuItem('satellite', 'Satellite', LucideIcons.satellite),
      ],
      child: isCompact 
        ? Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: const Icon(LucideIcons.layers, color: Colors.white, size: 18),
          )
        : Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.layers, color: Colors.white, size: 20),
          ),
    );
  }

  PopupMenuItem<String> _buildThemeMenuItem(String value, String label, IconData icon) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: _currentMapTheme == value ? Colors.lightBlueAccent : Colors.white70, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.outfit(
              color: _currentMapTheme == value ? Colors.lightBlueAccent : Colors.white,
              fontWeight: _currentMapTheme == value ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
  void _onToggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final placeProvider = context.watch<PlaceProvider>();
    final allPlaces = placeProvider.places.where((p) => p.latitude != null).toList();
    final userLocation = placeProvider.userLocation;
    
    // Get unique categories and their counts
    final Map<String, int> categories = {};
    for (var p in allPlaces) {
      categories[p.category] = (categories[p.category] ?? 0) + 1;
    }

    // Logic: Initially unselected. If nothing selected, show NOTHING (or all if specified, but user said "keep all the location unselected")
    final visiblePlaces = _selectedCategories.isEmpty 
        ? [] // All unselected by default
        : allPlaces.where((p) => _selectedCategories.contains(p.category)).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      drawer: _buildSidebar(categories, allPlaces.length, visiblePlaces.length),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: GlassCard(
              padding: const EdgeInsets.all(8),
              borderRadius: 12,
              child: Icon(LucideIcons.menu, color: Theme.of(context).colorScheme.onSurface, size: 20),
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          "HIDDEN GEMS".toUpperCase(),
          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: _buildMapThemeMenu(isCompact: true),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(15.3173, 75.7139), // Center of Karnataka
              initialZoom: 7,
              minZoom: 6,
              maxZoom: 18,
            ),
            children: [
              TileLayer(
                urlTemplate: _getMapUrlTemplate(),
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.incrediblekarnataka.karnataka_tourism',
                retinaMode: RetinaMode.isHighDensity(context),
              ),
              if (_karnatakaBoundary != null)
                PolylineLayer(
                  polylines: [
                    for (var feature in _karnatakaBoundary!)
                      if (feature['geometry']['type'] == 'Polygon')
                        Polyline(
                          points: (feature['geometry']['coordinates'][0] as List)
                              .map((coords) => LatLng(coords[1].toDouble(), coords[0].toDouble()))
                              .toList(),
                          color: const Color(0xFFF58220).withOpacity(0.6),
                          strokeWidth: 3,
                        )
                      else if (feature['geometry']['type'] == 'MultiPolygon')
                        for (var polygon in feature['geometry']['coordinates'])
                          Polyline(
                            points: (polygon[0] as List)
                                .map((coords) => LatLng(coords[1].toDouble(), coords[0].toDouble()))
                                .toList(),
                            color: const Color(0xFFF58220).withOpacity(0.6),
                            strokeWidth: 3,
                          ),
                  ],
                ),
              // Inner glow effect for boundary
              if (_karnatakaBoundary != null)
                PolylineLayer(
                  polylines: [
                    for (var feature in _karnatakaBoundary!)
                      if (feature['geometry']['type'] == 'Polygon')
                        Polyline(
                          points: (feature['geometry']['coordinates'][0] as List)
                              .map((coords) => LatLng(coords[1].toDouble(), coords[0].toDouble()))
                              .toList(),
                          color: const Color(0xFFFFCD00).withOpacity(0.3),
                          strokeWidth: 1,
                        )
                      else if (feature['geometry']['type'] == 'MultiPolygon')
                        for (var polygon in feature['geometry']['coordinates'])
                          Polyline(
                            points: (polygon[0] as List)
                                .map((coords) => LatLng(coords[1].toDouble(), coords[0].toDouble()))
                                .toList(),
                            color: const Color(0xFFFFCD00).withOpacity(0.3),
                            strokeWidth: 1,
                          ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  ...visiblePlaces.map((place) => Marker(
                        point: LatLng(place.latitude!, place.longitude!),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () {
                            _mapController.move(LatLng(place.latitude!, place.longitude!), 10);
                            showDialog(
                              context: context,
                              builder: (ctx) => PlaceDetailsPopup(place: place),
                            );
                          },
                          child: _buildMarker(place),
                        ),
                      )).toList(),
                  if (userLocation != null)
                    Marker(
                      point: userLocation,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Center(
                          child: Icon(LucideIcons.circle, color: Colors.blue, size: 14),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          // Filter Bar
          Positioned(
            top: 120,
            left: 0,
            right: 0,
            child: _buildFilterBar(categories),
          ),
          // Floating Action Buttons for Map (Inside Stack, outside FlutterMap)
          Positioned(
            bottom: 120,
            right: 20,
            child: Column(
              children: [
                if (userLocation != null)
                  FloatingActionButton.small(
                    heroTag: 'center_on_me',
                    onPressed: () => _mapController.move(userLocation, 12),
                    backgroundColor: const Color(0xFF1E293B),
                    foregroundColor: Colors.white,
                    child: const Icon(LucideIcons.locate, size: 18),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarker(Place place) {
    Color markerColor = AppColors.tertiary;
    if (place.category.toLowerCase() == 'food') markerColor = AppColors.orange;
    if (place.category.toLowerCase() == 'heritage') markerColor = AppColors.primaryContainer;

    return Container(
      decoration: BoxDecoration(
        color: markerColor.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: markerColor, width: 2),
      ),
      child: Center(
        child: Icon(
          _getIconForCategory(place.category),
          color: markerColor,
          size: 16,
        ),
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'religious': return LucideIcons.sparkles;
      case 'heritage': return LucideIcons.landmark;
      case 'nature': return LucideIcons.trees;
      case 'adventure': return LucideIcons.mountain;
      case 'food': return LucideIcons.utensils;
      default: return LucideIcons.mapPin;
    }
  }

  Widget _buildSidebar(Map<String, int> categories, int total, int visible) {
    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "HIDDEN GEMS".toUpperCase(),
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 28),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 2,
                        width: 40,
                        decoration: const BoxDecoration(
                          gradient: AppColors.gradRajyotsava,
                        ),
                      ),
                      const SizedBox(height: 24),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        hasGoldLeak: true,
                        child: Row(
                          children: [
                            const Icon(LucideIcons.map, color: AppColors.tertiary),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "$visible ACTIVE",
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface, 
                                    fontWeight: FontWeight.w900, 
                                    fontSize: 12
                                  ),
                                ),
                                Text(
                                  "showing curated gems",
                                  style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Text(
                    "CATEGORIES",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.light 
                        ? AppColors.orange 
                        : AppColors.secondary,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: categories.entries.map((entry) {
                      final cat = entry.key;
                      final count = entry.value;
                      final isSelected = _selectedCategories.contains(cat);
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: GlassCard(
                          onTap: () => _onToggleCategory(cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: isSelected 
                                ? (Theme.of(context).brightness == Brightness.light 
                                    ? AppColors.orange.withOpacity(0.1) 
                                    : Colors.white.withOpacity(0.05))
                                : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _getIconForCategory(cat),
                                  color: isSelected ? AppColors.tertiary : AppColors.muted,
                                  size: 18,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    cat.toUpperCase(),
                                    style: TextStyle(
                                      color: isSelected 
                                        ? (Theme.of(context).brightness == Brightness.light ? AppColors.orange : Colors.white)
                                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Text(
                                  count.toString(),
                                  style: TextStyle(
                                    color: isSelected 
                                      ? (Theme.of(context).brightness == Brightness.light ? AppColors.orange : AppColors.tertiary)
                                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCoordinates(BuildContext context, Place place) {
    if (place.latitude == null || place.longitude == null) return;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('GPS Coordinates', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Navigate to this exact location using:', style: GoogleFonts.outfit(color: Colors.white70)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.mapPin, color: Color(0xFFF58220), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${place.latitude!.toStringAsFixed(6)}, ${place.longitude!.toStringAsFixed(6)}',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Close', style: GoogleFonts.outfit(color: const Color(0xFFB89EC4))),
          ),
        ],
      ),
    );
  }


  Widget _buildFilterBar(Map<String, int> categories) {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: PopupMenuButton<String>(
          offset: const Offset(0, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          color: Theme.of(context).colorScheme.surface.withOpacity(0.95),
          onSelected: (cat) => _onToggleCategory(cat),
          itemBuilder: (context) => categories.keys.map((cat) {
            final isSelected = _selectedCategories.contains(cat);
            return PopupMenuItem<String>(
              value: cat,
              child: Row(
                children: [
                  Icon(
                    _getIconForCategory(cat),
                    size: 16,
                    color: isSelected 
                      ? (Theme.of(context).brightness == Brightness.light ? AppColors.orange : AppColors.tertiary)
                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    cat.toUpperCase(),
                    style: GoogleFonts.outfit(
                      color: isSelected 
                        ? (Theme.of(context).brightness == Brightness.light ? AppColors.orange : Colors.white)
                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w400,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                  const Spacer(),
                  if (isSelected)
                    const Icon(LucideIcons.checkCircle2, color: AppColors.tertiary, size: 14),
                ],
              ),
            );
          }).toList(),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderRadius: 15,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.filter, color: AppColors.tertiary, size: 18),
                const SizedBox(width: 10),
                Text(
                  _selectedCategories.isEmpty 
                    ? "SELECT CATEGORIES" 
                    : "${_selectedCategories.length} SELECTED",
                  style: GoogleFonts.outfit(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  LucideIcons.chevronDown, 
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), 
                  size: 14
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
