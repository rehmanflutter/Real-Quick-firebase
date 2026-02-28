import 'package:flutter/material.dart';

/// A fullscreen page route that uses a pre-initialized "completed" animation
/// so that [ModalRoute.animation] is never uninitialized. This avoids
/// LateInitializationError: Field '_animation' has not been initialized
/// when opening Edit/History from a no-transition route and then tapping
/// (e.g. snackbar, bottom sheet, or other overlay that reads the route animation).
class NoAnimationPageRoute<T> extends PageRoute<T> {
  NoAnimationPageRoute({
    required this.builder,
    super.settings,
    super.fullscreenDialog,
  });

  final WidgetBuilder builder;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return builder(context);
  }

  /// Provide a completed animation so the route's animation is never uninitialized.
  @override
  Animation<double> createAnimation() {
    return const AlwaysStoppedAnimation<double>(1.0);
  }
}
