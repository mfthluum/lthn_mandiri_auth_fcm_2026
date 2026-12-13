import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api/api_service.dart';

class NotificationDetailScreen extends StatefulWidget {
  final String title;
  final String body;
  final String? imageUrl;
  final Map<String, dynamic> data;
  final DateTime? receivedAt;

  const NotificationDetailScreen({
    super.key,
    required this.title,
    required this.body,
    this.imageUrl,
    this.data = const {},
    this.receivedAt,
  });

  static String? _ekstrakImageUrl(
    RemoteMessage message,
    Map<String, dynamic> payload,
  ) {
    final candidates = [
      message.notification?.android?.imageUrl,
      payload['image']?.toString(),
      payload['image_url']?.toString(),
    ];

    for (final raw in candidates) {
      final trimmed = raw?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }

  factory NotificationDetailScreen.fromRemoteMessage(
    RemoteMessage message, {
    DateTime? receivedAt,
  }) {
    final notifTitle = message.notification?.title?.trim();
    final notifBody = message.notification?.body?.trim();
    final payload = Map<String, dynamic>.from(message.data);

    return NotificationDetailScreen(
      title: (notifTitle != null && notifTitle.isNotEmpty)
          ? notifTitle
          : (payload['title']?.toString() ?? 'Detail Notifikasi'),
      body: (notifBody != null && notifBody.isNotEmpty)
          ? notifBody
          : (payload['body']?.toString() ?? 'Tidak ada isi pesan.'),
      imageUrl: _ekstrakImageUrl(message, payload),
      data: payload,
      receivedAt: receivedAt ?? message.sentTime ?? DateTime.now(),
    );
  }

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  @override
  void initState() {
    super.initState();
    _markAsRead();
  }

  /// Backend mengirim "notification_id" di data payload.
  /// Jika ada, beri tahu backend bahwa notifikasi ini sudah dibaca.
  Future<void> _markAsRead() async {
    final id = int.tryParse(widget.data['notification_id']?.toString() ?? '');
    if (id == null) return;

    if (FirebaseAuth.instance.currentUser == null) {
      try {
        await FirebaseAuth.instance
            .authStateChanges()
            .firstWhere((user) => user != null)
            .timeout(const Duration(seconds: 5), onTimeout: () => null);
      } catch (_) {}
    }

    try {
      await ApiService.markAsRead(id);
    } on ApiException catch (e) {
      debugPrint('[API] Gagal menandai dibaca: $e');
    }
  }

  String _formatWaktu(DateTime? dt) {
    if (dt == null) return 'Baru saja';
    final local = dt.toLocal();
    String duaDigit(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${duaDigit(local.month)}-${duaDigit(local.day)} '
        '${duaDigit(local.hour)}:${duaDigit(local.minute)}:${duaDigit(local.second)}';
  }

  Future<void> _salinDetail(BuildContext context) async {
    final teks = [
      'Judul: ${widget.title}',
      'Pesan: ${widget.body}',
      if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty)
        'Gambar: ${widget.imageUrl}',
      if (widget.data.isNotEmpty) 'Data: ${widget.data}',
    ].join('\n');

    await Clipboard.setData(ClipboardData(text: teks));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Detail notifikasi disalin ke clipboard')),
    );
  }

  Widget _buildImageSection(BuildContext context, String url) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: double.infinity,
          height: 210,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: double.infinity,
              height: 210,
              color: colorScheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    color: colorScheme.error,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Gambar gagal dimuat: $url',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final items = widget.data.entries.toList();
    final activeImageUrl = widget.imageUrl?.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Notifikasi'),
        actions: [
          IconButton(
            onPressed: () => _salinDetail(context),
            icon: const Icon(Icons.copy_all),
            tooltip: 'Salin Detail Notifikasi',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.notifications_active,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Notifikasi FCM',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatWaktu(widget.receivedAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (activeImageUrl != null && activeImageUrl.isNotEmpty)
                      _buildImageSection(context, activeImageUrl),
                    Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.body,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.data_object,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Data Payload',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (items.isEmpty)
                      Text(
                        'Tidak ada data payload tambahan.',
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      )
                    else
                      ...items.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 110,
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              const Text(': '),
                              Expanded(
                                child: SelectableText(
                                  '${entry.value}',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}