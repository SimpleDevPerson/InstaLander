import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data_service.dart';

class DriveFailure implements Exception {
  const DriveFailure(this.code);
  final String code;
}

class DriveItem {
  const DriveItem({
    required this.id,
    required this.name,
    required this.mimeType,
    this.modifiedTime,
    this.size,
    this.checksum,
  });

  factory DriveItem.fromJson(Map<String, dynamic> json) => DriveItem(
    id: json['id'] as String,
    name: json['name'] as String,
    mimeType: json['mimeType'] as String,
    modifiedTime: DateTime.tryParse(
      (json['modifiedTime'] ?? json['createdTime'] ?? '') as String,
    )?.toLocal(),
    size: int.tryParse('${json['size'] ?? ''}'),
    checksum: json['md5Checksum'] as String?,
  );

  final String id;
  final String name;
  final String mimeType;
  final DateTime? modifiedTime;
  final int? size;
  final String? checksum;
  bool get isFolder => mimeType == 'application/vnd.google-apps.folder';
  bool get isZip => name.toLowerCase().endsWith('.zip');

  /// Meta creates a new root folder for every scheduled export.
  DateTime? get metaExportTime {
    final match = RegExp(
      r'^meta-(\d{4})-([A-Za-z]{3})-(\d{2})-(\d{2})-(\d{2})-(\d{2})(?:\.zip)?$',
      caseSensitive: false,
    ).firstMatch(name);
    if (match == null) return null;
    const months = [
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];
    final month = months.indexOf(match[2]!.toLowerCase()) + 1;
    if (month == 0) return null;
    final year = int.parse(match[1]!);
    final day = int.parse(match[3]!);
    final hour = int.parse(match[4]!);
    final minute = int.parse(match[5]!);
    final second = int.parse(match[6]!);
    final date = DateTime(year, month, day, hour, minute, second);
    if (date.year != year ||
        date.month != month ||
        date.day != day ||
        date.hour != hour ||
        date.minute != minute ||
        date.second != second) {
      return null;
    }
    return date;
  }

  bool get isMetaExport => (isFolder || isZip) && metaExportTime != null;

  bool get isProfileJson {
    final lower = name.toLowerCase();
    return lower.endsWith('.json') &&
        (lower.startsWith('followers') || lower.startsWith('following'));
  }
}

class DriveExportPlan {
  const DriveExportPlan(this.item, this.sources);
  final DriveItem item;
  final List<DriveItem> sources;
  String get signature {
    final sorted = sources.toList()..sort((a, b) => a.id.compareTo(b.id));
    return jsonEncode([
      item.id,
      item.modifiedTime?.toIso8601String(),
      for (final source in sorted)
        [
          source.id,
          source.name,
          source.size,
          source.modifiedTime?.toIso8601String(),
          source.checksum,
        ],
    ]);
  }
}

class DriveExport {
  const DriveExport(this.files, this.date);
  final Map<String, List<int>> files;
  final DateTime? date;
}

typedef DriveResponse = ({int status, Uint8List bytes});
typedef DriveRequest =
    Future<DriveResponse> Function(Uri uri, String token, int limit);

/// Read-only Drive access. Access tokens stay in memory and Google's token cache.
class GoogleDriveService {
  GoogleDriveService({
    DriveRequest? request,
    MethodChannel? channel,
    this.interactive = true,
  }) : _requestOverride = request,
       _channel =
           channel ??
           const MethodChannel('com.simpledevperson.instalander/google_drive');

  static final instance = GoogleDriveService();
  static const maxDownloadBytes = 128 * 1024 * 1024;
  static const _prefix = 'google_drive_';
  final bool interactive;
  final DriveRequest? _requestOverride;
  final MethodChannel _channel;
  String? _token;
  HttpClient? _client;
  int _sessions = 0;
  int? _requestsLeft;
  DateTime? _deadline;

  Future<T> withSession<T>(
    Future<T> Function() action, {
    bool bounded = false,
  }) async {
    final outer = _sessions++ == 0;
    if (outer && bounded) {
      _requestsLeft = 256;
      _deadline = DateTime.now().add(const Duration(seconds: 60));
    }
    try {
      return await action();
    } finally {
      if (--_sessions == 0) {
        _client?.close(force: true);
        _client = null;
        _requestsLeft = null;
        _deadline = null;
      }
    }
  }

  String? email;
  String folderId = 'root';
  String? folderName;
  bool get connected => email != null;

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final storedEmail = prefs.getString('${_prefix}email');
    if (storedEmail != email) _token = null;
    email = storedEmail;
    folderId = prefs.getString('${_prefix}folder') ?? 'root';
    folderName = prefs.getString('${_prefix}folder_name');
  }

  Future<void> connect() async {
    await _authorize();
    final account = await _json('/drive/v3/about', {
      'fields': 'user(emailAddress)',
    });
    final selected = (account['user'] as Map)['emailAddress'] as String;
    if (email != null && selected != email) await forget();
    email = selected;
    await (await SharedPreferences.getInstance()).setString(
      '${_prefix}email',
      selected,
    );
  }

  Future<void> _authorize() async {
    _token = await _channel.invokeMethod<String>('authorize', {
      'email': email,
      'interactive': interactive,
    });
    if (_token == null || _token!.isEmpty) {
      throw const DriveFailure('authorization');
    }
  }

  Future<void> disconnect() async {
    await _channel.invokeMethod<void>('disconnect', {'email': email});
    await forget();
  }

  Future<void> forget() async {
    try {
      await const MethodChannel(
        'com.simpledevperson.instalander/drive_sync',
      ).invokeMethod<void>('clear');
    } on MissingPluginException {
      /* No scheduled Android job on other hosts. */
    }

    _token = null;
    email = null;
    folderId = 'root';
    folderName = null;
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().where((key) => key.startsWith(_prefix))) {
      await prefs.remove(key);
    }
  }

  Future<void> rememberFolder(String id, String? name) async {
    _validateId(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${_prefix}folder', id);
    if (name == null) {
      await prefs.remove('${_prefix}folder_name');
    } else {
      await prefs.setString('${_prefix}folder_name', name);
    }
    folderId = id;
    folderName = name;
  }

  static void _validateId(String id) {
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(id)) {
      throw const DriveFailure('invalidId');
    }
  }

  Future<List<DriveItem>> listFolder(String id, {bool metaOnly = false}) async {
    _validateId(id);
    final items = <DriveItem>[];
    final seenPages = <String>{};
    String? page;
    do {
      final response = await _json('/drive/v3/files', {
        'q':
            "'$id' in parents and trashed = false${metaOnly ? " and name contains 'meta-'" : ''}",
        'fields':
            'nextPageToken,incompleteSearch,files(id,name,mimeType,modifiedTime,createdTime,size,md5Checksum)',
        'orderBy': 'folder,modifiedTime desc,name',
        'pageSize': '100',
        'pageToken': ?page,
      });
      if (response['incompleteSearch'] == true) {
        throw const DriveFailure('incomplete');
      }
      items.addAll(
        (response['files'] as List? ?? []).map(
          (file) => DriveItem.fromJson(Map<String, dynamic>.from(file as Map)),
        ),
      );
      page = response['nextPageToken'] as String?;
      if (items.length > 5000 || (page != null && !seenPages.add(page))) {
        throw const DriveFailure('folderTooLarge');
      }
    } while (page != null);
    return items
        .where((item) => item.isFolder || item.isZip || item.isProfileJson)
        .toList();
  }

  /// Always queries root again: the last export folder is never a search scope.
  Future<List<DriveItem>> discoverExports() async {
    final exports = (await listFolder(
      'root',
      metaOnly: true,
    )).where((item) => item.isMetaExport).toList();
    exports.sort((a, b) {
      final byDate = b.metaExportTime!.compareTo(a.metaExportTime!);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
    return exports;
  }

  Future<DriveExportPlan> inspectExport(DriveItem item) async {
    if (item.isZip) return DriveExportPlan(item, [item]);
    if (!item.isFolder) throw const DriveFailure('noFiles');
    final groups = <List<DriveItem>>[];
    final archives = <DriveItem>[];
    final visited = <String>{};
    Future<void> walk(String id, int depth) async {
      if (!visited.add(id)) return;
      if (depth > 8 || visited.length > 100) {
        throw const DriveFailure('folderTooLarge');
      }
      final children = await listFolder(id);
      final profiles = children.where((child) => child.isProfileJson).toList();
      if (profiles.isNotEmpty) groups.add(profiles);
      archives.addAll(children.where((child) => child.isZip));
      if (groups.length + archives.length > 1) {
        throw const DriveFailure('multipleExports');
      }
      for (final folder in children.where((child) => child.isFolder)) {
        await walk(folder.id, depth + 1);
      }
    }

    await walk(item.id, 0);
    if (archives.isNotEmpty) return DriveExportPlan(item, archives);
    if (groups.isEmpty) throw const DriveFailure('noFiles');
    return DriveExportPlan(item, groups.single);
  }

  Future<DriveExport> readExport(
    DriveItem item, {
    DriveExportPlan? plan,
    bool followersOnly = false,
  }) async {
    plan ??= await inspectExport(item);
    final sources = plan.sources;
    final files = <String, List<int>>{};
    if (sources.length == 1 && sources.single.isZip) {
      files.addAll(
        await DataService.extractArchiveFiles(
          await _download(sources.single),
          maxExpandedBytes: maxDownloadBytes,
        ),
      );
    } else {
      var downloaded = 0;
      for (final file in sources) {
        final name = file.name.toLowerCase();
        if (followersOnly && !name.startsWith('followers')) continue;
        if (files.containsKey(name)) {
          throw const DriveFailure('multipleExports');
        }
        final bytes = await _download(file);
        downloaded += bytes.length;
        if (downloaded > maxDownloadBytes) throw const DriveFailure('tooLarge');
        files[name] = bytes;
      }
    }
    if (!files.keys.any((name) => name.startsWith('followers'))) {
      throw const DriveFailure('noFiles');
    }
    final dates = sources.map((file) => file.modifiedTime).toList();
    DateTime? day;
    if (dates.every((date) => date != null)) {
      final days = dates
          .map((date) => DateTime(date!.year, date.month, date.day))
          .toSet();
      if (days.length == 1 && !days.single.isAfter(DateTime.now())) {
        day = days.single;
      }
    }
    return DriveExport(files, _exportDay(item) ?? day);
  }

  static DateTime? _exportDay(DriveItem item) {
    final value = item.metaExportTime;
    if (value == null) return null;
    final day = DateTime(value.year, value.month, value.day);
    return day.isAfter(DateTime.now()) ? null : day;
  }

  Future<Uint8List> _download(DriveItem item) async {
    _validateId(item.id);
    if ((item.size ?? 0) > maxDownloadBytes) {
      throw const DriveFailure('tooLarge');
    }
    return _get('/drive/v3/files/${item.id}', {
      'alt': 'media',
    }, maxDownloadBytes);
  }

  Future<Map<String, dynamic>> _json(
    String path,
    Map<String, String> query,
  ) async => Map<String, dynamic>.from(
    jsonDecode(utf8.decode(await _get(path, query, 4 * 1024 * 1024))) as Map,
  );

  Future<Uint8List> _get(
    String path,
    Map<String, String> query,
    int limit,
  ) async {
    final uri = Uri.https('www.googleapis.com', path, query);
    for (var attempt = 0; attempt < 2; attempt++) {
      if (_requestsLeft != null && _requestsLeft! <= 0 ||
          _deadline != null && !DateTime.now().isBefore(_deadline!)) {
        throw const DriveFailure('budget');
      }
      if (_requestsLeft != null) _requestsLeft = _requestsLeft! - 1;
      if (_token == null) await _authorize();
      final response = await (_requestOverride ?? _httpGet)(
        uri,
        _token!,
        limit,
      );
      if (response.status == 401 && attempt == 0) {
        await _channel.invokeMethod<void>('clearToken', {'token': _token});
        _token = null;
        continue;
      }
      if (response.status == 401) throw const DriveFailure('authorization');
      if (response.status == 429) throw const DriveFailure('rateLimited');
      if (response.status == 403) throw const DriveFailure('permission');
      if (response.status == 404) throw const DriveFailure('notFound');
      if (response.status != 200) throw const DriveFailure('network');
      if (response.bytes.length > limit) throw const DriveFailure('tooLarge');
      return response.bytes;
    }
    throw const DriveFailure('authorization');
  }

  Future<DriveResponse> _httpGet(Uri uri, String token, int limit) async {
    final client = _client ??= HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      return await (() async {
        final request = await client.getUrl(uri);
        request.followRedirects = false;
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        final response = await request.close();
        if (response.statusCode != 200) {
          return (status: response.statusCode, bytes: Uint8List(0));
        }
        if (response.contentLength > limit) {
          throw const DriveFailure('tooLarge');
        }
        final bytes = BytesBuilder(copy: false);
        await for (final chunk in response) {
          if (bytes.length + chunk.length > limit) {
            throw const DriveFailure('tooLarge');
          }
          bytes.add(chunk);
        }
        return (status: response.statusCode, bytes: bytes.takeBytes());
      })().timeout(
        _deadline == null
            ? const Duration(minutes: 2)
            : _deadline!.difference(DateTime.now()),
        onTimeout: () =>
            throw DriveFailure(_deadline == null ? 'network' : 'budget'),
      );
    } finally {
      if (_sessions == 0) {
        client.close(force: true);
        _client = null;
      }
    }
  }
}
