import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:latihan_mandiri_autentikasi_dan_notifikasi/api/api_service.dart';
import 'package:latihan_mandiri_autentikasi_dan_notifikasi/screens/chat_room_screen.dart';
import 'package:latihan_mandiri_autentikasi_dan_notifikasi/screens/notification_detail_screen.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('FCM Background message: ${message.messageId}');
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'Notifikasi Penting',
    description: 'Channel notifikasi penting untuk aplikasi mahasiswa.',
    importance: Importance.high,
  );

  final StreamController<String?> _tokenController =
      StreamController<String?>.broadcast();

  Stream<String?> get tokenStream => _tokenController.stream;

  /// Stream broadcast saat ada pesan masuk ketika aplikasi di foreground.
  static final StreamController<RemoteMessage> _foregroundController =
      StreamController<RemoteMessage>.broadcast();

  static Stream<RemoteMessage> get onForegroundMessage =>
      _foregroundController.stream;

  /// Ambil FCM token perangkat (dipakai Dashboard saat login & logout).
  static Future<String?> getToken() async {
    if (instance.latestToken != null && instance.latestToken!.isNotEmpty) {
      return instance.latestToken;
    }
    return instance.refreshToken();
  }

  bool _initialized = false;
  bool _initialMessageHandled = false;
  GlobalKey<NavigatorState>? _navigatorKey;
  String? latestToken;

  Future<void> initialize({GlobalKey<NavigatorState>? navigatorKey}) async {
    if (navigatorKey != null) {
      _navigatorKey = navigatorKey;
    }
    if (_initialized) {
      _tokenController.add(latestToken);
      return;
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (!kIsWeb) {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);

      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final rawPayload = response.payload;
          if (rawPayload == null || rawPayload.isEmpty) return;
          try {
            final decoded = jsonDecode(rawPayload);
            if (decoded is Map<String, dynamic>) {
              _openDetailFromMap(decoded);
            }
          } catch (e) {
            debugPrint('Gagal membaca payload notifikasi lokal: $e');
          }
        },
      );

      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_channel);
      await androidPlugin?.requestNotificationsPermission();
    }

    await refreshToken();

    // ignore: deprecated_member_use
    _messaging.onTokenRefresh.listen((newToken) async {
      latestToken = newToken;
      _tokenController.add(newToken);
      debugPrint('FCM Token refreshed: $newToken');

      // Sinkronkan token baru ke backend jika user sedang login.
      if (FirebaseAuth.instance.currentUser != null) {
        try {
          await ApiService.registerDevice(newToken);
        } on ApiException catch (e) {
          debugPrint('[API] Gagal memperbarui token: $e');
        }
      }
    });

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Notifikasi dibuka: ${message.notification?.title}');
      _navigateToDetail(message);
    });

    _initialized = true;
  }

  Future<String?> refreshToken() async {
    try {
      // ignore: deprecated_member_use
      latestToken = await _messaging.getToken();
      _tokenController.add(latestToken);
      debugPrint('FCM Token: $latestToken');
    } catch (e) {
      debugPrint('Gagal mengambil FCM token: $e');
    }
    return latestToken;
  }

  Future<RemoteMessage?> consumeInitialMessage() async {
    if (_initialMessageHandled) return null;
    _initialMessageHandled = true;

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        'Aplikasi dibuka dari notifikasi (terminated): ${initialMessage.notification?.title}',
      );
    }
    return initialMessage;
  }

  String? _extractImageUrlFromMap(Map<String, dynamic> map) {
    final candidates = [
      map['image']?.toString(),
      map['image_url']?.toString(),
    ];
    for (final raw in candidates) {
      final trimmed = raw?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }

  Future<ByteArrayAndroidBitmap?> _downloadBitmap(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null || (!uri.isScheme('http') && !uri.isScheme('https'))) {
        return null;
      }
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
        return ByteArrayAndroidBitmap(res.bodyBytes);
      }
    } catch (e) {
      debugPrint('Gagal mengunduh gambar notifikasi: $e');
    }
    return null;
  }

  void _pushPage(Widget page) {
    void doPush() {
      _navigatorKey?.currentState?.push(
        MaterialPageRoute(builder: (_) => page),
      );
    }

    if (_navigatorKey?.currentState != null) {
      doPush();
    } else {
      debugPrint('Navigator belum siap, menunggu frame pertama...');
      WidgetsBinding.instance.addPostFrameCallback((_) => doPush());
    }
  }

  /// [Materi 10] Jika payload bertipe "chat", buka ChatRoomScreen.
  /// Selain itu, buka NotificationDetailScreen seperti sebelumnya.
  void _openDetailFromMap(Map<String, dynamic> payload) {
    if (payload['type'] == 'chat') {
      final chatId = int.tryParse('${payload['chat_id']}');
      if (chatId != null) {
        if (ChatRoomScreen.activeChatId == chatId) return;
        _pushPage(
          ChatRoomScreen(
            chatId: chatId,
            title: '${payload['chat_title'] ?? payload['title'] ?? 'Chat'}',
            avatarSeed: int.tryParse('${payload['sender_id']}') ?? chatId,
          ),
        );
        return;
      }
    }

    final mapData = Map<String, dynamic>.from(payload);
    final rawTitle = mapData.remove('title')?.toString().trim();
    final rawBody = mapData.remove('body')?.toString().trim();
    final imageUrl = _extractImageUrlFromMap(mapData);

    _pushPage(
      NotificationDetailScreen(
        title: (rawTitle != null && rawTitle.isNotEmpty)
            ? rawTitle
            : 'Detail Notifikasi',
        body: (rawBody != null && rawBody.isNotEmpty)
            ? rawBody
            : 'Tidak ada isi pesan.',
        imageUrl: imageUrl,
        data: mapData,
      ),
    );
  }

  void _navigateToDetail(RemoteMessage message) {
    final combinedData = <String, dynamic>{
      if (message.notification?.title != null)
        'title': message.notification!.title,
      if (message.notification?.body != null) 'body': message.notification!.body,
      ...message.data,
    };

    if (combinedData['type'] == 'chat') {
      _openDetailFromMap(combinedData);
      return;
    }

    _pushPage(NotificationDetailScreen.fromRemoteMessage(message));
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    // Siarkan pesan foreground agar badge/UI bisa merespons.
    _foregroundController.add(message);

    final notification = message.notification;
    if (notification == null || kIsWeb) return;

    // [Materi 10] Pesan dari chat yang SEDANG DIBUKA tidak perlu pop-up,
    // ruang chat sudah memperbarui dirinya lewat stream di atas.
    final isChat = message.data['type'] == 'chat';
    if (isChat && message.data['chat_id'] == '${ChatRoomScreen.activeChatId}') {
      return;
    }

    final combinedPayload = <String, dynamic>{
      'title': notification.title ?? 'Notifikasi Baru',
      'body': notification.body ?? '',
      ...message.data,
    };

    final imageUrl = message.notification?.android?.imageUrl ??
        _extractImageUrlFromMap(message.data);

    StyleInformation? styleInfo;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      final bitmap = await _downloadBitmap(imageUrl);
      if (bitmap != null) {
        styleInfo = BigPictureStyleInformation(
          bitmap,
          contentTitle: notification.title ?? 'Notifikasi Baru',
          summaryText: notification.body ?? '',
          hideExpandedLargeIcon: false,
        );
      }
    }

    final chatId = int.tryParse('${message.data['chat_id']}');
    final notifId = (isChat && chatId != null)
        ? 100000 + chatId
        : notification.hashCode;

    await _localNotifications.show(
      id: notifId,
      title: notification.title ?? 'Notifikasi Baru',
      body: notification.body ?? '',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          tag: isChat && chatId != null ? 'chat_$chatId' : null,
          styleInformation: styleInfo,
        ),
      ),
      payload: jsonEncode(combinedPayload),
    );
  }
}
