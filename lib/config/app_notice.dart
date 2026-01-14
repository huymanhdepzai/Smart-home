import 'dart:async';
import 'package:flutter/material.dart';

import 'app_colors.dart';

enum NoticeType { success, error, warning }

class AppNotice {
  AppNotice._();

  static OverlayEntry? _entry;
  static Timer? _timer;

  static void show(
      BuildContext context, {
        required String message,
        NoticeType type = NoticeType.success,
        Duration duration = const Duration(seconds: 4),
        VoidCallback? onTap,
      }) {
    hide();

    final overlay = Overlay.of(context, rootOverlay: true);
    if (overlay == null) return;

    _entry = OverlayEntry(
      builder: (_) => _TopNotice(
        message: message,
        type: type,
        onClose: hide,
        onTap: onTap,
      ),
    );

    overlay.insert(_entry!);

    _timer = Timer(duration, () => hide());
  }

  static void success(BuildContext context, String message, {Duration? duration}) {
    show(context, message: message, type: NoticeType.success, duration: duration ?? const Duration(seconds: 2));
  }

  static void error(BuildContext context, String message, {Duration? duration}) {
    show(context, message: message, type: NoticeType.error, duration: duration ?? const Duration(seconds: 3));
  }

  static void warning(BuildContext context, String message, {Duration? duration}) {
    show(context, message: message, type: NoticeType.warning, duration: duration ?? const Duration(seconds: 3));
  }

  static void hide() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}

class _TopNotice extends StatefulWidget {
  final String message;
  final NoticeType type;
  final VoidCallback onClose;
  final VoidCallback? onTap;

  const _TopNotice({
    required this.message,
    required this.type,
    required this.onClose,
    this.onTap,
  });

  @override
  State<_TopNotice> createState() => _TopNoticeState();
}

class _TopNoticeState extends State<_TopNotice> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _slide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctl, curve: Curves.easeOutCubic));

    _ctl.forward();
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Color _bg() {
    switch (widget.type) {
      case NoticeType.success:
        return const Color(0xFF005C09);
      case NoticeType.error:
        return const Color(0xFF8F0000);
      case NoticeType.warning:
        return const Color(0xFFCD7D00);
    }
  }

  Color _border() {
    switch (widget.type) {
      case NoticeType.success:
        return const Color(0xFF2E7D32);
      case NoticeType.error:
        return const Color(0xFFC62828);
      case NoticeType.warning:
        return const Color(0xFFF9A825);
    }
  }

  IconData _icon() {
    switch (widget.type) {
      case NoticeType.success:
        return Icons.check_circle;
      case NoticeType.error:
        return Icons.error;
      case NoticeType.warning:
        return Icons.warning_amber_rounded;
    }
  }

  Color _iconColor() => _border();

  @override
  Widget build(BuildContext context) {
    // chiếm toàn màn hình overlay nhưng chỉ hiển thị 1 banner trên cùng
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: SlideTransition(
          position: _slide,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                onTap: widget.onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    // color: _bg().withOpacity(0.25),
                    // borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.transparent, width: 1.2),
                    // boxShadow: [
                    //   BoxShadow(
                    //     blurRadius: 14,
                    //     offset: const Offset(0, 6),
                    //     color: _bg().withOpacity(0.12),
                    //   )
                    // ],
                  ),
                  child: Row(
                    children: [
                      Icon(_icon(), color: _iconColor()),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.message,
                          style: TextStyle(fontSize: 14, color: _bg(), fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // InkWell(
                      //   onTap: widget.onClose,
                      //   borderRadius: BorderRadius.circular(999),
                      //   child: const Padding(
                      //     padding: EdgeInsets.all(6.0),
                      //     child: Icon(Icons.close, size: 18, color: AppColors.mainColor),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
