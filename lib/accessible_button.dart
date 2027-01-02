import 'package:material_ui/material_ui.dart';

class AccessibleButton extends StatefulWidget {
  const AccessibleButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.description,
    this.icon,
    this.autofocus = false,
    this.large = false,
    this.compact = false,
  });

  final String label;
  final String? description;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool autofocus;
  final bool large;
  final bool compact;

  @override
  State<AccessibleButton> createState() => _AccessibleButtonState();
}

class _AccessibleButtonState extends State<AccessibleButton> {
  late final FocusNode _focusNode;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = widget.large
        ? theme.textTheme.headlineSmall
        : theme.textTheme.titleLarge;
    final horizontalPadding = widget.compact
        ? 16.0
        : widget.large
        ? 32.0
        : 24.0;
    final verticalPadding = widget.compact
        ? 12.0
        : widget.large
        ? 28.0
        : 20.0;
    final minimumHeight = widget.compact
        ? 48.0
        : widget.large
        ? 112.0
        : 72.0;

    final content = widget.compact
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 24),
                const SizedBox(width: 8),
              ],
              Text(widget.label, style: theme.textTheme.titleMedium),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: widget.large ? 48 : 36),
                const SizedBox(height: 12),
              ],
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: titleStyle,
              ),
              if (widget.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.description!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ],
          );

    return Semantics(
      button: true,
      label: widget.label,
      hint: widget.description,
      focused: _focused,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: ElevatedButton(
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          onFocusChange: (focused) => setState(() => _focused = focused),
          onPressed: widget.onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(0, minimumHeight),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            side: _focused
                ? BorderSide(color: theme.colorScheme.primary, width: 4)
                : null,
          ),
          child: content,
        ),
      ),
    );
  }
}
