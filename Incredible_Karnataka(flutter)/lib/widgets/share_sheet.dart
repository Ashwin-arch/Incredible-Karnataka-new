import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ShareSheet extends StatelessWidget {
  final String title;
  final String subtitle;

  const ShareSheet({
    super.key,
    required this.title,
    required this.subtitle,
  });

  static void show(BuildContext context, String title, String subtitle) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ShareSheet(title: title, subtitle: subtitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F1218).withOpacity(0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: Colors.white10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            "SHARE DISCOVERY",
            style: GoogleFonts.dmMono(
              color: const Color(0xFF00E5FF),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _buildShareGrid(),
          const SizedBox(height: 40),
          _buildLinkCopyRow(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildShareGrid() {
    final items = [
      {'icon': LucideIcons.messageCircle, 'label': 'WhatsApp', 'color': const Color(0xFF25D366)},
      {'icon': LucideIcons.instagram, 'label': 'Instagram', 'color': const Color(0xFFE4405F)},
      {'icon': LucideIcons.twitter, 'label': 'X (Twitter)', 'color': Colors.white},
      {'icon': LucideIcons.mail, 'label': 'Email', 'color': const Color(0xFFEA4335)},
    ];

    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.center,
      children: items.map((item) => _buildShareItem(
        item['icon'] as IconData,
        item['label'] as String,
        item['color'] as Color,
      )).toList(),
    );
  }

  Widget _buildShareItem(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildLinkCopyRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.link, color: Color(0xFF00E5FF), size: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "https://karnataka.tourism/$title",
              style: GoogleFonts.dmMono(color: Colors.white38, fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            "COPY",
            style: GoogleFonts.dmMono(
              color: const Color(0xFF00E5FF),
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
