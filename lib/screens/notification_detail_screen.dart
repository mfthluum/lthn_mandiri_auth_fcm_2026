import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NotificationDetailScreen extends StatelessWidget {
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime? receivedAt;

  const NotificationDetailScreen({
    super.key,
    required this.title,
    required this.body,
    this.data = const {},
    this.receivedAt,
  });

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
      data: payload,
      receivedAt: receivedAt ?? message.sentTime ?? DateTime.now(),
    );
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
      'Judul: $title',
      'Pesan: $body',
      if (data.isNotEmpty) 'Data: $data',
    ].join('\n');

    await Clipboard.setData(ClipboardData(text: teks));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Detail notifikasi disalin ke clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final items = data.entries.toList();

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
                                _formatWaktu(receivedAt),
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
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      body,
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