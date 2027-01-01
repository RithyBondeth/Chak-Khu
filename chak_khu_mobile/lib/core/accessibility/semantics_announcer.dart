import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class SemanticsAnnouncer {
  Future<void> announce(BuildContext context, String message);
}

class FlutterSemanticsAnnouncer implements SemanticsAnnouncer {
  const FlutterSemanticsAnnouncer();

  @override
  Future<void> announce(BuildContext context, String message) {
    final view = View.maybeOf(context);
    if (view == null) return Future<void>.value();
    return SemanticsService.sendAnnouncement(
      view,
      message,
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
  }
}

final semanticsAnnouncerProvider = Provider<SemanticsAnnouncer>(
  (ref) => const FlutterSemanticsAnnouncer(),
);
