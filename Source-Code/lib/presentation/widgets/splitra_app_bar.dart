import 'package:material_ui/material_ui.dart';

/// Consistent top app bar used across primary Splitra screens.
class SplitraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SplitraAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      actions: actions,
    );
  }
}
