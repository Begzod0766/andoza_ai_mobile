import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/apartment_provider.dart';

/// Fetches the project list again once [child] (the Studio) leaves the tree.
///
/// Rooms are added, renamed and measured in the web Studio, behind the app's
/// back; Home and «Loyihalarim» keep the list they fetched before. Every way
/// out of the Studio — its back button, system back, a web navigation that
/// leaves the Studio — ends with the screen being removed, so this is the one
/// place that covers them all.
class ProjectsRefreshOnLeave extends StatefulWidget {
  const ProjectsRefreshOnLeave({super.key, required this.child});

  final Widget child;

  @override
  State<ProjectsRefreshOnLeave> createState() => _ProjectsRefreshOnLeaveState();
}

class _ProjectsRefreshOnLeaveState extends State<ProjectsRefreshOnLeave> {
  ProviderContainer? _container;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  @override
  void dispose() {
    final container = _container;
    // Not while the tree is being torn down: the listeners it wakes rebuild.
    if (container != null) {
      Future.microtask(() => container.invalidate(apartmentsProvider));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
