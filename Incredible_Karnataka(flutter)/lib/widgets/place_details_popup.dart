import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/place.dart';
import '../providers/place_provider.dart';
import '../screens/video_directions_screen.dart';
import '../core/theme.dart';
import 'share_sheet.dart';

class PlaceDetailsPopup extends StatelessWidget {
  final Place place;

  const PlaceDetailsPopup({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final imageUrl = place.getDisplayImage();
    final isAsset = !imageUrl.startsWith('http');

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 30,
              offset: const Offset(0, 10),
            )
          ]
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Stack(
                children: [
                  _buildPlaceholder(),
                  isAsset
                      ? Image.asset(
                          imageUrl,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                        )
                      : Image.network(
                          imageUrl,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return _buildPlaceholder();
                          },
                          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                        ),
                ],
              ),
            ),
            
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.name,
                                style: GoogleFonts.outfit(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(LucideIcons.mapPin, size: 12, color: AppColors.yellow),
                                  const SizedBox(width: 4),
                                  Text(
                                    place.district ?? place.location,
                                    style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        StatefulBuilder(
                          builder: (context, setStateLocal) {
                            final provider = context.read<PlaceProvider>();
                            final isSaved = provider.isSaved(place.id ?? 0);
                            return IconButton(
                              icon: Icon(
                                LucideIcons.bookmark,
                                color: isSaved ? AppColors.yellow : AppColors.muted,
                              ),
                              onPressed: () {
                                provider.toggleSave(place.id ?? 0);
                                setStateLocal(() {});
                              },
                            );
                          }
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.share2, color: AppColors.muted),
                          onPressed: () => ShareSheet.show(context, place.name, place.district ?? "Karnataka"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (place.detailedDescription != null || place.description.isNotEmpty)
                      Text(
                        place.detailedDescription ?? place.description,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8), fontSize: 14, height: 1.6),
                      ),
                    const SizedBox(height: 20),
                    if (place.highlights.isNotEmpty) ...[
                      Text(
                        "HIGHLIGHTS",
                        style: TextStyle(color: Theme.of(context).hintColor, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 2),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: place.highlights.map((h) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.yellow.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.yellow.withOpacity(0.2)),
                          ),
                          child: Text(
                            h,
                            style: const TextStyle(color: AppColors.yellow, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        )).toList(),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),
            
            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Theme.of(context).dividerColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text("Close", style: GoogleFonts.outfit(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => VideoDirectionsScreen(place: place),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orange,
                        foregroundColor: AppColors.bgDeep,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(LucideIcons.navigation2, size: 18),
                      label: Text("Directions", style: GoogleFonts.outfit(fontWeight: FontWeight.w900)),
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

  Widget _buildPlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
      ),
      child: const Center(child: Icon(LucideIcons.cameraOff, size: 40, color: Colors.white24)),
    );
  }
}
