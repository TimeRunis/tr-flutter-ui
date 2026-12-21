import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';
import 'motion.dart';
import 'panel_transition.dart';

export 'panel_transition.dart' show TrPanelAnchor, showTrPanel;

class TrPresenceDot extends StatelessWidget {
  const TrPresenceDot(this.online, {super.key});
  final bool online;
  @override
  Widget build(BuildContext context) => Semantics(
    label: online ? '在线' : '离线',
    child: Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: online ? const Color(0xff26bf70) : const Color(0xff94999e),
        border: Border.all(width: 1.7, color: context.ui.canvas),
      ),
    ),
  );
}

class TrAvatar extends StatelessWidget {
  const TrAvatar(
    this.name, {
    super.key,
    this.size = 36,
    this.icon,
    this.image,
    this.photo,
  });
  final ImageProvider? image;
  final Widget? photo;
  final String name;
  final IconData? icon;
  final double size;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final colors = const [
      Color(0xff5e77b4),
      Color(0xff987751),
      Color(0xff408574),
      Color(0xff9262b7),
      Color(0xffb55f53),
    ];
    final color = colors[name.runes.fold(0, (a, b) => a + b) % colors.length];
    if (image != null || photo != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(
          icon == null ? size / 2 : size * .34,
        ),
        child:
            photo ??
            Image(
              image: image!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => TrAvatar(name, size: size, icon: icon),
            ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: icon == null
            ? color.withValues(alpha: ui.dark ? 0.26 : .15)
            : context.selectionTint,
        borderRadius: BorderRadius.circular(
          icon == null ? size / 2 : size * .34,
        ),
      ),
      child: icon == null
          ? Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: size * .41,
                fontWeight: FontWeight.w600,
                color: Color.lerp(color, ui.ink, ui.dark ? 0.55 : .25),
              ),
            )
          : Icon(icon, size: size * .52, color: context.accent),
    );
  }
}

class TrToolButton extends StatelessWidget {
  const TrToolButton(
    this.icon,
    this.hint,
    this.onTap, {
    super.key,
    this.size = 19,
  });
  final IconData icon;
  final String hint;
  final VoidCallback? onTap;
  final double size;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: hint,
    onPressed: onTap,
    icon: Icon(icon, size: size),
    style: IconButton.styleFrom(
      foregroundColor: context.accent,
      minimumSize: const Size.square(44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

class TrBusy extends StatelessWidget {
  const TrBusy({super.key, this.size = 20});
  final double size;
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: size,
      child: const CircularProgressIndicator(strokeWidth: 2),
    ),
  );
}

class TrEmptyView extends StatelessWidget {
  const TrEmptyView(this.title, {super.key, this.hint, this.icon, this.action});
  final String title;
  final String? hint;
  final IconData? icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon == null)
              Icon(LucideIcons.inbox, color: ui.muted, size: 36)
            else
              Icon(icon, color: ui.muted, size: 28),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: icon == null ? ui.heading : ui.title,
            ),
            if (hint != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  hint!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ui.muted, height: 1.5),
                ),
              ),
            if (action != null)
              Padding(padding: const EdgeInsets.only(top: 18), child: action!),
          ],
        ),
      ),
    );
  }
}

class TrErrorLine extends StatelessWidget {
  const TrErrorLine(this.text, {super.key, this.retry});
  final String text;
  final VoidCallback? retry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
    child: Row(
      children: [
        Icon(LucideIcons.circleAlert, color: context.ui.danger, size: 16),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: context.ui.danger, fontSize: 13),
          ),
        ),
        if (retry != null)
          TextButton(onPressed: retry, child: const Text('重试')),
      ],
    ),
  );
}

class TrTabs extends StatelessWidget {
  const TrTabs(this.labels, this.selected, this.onSelect, {super.key});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) return const SizedBox.shrink();
    final ui = context.ui;
    final position = labels.length == 1
        ? .5
        : selected.clamp(0, labels.length - 1) / (labels.length - 1);
    final thumb = ui.dark ? ui.selected : ui.canvas;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: ui.soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: context.feedbackTime,
              curve: Curves.easeOutCubic,
              alignment: Alignment(-1 + 2 * position, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / labels.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: thumb,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: ui.line),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: Padding(
                    key: ValueKey('tab-inset-$i'),
                    padding: const EdgeInsets.all(2),
                    child: Semantics(
                      selected: i == selected,
                      child: TextButton(
                        onPressed: () => onSelect(i),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: EdgeInsets.zero,
                          foregroundColor: i == selected
                              ? context.accent
                              : ui.muted,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: i == selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class TrPanelDialog extends StatelessWidget {
  const TrPanelDialog(this.title, this.body, {super.key});
  final String title;
  final Widget body;
  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetAnimationDuration: context.feedbackTime,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    child: TrPanelSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(title, style: context.ui.title)),
                  TrToolButton(
                    LucideIcons.x,
                    '关闭',
                    () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              body,
            ],
          ),
        ),
      ),
    ),
  );
}

Future<bool> showTrConfirm(
  BuildContext context,
  String title,
  String detail,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      animationStyle: context.dialogMotion,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: ctx.ui.title),
        content: Text(detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: ctx.ui.danger,
              foregroundColor: ctx.ui.canvas,
            ),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
