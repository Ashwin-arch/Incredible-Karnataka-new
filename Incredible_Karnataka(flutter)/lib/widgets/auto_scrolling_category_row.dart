import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class AutoScrollingCategoryRow extends StatefulWidget {
  final List<Widget> children;
  
  const AutoScrollingCategoryRow({super.key, required this.children});

  @override
  State<AutoScrollingCategoryRow> createState() => _AutoScrollingCategoryRowState();
}

class _AutoScrollingCategoryRowState extends State<AutoScrollingCategoryRow> {
  final ScrollController _scrollController = ScrollController();
  Timer? _timer;
  bool _isForward = true;
  bool _userInteracting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!mounted || !_scrollController.hasClients || _userInteracting) return;
      
      final maxScroll = _scrollController.position.maxScrollExtent;
      if (maxScroll <= 0) return;

      double offset = _scrollController.offset;
      const double step = 1.0; 

      if (_isForward) {
        offset += step;
        if (offset >= maxScroll) {
          offset = maxScroll;
          _isForward = false;
        }
      } else {
        offset -= step;
        if (offset <= 0) {
          offset = 0;
          _isForward = true;
        }
      }

      // Using jumpTo provides smooth continuous updates without animation fights
      _scrollController.jumpTo(offset);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _userInteracting = true,
      onExit: (_) => _userInteracting = false,
      child: GestureDetector(
        onPanDown: (_) => _userInteracting = true,
        onPanEnd: (_) => _userInteracting = false,
        onPanCancel: () => _userInteracting = false,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
            scrollbars: false,
          ),
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: widget.children,
            ),
          ),
        ),
      ),
    );
  }
}
