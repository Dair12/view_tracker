import 'package:material_ui/material_ui.dart';

/// Icon, message and optional action shown when there is no content:
/// empty lists, failed requests, hints.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
    this.isError = false,
  });

  /// A failure with a Retry button.
  MessageView.error({
    super.key,
    required this.title,
    required VoidCallback onRetry,
  }) : icon = Icons.error_outline,
       body = null,
       isError = true,
       action = FilledButton.icon(
         onPressed: onRetry,
         icon: const Icon(Icons.refresh),
         label: const Text('Retry'),
       );

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      // Scrolls when the screen is too short, such as a phone in landscape.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.surfaceContainerHigh,
                  shape: const CircleBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Icon(
                    icon,
                    size: 36,
                    color: isError ? colors.error : colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(fontSize: 18),
              ),
              if (body case final body?) ...[
                const SizedBox(height: 4),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              if (action case final action?) ...[
                const SizedBox(height: 14),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
