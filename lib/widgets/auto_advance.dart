import 'dart:async';

import 'package:flutter/material.dart';

/// True when [v] is a real answer (not empty, not a bare "Any other").
bool isFilled(String? v) {
  final t = (v ?? '').trim();
  return t.isNotEmpty && t != 'Any other';
}

/// Moves a step screen forward on its own once every field is filled.
///
/// Call [poke] whenever an answer changes (or use [watch] for text fields).
/// When [isReady] is true the screen advances after a short pause: quick for
/// taps/dropdowns, longer while the user is still typing in a text box.
/// It only fires while its screen is the top route, so going back never
/// triggers a second push.
class AutoAdvance {
  AutoAdvance(
    this._state, {
    required this.isReady,
    required this.onReady,
  });

  final State _state;
  final bool Function() isReady;
  final VoidCallback onReady;

  static const Duration tapDelay = Duration(milliseconds: 350);
  static const Duration typingDelay = Duration(milliseconds: 2000);

  Timer? _timer;

  /// Pokes only when the text really changed (not on cursor/selection moves).
  void watch(TextEditingController c) {
    var last = c.text;
    c.addListener(() {
      if (c.text != last) {
        last = c.text;
        poke();
      }
    });
  }

  void poke() {
    _timer?.cancel();
    if (!_state.mounted || !isReady()) return;
    _timer = Timer(_typing ? typingDelay : tapDelay, _fire);
  }

  bool get _typing {
    final ctx = FocusManager.instance.primaryFocus?.context;
    return ctx != null && ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _fire() {
    if (!_state.mounted || !isReady()) return;
    final route = ModalRoute.of(_state.context);
    if (route == null || !route.isCurrent) return;
    FocusManager.instance.primaryFocus?.unfocus();
    onReady();
  }

  void dispose() => _timer?.cancel();
}

class _InstantRoute<T> extends MaterialPageRoute<T> {
  _InstantRoute({required super.builder});

  @override
  Duration get transitionDuration => Duration.zero;
}

/// Pushes [screens] in order so Back walks them in reverse, one by one.
/// Used when a draft is resumed: only the last screen animates in.
void pushRouteChain(BuildContext context, List<Widget> screens) {
  final nav = Navigator.of(context);
  for (var i = 0; i < screens.length; i++) {
    final screen = screens[i];
    final isLast = i == screens.length - 1;
    nav.push(
      isLast
          ? MaterialPageRoute(builder: (_) => screen)
          : _InstantRoute(builder: (_) => screen),
    );
  }
}
