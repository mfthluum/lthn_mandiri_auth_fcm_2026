import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FcmTokenCard extends StatelessWidget {
  final String? token;
  final VoidCallback? onRefresh;
  final bool isRefreshing;

  const FcmTokenCard({
    super.key,
    required this.token,
    this.onRefresh,
    this.isRefreshing = false,
  });

  bool get _hasToken => token != null && token!.trim().isNotEmpty;

  Future<void> _salinToken(BuildContext context) async {
    if (!_hasToken) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('FCM Token belum tersedia di sesi ini')),
      );
      return;
    }

    await Clipboard.setData(ClipboardData(text: token!.trim()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('FCM Token disalin ke clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.notifications_active,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'FCM Token',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              if (onRefresh != null)
                IconButton(
                  onPressed: isRefreshing ? null : onRefresh,
                  icon: isRefreshing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 20),
                  tooltip: 'Refresh FCM Token',
                  visualDensity: VisualDensity.compact,
                ),
              IconButton(
                onPressed: () => _salinToken(context),
                icon: const Icon(Icons.copy, size: 20),
                tooltip: 'Salin FCM Token',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          SelectableText(
            _hasToken ? token! : 'Belum tersedia',
            maxLines: 2,
            style: TextStyle(
              fontSize: 12.5,
              fontFamily: 'monospace',
              color: _hasToken
                  ? colorScheme.onSurfaceVariant
                  : colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}