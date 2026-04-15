import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/video_provider.dart';

const Color orangeAccent = Color(0xFFF59E51);
const Color yellowAccent = Color(0xFFF8D299);

class VideoUploadScreen extends StatefulWidget {
  const VideoUploadScreen({super.key});

  @override
  State<VideoUploadScreen> createState() => _VideoUploadScreenState();
}

class _VideoUploadScreenState extends State<VideoUploadScreen> {
  Color get bgColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF0F0F0F) : Colors.white;
  Color get textColor => Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;
  Color get subtleText => Theme.of(context).brightness == Brightness.dark ? Colors.white54 : Colors.black54;
  Color get borderColor => Theme.of(context).brightness == Brightness.dark ? Colors.white10 : const Color(0xFFE0E0E0);
  Color get surfaceColor => Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : const Color(0xFFF9F9F9);

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _tagsController = TextEditingController();
  String _selectedCategory = "Nature";
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  File? _thumbnailFile;
  File? _videoFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickThumbnail() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _thumbnailFile = File(image.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> _pickVideo() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
      );
      if (result != null) {
        setState(() {
          _videoFile = File(result.files.single.path!);
        });
      }
    } catch (e) {
      debugPrint("Error picking video: $e");
    }
  }

  void _startUpload() async {
    if (_titleController.text.isEmpty || _thumbnailFile == null || _videoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a video, a thumbnail, and enter a title")),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    try {
      var request = http.MultipartRequest('POST', Uri.parse('http://127.0.0.1:8000/upload'));
      
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) request.headers['Authorization'] = 'Bearer $token';

      request.fields['title'] = _titleController.text;
      request.fields['description'] = _descController.text;
      request.fields['tags'] = _tagsController.text;
      request.fields['author'] = "Local Explorer";
      request.fields['category'] = _selectedCategory;
      
      request.files.add(await http.MultipartFile.fromPath('video', _videoFile!.path));
      request.files.add(await http.MultipartFile.fromPath('thumbnail', _thumbnailFile!.path));

      // Simulate upload progress
      for (int i = 0; i <= 90; i += 10) {
        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
        setState(() {
          _uploadProgress = i / 100;
        });
      }

      var response = await request.send();

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 202) {
        setState(() {
          _uploadProgress = 1.0;
        });
        
        await context.read<VideoProvider>().fetchVideos();

        if (!mounted) return;
        
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: bgColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text("Upload Successful", style: GoogleFonts.syne(color: textColor, fontWeight: FontWeight.bold)),
            content: Text("Your video has been posted and is processing in the background for streaming!", style: GoogleFonts.dmSans(color: subtleText)),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Back to feed
                },
                child: const Text("Awesome", style: TextStyle(color: orangeAccent, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      } else {
        final bodyText = await response.stream.bytesToString();
        throw Exception("Server failed: ${response.statusCode} - $bodyText");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isUploading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        leading: IconButton(
          icon: const Icon(LucideIcons.x),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Upload Video",
          style: GoogleFonts.syne(fontWeight: FontWeight.bold, fontSize: 18, color: textColor),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            children: [
              Text(
                "Transcoded to HLS for global streaming",
                style: GoogleFonts.dmSans(color: subtleText, fontSize: 14),
              ),
              const SizedBox(height: 24),
              _buildModernPreview(),
              const SizedBox(height: 32),
              _buildLabel("Title *"),
              _buildTextField(_titleController, "Enter video title"),
              const SizedBox(height: 20),
              _buildLabel("Description"),
              _buildTextField(_descController, "Describe your video...", maxLines: 3),
              const SizedBox(height: 20),
              _buildLabel("Tags"),
              _buildTextField(_tagsController, "travel, vlog, karnataka"),
              const SizedBox(height: 32),
              
              if (_isUploading)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Uploading...", style: GoogleFonts.dmSans(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                          Text("${(_uploadProgress * 100).toInt()}%", style: GoogleFonts.dmSans(fontWeight: FontWeight.bold, fontSize: 14, color: orangeAccent)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _uploadProgress,
                        backgroundColor: borderColor,
                        valueColor: const AlwaysStoppedAnimation<Color>(orangeAccent),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ),
                ),

              ElevatedButton.icon(
                onPressed: _isUploading ? null : _startUpload,
                icon: const Icon(LucideIcons.uploadCloud, size: 20),
                label: Text(_isUploading ? "Uploading..." : "Upload & Stream", style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: orangeAccent,
                  disabledBackgroundColor: subtleText,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: GoogleFonts.dmSans(
          color: subtleText,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: GoogleFonts.dmSans(color: textColor, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.dmSans(color: subtleText.withOpacity(0.5), fontSize: 15),
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: orangeAccent, width: 2),
        ),
      ),
    );
  }

  Widget _buildModernPreview() {
    return InkWell(
      onTap: _isUploading ? null : () async {
        await _pickVideo();
        if (_videoFile != null) {
          await _pickThumbnail();
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: yellowAccent.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.video, color: orangeAccent, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              _videoFile != null ? "Video selected!" : "Tap to pick video file",
              style: GoogleFonts.syne(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: textColor,
              ),
            ),
            if (_videoFile == null) ...[
              const SizedBox(height: 6),
              Text(
                "Upload MP4, MKV, or WebM",
                style: GoogleFonts.dmSans(
                  color: subtleText,
                  fontSize: 13,
                ),
              ),
            ],
            if (_thumbnailFile != null) ...[
              const SizedBox(height: 16),
              Divider(color: borderColor),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.image, size: 16, color: subtleText),
                  const SizedBox(width: 8),
                  Text("Thumbnail attached", style: GoogleFonts.dmSans(color: subtleText, fontSize: 13, fontWeight: FontWeight.bold)),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }
}
