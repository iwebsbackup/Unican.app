import 'package:flutter/material.dart';

import '../widgets/app_top_bar.dart';

/// UI kit for the Business Visit flow (cards, fields, dropdown, choice tiles).

InputDecoration businessInputDecoration(
  BuildContext context,
  String label, {
  IconData? icon,
  bool multiline = false,
  bool showLabel = true,
}) {
  final scheme = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    labelText: showLabel ? label : null,
    alignLabelWithHint: multiline,
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 20, color: scheme.onSurfaceVariant),
    filled: true,
    fillColor: scheme.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    labelStyle: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
    floatingLabelStyle: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: scheme.primary,
    ),
    border: border(scheme.outlineVariant),
    enabledBorder: border(scheme.outlineVariant),
    focusedBorder: border(scheme.primary, 1.6),
  );
}

/// Page shell: styled app bar + scrolling body. No Next button: each step
/// moves ahead on its own once all its fields are filled.
class BusinessScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const BusinessScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: title, subtitle: subtitle, showBack: true),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Card with icon header. Groups related fields.
class BusinessSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const BusinessSection({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class BusinessTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final int maxLines;
  final TextInputType? keyboardType;

  const BusinessTextField({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        minLines: maxLines > 1 ? maxLines : 1,
        keyboardType: keyboardType,
        textCapitalization: keyboardType == TextInputType.number
            ? TextCapitalization.none
            : TextCapitalization.sentences,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
        decoration: businessInputDecoration(
          context,
          label,
          icon: icon,
          multiline: maxLines > 1,
        ),
      ),
    );
  }
}

/// Dropdown. Menu opens right below the field (inline, animated).
/// "Any other" reveals a text box. [onChanged] gets the option or the typed
/// text (falls back to "Any other" while the box is empty).
class BusinessDropdown extends StatefulWidget {
  final String label;
  final List<String> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final IconData? icon;

  /// When false, "Any other" is just a normal option (no built-in text box);
  /// the caller shows its own "Please specify" field.
  final bool otherField;

  const BusinessDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.icon,
    this.otherField = true,
  });

  @override
  State<BusinessDropdown> createState() => _BusinessDropdownState();
}

class _BusinessDropdownState extends State<BusinessDropdown> {
  static const String _other = 'Any other';
  static const Duration _dur = Duration(milliseconds: 240);

  final TextEditingController _ctrl = TextEditingController();
  String? _selected;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    final v = widget.value;
    if (v == null || v.isEmpty) {
      _selected = null;
    } else if (widget.options.contains(v)) {
      _selected = v;
    } else if (widget.otherField) {
      _selected = _other;
      _ctrl.text = v;
    } else {
      _selected = null;
    }
  }

  @override
  void didUpdateWidget(covariant BusinessDropdown old) {
    super.didUpdateWidget(old);
    // Without the built-in text box the parent owns the value, so follow it.
    if (!widget.otherField && widget.value != old.value) {
      final v = widget.value;
      _selected = (v != null && widget.options.contains(v)) ? v : null;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get _isOther =>
      widget.otherField &&
      (_selected ?? '').toLowerCase() == _other.toLowerCase();

  void _emitOther() {
    final text = _ctrl.text.trim();
    widget.onChanged(text.isEmpty ? _other : text);
  }

  void _toggle() {
    FocusScope.of(context).unfocus();
    setState(() => _open = !_open);
    if (_open) {
      // Wait for the menu to expand, then keep it inside the viewport.
      Future.delayed(_dur, () {
        if (!mounted || !_open) return;
        if (Scrollable.maybeOf(context) == null) return;
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      });
    }
  }

  void _select(String v) {
    setState(() {
      _selected = v;
      _open = false;
    });
    if (_isOther) {
      _emitOther();
    } else {
      widget.onChanged(v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final menu = Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < widget.options.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
            InkWell(
              onTap: () => _select(widget.options[i]),
              child: Container(
                width: double.infinity,
                color: _selected == widget.options[i]
                    ? scheme.primary.withValues(alpha: 0.07)
                    : Colors.transparent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.options[i],
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: _selected == widget.options[i]
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _selected == widget.options[i]
                              ? scheme.primary
                              : scheme.onSurface,
                        ),
                      ),
                    ),
                    if (_selected == widget.options[i])
                      Icon(Icons.check_rounded, size: 20, color: scheme.primary),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 8),
            child: Text(
              widget.label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _toggle,
            child: InputDecorator(
              isFocused: _open,
              decoration: businessInputDecoration(
                context,
                widget.label,
                icon: widget.icon,
                showLabel: false,
              ).copyWith(
                suffixIcon: AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: _dur,
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _open ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              child: Text(
                _selected ?? 'Select',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: _selected == null
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: _dur,
            sizeCurve: Curves.easeOutCubic,
            firstCurve: Curves.easeOut,
            secondCurve: Curves.easeOut,
            alignment: Alignment.topCenter,
            crossFadeState:
                _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: menu,
          ),
          AnimatedSize(
            duration: _dur,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _isOther
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: TextField(
                      controller: _ctrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: businessInputDecoration(
                        context,
                        'Please specify',
                        icon: Icons.edit_note_rounded,
                      ),
                      onChanged: (_) => _emitOther(),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class BusinessChoice {
  final String label;
  final IconData icon;
  const BusinessChoice(this.label, this.icon);
}

/// Big tappable tiles (Yes / No).
class BusinessChoiceGroup extends StatelessWidget {
  final List<BusinessChoice> choices;
  final String? value;
  final ValueChanged<String> onChanged;

  const BusinessChoiceGroup({
    super.key,
    required this.choices,
    required this.value,
    required this.onChanged,
  });

  static const yesNo = [
    BusinessChoice('Yes', Icons.check_circle_rounded),
    BusinessChoice('No', Icons.cancel_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          for (var i = 0; i < choices.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: _tile(context, scheme, choices[i]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, ColorScheme scheme, BusinessChoice c) {
    final selected = c.label == value;
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.08) : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onChanged(c.label),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(
                c.icon,
                size: 30,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(
                c.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? scheme.primary : scheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small note row with info icon.
class BusinessHint extends StatelessWidget {
  final String text;
  const BusinessHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Case header: applicant + address.
class BusinessInfoCard extends StatelessWidget {
  final String title;
  final List<(IconData, String)> lines;
  final IconData icon;

  const BusinessInfoCard({
    super.key,
    required this.title,
    required this.lines,
    this.icon = Icons.storefront_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = scheme.onPrimaryContainer;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: scheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title.isNotEmpty)
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                for (final l in lines) ...[
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          l.$1,
                          size: 15,
                          color: fg.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.$2,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: fg.withValues(alpha: 0.85),
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
