import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:html/parser.dart' as html;

class ProfilePhotoService {
  ProfilePhotoService({
    Future<Uint8List?> Function(String, bool Function())? download,
    Future<int?> Function(String)? followerCount,
    DateTime Function()? now,
    this.maxCacheBytes = 8 * 1024 * 1024,
  }) : _downloadOverride = download,
       _countOverride = followerCount,
       _now = now ?? DateTime.now;

  static final instance = ProfilePhotoService();
  static final _username = RegExp(r'^[a-zA-Z0-9_.]{1,30}$');
  static const _downloadLimit = 256 * 1024;
  static const _timeout = Duration(seconds: 6);
  static const _followerCountChannel = MethodChannel(
    'com.simpledevperson.instalander/follower_count',
  );
  static final _followerDescription = RegExp(
    r'^\s*(?:(\d+)(?:[.,](\d+))?\s*([KMB])|'
    r'(\d{1,3}(?:[,\u00A0\u202F ]\d{3})+|\d+))\s+Followers?\b',
    caseSensitive: false,
  );

  final Future<Uint8List?> Function(String, bool Function())? _downloadOverride;
  final Future<int?> Function(String)? _countOverride;
  final DateTime Function() _now;
  final int maxCacheBytes;
  int _cachedBytes = 0;
  int _generation = 0;
  final ValueNotifier<int> cacheRevision = ValueNotifier(0);
  int get cachedBytes => _cachedBytes;
  int get cachedPhotoCount => _photos.length;
  final _photos = <String, Uint8List>{};
  final _followerCounts = <String, ({int count, DateTime at})>{};
  final _misses = <String, DateTime>{};
  Future<void> _queue = Future.value();
  DateTime? _retryAfter;

  Uint8List? cachedPhoto(String username) {
    final name = username.toLowerCase();
    final photo = _photos.remove(name);
    if (photo != null) _photos[name] = photo;
    return photo;
  }

  void clearCache() {
    _generation++;
    _photos.clear();
    _followerCounts.clear();
    _misses.clear();
    _cachedBytes = 0;
    cacheRevision.value++;
  }

  void clearFollowerCounts() => _followerCounts.clear();

  void _rememberCount(String name, int count) {
    _followerCounts.remove(name);
    _followerCounts[name] = (count: count, at: _now());
    while (_followerCounts.length > 512) {
      _followerCounts.remove(_followerCounts.keys.first);
    }
  }

  bool get isRateLimited => _retryAfter?.isAfter(_now()) ?? false;

  static bool _isPublicUsername(String name) =>
      _username.hasMatch(name) &&
      name != '.' &&
      name != '..' &&
      !name.startsWith('debug_');

  Future<int?> loadFollowerCount(
    String username, {
    required bool Function() isNeeded,
  }) {
    final name = username.toLowerCase();
    if (!_isPublicUsername(name)) return Future.value();
    final generation = _generation;
    final needed = isNeeded;
    isNeeded = () => generation == _generation && needed();
    return _enqueue(() async {
      if (!isNeeded()) return null;
      final cached = _followerCounts[name];
      if (cached != null &&
          _now().difference(cached.at) >= Duration.zero &&
          _now().difference(cached.at) < const Duration(minutes: 5)) {
        return cached.count;
      }
      _followerCounts.remove(name);
      if (isRateLimited) return null;
      try {
        if (_countOverride != null) {
          final count = await _countOverride(name);
          if (!isNeeded()) return null;
          if (count != null) _rememberCount(name, count);
          return count;
        }
        if (Platform.isAndroid) {
          final response = await _followerCountChannel
              .invokeMapMethod<String, Object?>('load', name);
          if (response?['throttled'] == true) {
            _retryAfter = _now().add(const Duration(minutes: 5));
          }
          final count = response?['count'] as int?;
          if (count != null && isNeeded()) _rememberCount(name, count);
          return isNeeded() ? count : null;
        }
        final profile = await _withClient(
          (client) => _fetchProfile(client, name, isNeeded),
        );
        return profile?.followerCount;
      } on Exception {
        return null;
      }
    });
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final request = _queue.then((_) => operation());
    _queue = request.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return request;
  }

  Future<Uint8List?> load(
    String username, {
    required bool Function() isNeeded,
  }) {
    final name = username.toLowerCase();
    if (!_isPublicUsername(name)) return Future.value();

    final generation = _generation;
    final needed = isNeeded;
    isNeeded = () => generation == _generation && needed();

    final savedPhoto = cachedPhoto(name);
    if (savedPhoto != null) return Future.value(savedPhoto);

    // Queue requests one at a time. Cards already scrolled away skip their turn.
    return _enqueue(() async {
      if (!isNeeded()) return null;
      // Another card may have downloaded the photo while we were queued.
      final savedPhoto = cachedPhoto(name);
      if (savedPhoto != null) return savedPhoto;
      final now = _now();
      final missedUntil = _misses[name];
      if (missedUntil != null && now.isBefore(missedUntil)) return null;
      _misses.remove(name);
      if (isRateLimited) return null;

      Uint8List? photo;
      try {
        photo = await (_downloadOverride ?? _downloadPhoto)(name, isNeeded);
      } on Exception {
        // No network, HTML changes and invalid image responses are optional.
      }
      if (!isNeeded()) return null;
      if (photo != null && photo.length <= maxCacheBytes) {
        _cachedBytes -= _photos.remove(name)?.length ?? 0;
        _photos[name] = photo;
        _cachedBytes += photo.length;
        while (_cachedBytes > maxCacheBytes || _photos.length > 512) {
          _cachedBytes -= _photos.remove(_photos.keys.first)!.length;
        }
      } else if (isNeeded()) {
        _misses[name] = _now().add(const Duration(minutes: 2));
        if (_misses.length > 96) _misses.remove(_misses.keys.first);
      }
      return photo;
    });
  }

  Future<Uint8List?> _downloadPhoto(
    String username,
    bool Function() isNeeded,
  ) => _withClient((client) => _fetchPhoto(client, username, isNeeded));

  Future<T> _withClient<T>(Future<T> Function(HttpClient) fetch) async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      return await fetch(client).timeout(_timeout);
    } finally {
      client.close(force: true);
    }
  }

  Future<HttpClientResponse?> _get(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptLanguageHeader, 'en-US,en;q=0.9');
    final response = await request.close();
    if (response.statusCode == HttpStatus.tooManyRequests) {
      _retryAfter = _now().add(const Duration(minutes: 5));
    }
    return response.statusCode == HttpStatus.ok ? response : null;
  }

  Future<({Uri? photoUrl, int? followerCount})?> _fetchProfile(
    HttpClient client,
    String username,
    bool Function() isNeeded,
  ) async {
    final page = await _get(
      client,
      Uri.https('www.instagram.com', '/$username/'),
    );
    if (page == null || !isNeeded()) return null;

    var head = '';
    await for (final chunk in utf8.decoder.bind(page)) {
      if (!isNeeded()) return null;
      head += chunk;
      final end = head.indexOf('</head>');
      if (end >= 0 && end + 7 <= _downloadLimit) {
        head = head.substring(0, end + 7);
        break;
      }
      if (head.length > _downloadLimit) return null;
    }
    final profile = await _parseInBackground(head, username);
    final count = profile?.followerCount;
    if (count != null && isNeeded()) _rememberCount(username, count);
    return profile;
  }

  Future<Uint8List?> _fetchPhoto(
    HttpClient client,
    String username,
    bool Function() isNeeded,
  ) async {
    final profile = await _fetchProfile(client, username, isNeeded);
    final photoUrl = profile?.photoUrl;
    if (photoUrl == null || !isNeeded()) return null;

    final response = await _get(client, photoUrl);
    if (response == null ||
        response.contentLength > _downloadLimit ||
        response.headers.contentType?.primaryType != 'image') {
      return null;
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response) {
      if (!isNeeded() || bytes.length + chunk.length > _downloadLimit) {
        return null;
      }
      bytes.add(chunk);
    }
    return bytes.isEmpty ? null : bytes.takeBytes();
  }

  static Uri? extractPhotoUrl(String markup, String username) =>
      _parseProfile(markup, username)?.photoUrl;

  static int? extractFollowerCount(String markup, String username) =>
      _parseProfile(markup, username)?.followerCount;

  static Future<({Uri? photoUrl, int? followerCount})?> _parseInBackground(
    String markup,
    String username,
  ) => Isolate.run(() => _parseProfile(markup, username));

  static ({Uri? photoUrl, int? followerCount})? _parseProfile(
    String markup,
    String username,
  ) {
    final head = html.parse(markup).head;
    if (head == null) return null;
    final pageUrl = Uri.tryParse(
      head.querySelector('meta[property="og:url"]')?.attributes['content'] ??
          head.querySelector('link[rel="canonical"]')?.attributes['href'] ??
          '',
    );
    if (pageUrl == null ||
        pageUrl.scheme != 'https' ||
        !['instagram.com', 'www.instagram.com'].contains(pageUrl.host) ||
        (pageUrl.path.toLowerCase() != '/${username.toLowerCase()}/' &&
            pageUrl.path.toLowerCase() != '/${username.toLowerCase()}')) {
      return null;
    }
    final metadata = head.querySelector('meta[property="og:image"]');
    final image = Uri.tryParse(metadata?.attributes['content'] ?? '');
    final validImage =
        image != null &&
        image.scheme == 'https' &&
        image.port == 443 &&
        image.userInfo.isEmpty &&
        (image.host.endsWith('.cdninstagram.com') ||
            image.host.endsWith('.fbcdn.net'));
    final description = head
        .querySelector('meta[property="og:description"]')
        ?.attributes['content'];
    return (
      photoUrl: validImage ? image : null,
      followerCount: _parseFollowerCount(description ?? ''),
    );
  }

  static int? _parseFollowerCount(String description) {
    final match = _followerDescription.firstMatch(description);
    if (match == null) return null;
    final exact = match.group(4);
    if (exact != null) {
      return int.tryParse(exact.replaceAll(RegExp(r'[^0-9]'), ''));
    }
    final scale = switch (match.group(3)?.toUpperCase()) {
      'K' => 3,
      'M' => 6,
      'B' => 9,
      _ => 0,
    };
    // Shift the decimal point without floating-point rounding.
    final fraction = (match.group(2) ?? '').padRight(scale, '0');
    return int.tryParse('${match.group(1)}${fraction.substring(0, scale)}');
  }
}
