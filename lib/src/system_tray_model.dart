/// One native system tray menu entry.
class TrTrayMenuItem {
  const TrTrayMenuItem({
    required this.label,
    this.onPressed,
    this.enabled = true,
  }) : isSeparator = false;

  const TrTrayMenuItem.separator()
    : label = '',
      onPressed = null,
      enabled = false,
      isSeparator = true;

  final String label;
  final void Function()? onPressed;
  final bool enabled;
  final bool isSeparator;
}
