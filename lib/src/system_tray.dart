import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'layout.dart';
import 'row.dart';
import 'system_tray_model.dart';
import 'system_tray_platform_stub.dart'
    if (dart.library.io) 'system_tray_platform_native.dart'
    as platform;
import 'theme.dart';

export 'system_tray_model.dart' show TrTrayMenuItem;

/// Registers a native system tray icon and its operating-system menu.
///
/// The [iconPath] may reference an app asset or an absolute file path. This
/// widget takes no space in the Flutter layout. Use [TrSystemTrayPreview] to
/// show the same menu interaction inside an example or documentation page.
class TrSystemTray extends StatefulWidget {
  const TrSystemTray({
    super.key,
    required this.iconPath,
    required this.items,
    this.tooltip = 'TR Flutter UI',
    this.onError,
  });

  final String iconPath;
  final String tooltip;
  final List<TrTrayMenuItem> items;
  final void Function(Object error, StackTrace stackTrace)? onError;

  @override
  State<TrSystemTray> createState() => _TrSystemTrayState();
}

class _TrSystemTrayState extends State<TrSystemTray> {
  final _tray = platform.TrayPlatform();

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(TrSystemTray oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.iconPath != widget.iconPath ||
        oldWidget.tooltip != widget.tooltip ||
        oldWidget.items != widget.items) {
      _sync();
    }
  }

  Future<void> _sync() async {
    try {
      await _tray.configure(
        iconPath: widget.iconPath,
        tooltip: widget.tooltip,
        items: widget.items,
      );
    } catch (error, stackTrace) {
      if (!mounted) return;
      widget.onError?.call(error, stackTrace);
      if (widget.onError == null) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'tr_flutter_ui',
            context: ErrorDescription('while configuring TrSystemTray'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    unawaited(_tray.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// In-page preview for a system tray menu.
class TrSystemTrayPreview extends StatelessWidget {
  const TrSystemTrayPreview({
    super.key,
    required this.items,
    this.icon = LucideIcons.panelBottomOpen,
  });

  final List<TrTrayMenuItem> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return MenuAnchor(
      animated: true,
      alignmentOffset: const Offset(0, -4),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(ui.canvas),
        shadowColor: const WidgetStatePropertyAll(Colors.black26),
        elevation: const WidgetStatePropertyAll(4),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(4)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            side: BorderSide(color: ui.line),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      menuChildren: [
        for (final entry in items)
          if (entry.isSeparator)
            const TrDivider(spacing: 4, horizontalInset: 12)
          else
            Padding(
              padding: const EdgeInsets.all(4),
              child: MenuItemButton(
                onPressed: entry.enabled ? entry.onPressed : null,
                clipBehavior: Clip.antiAlias,
                style: ButtonStyle(
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                  minimumSize: const WidgetStatePropertyAll(Size(192, 44)),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                child: SizedBox(
                  width: 192,
                  child: TrRow(
                    title: Text(entry.label),
                    enabled: entry.enabled,
                    minHeight: 44,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: Colors.transparent,
                  ),
                ),
              ),
            ),
      ],
      builder: (context, controller, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: ui.soft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ui.line),
        ),
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(LucideIcons.wifi, color: ui.muted, size: 16),
              const SizedBox(width: 12),
              Icon(LucideIcons.volume2, color: ui.muted, size: 16),
              const SizedBox(width: 8),
              Container(width: 1, height: 24, color: ui.line),
              const SizedBox(width: 8),
              Text('09:41', style: TextStyle(color: ui.muted, fontSize: 12)),
              const SizedBox(width: 4),
              IconButton(
                tooltip: '打开托盘菜单',
                onPressed: () {
                  if (controller.isOpen) {
                    controller.close();
                  } else {
                    controller.open();
                  }
                },
                icon: Icon(icon, size: 17),
                style: IconButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  foregroundColor: context.accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              const SizedBox(width: 5),
            ],
          ),
        ),
      ),
    );
  }
}
