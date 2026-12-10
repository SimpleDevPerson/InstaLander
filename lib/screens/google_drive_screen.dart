import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/import_snapshot.dart';
import '../providers/app_provider.dart';
import '../services/google_drive_service.dart';
import '../services/history_service.dart';
import '../widgets/archive_import_mode_dialog.dart';
import '../widgets/instagram_export_notice.dart';
import '../widgets/username_changes_dialog.dart';

class GoogleDriveScreen extends StatefulWidget {
  const GoogleDriveScreen({super.key, this.service});
  final GoogleDriveService? service;

  @override
  State<GoogleDriveScreen> createState() => _GoogleDriveScreenState();
}

class _GoogleDriveScreenState extends State<GoogleDriveScreen> {
  late final GoogleDriveService _drive;
  final _folders = <DriveItem>[];
  List<DriveItem> _items = [];
  bool _busy = false;
  bool _discovering = true;
  String? _error;

  DriveItem get _root => DriveItem(
    id: 'root',
    name: context.l10n.driveRoot,
    mimeType: 'application/vnd.google-apps.folder',
  );
  DriveItem get _folder => _folders.isEmpty ? _root : _folders.last;
  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _drive = widget.service ?? GoogleDriveService.instance;
    if (_supported) {
      _run(() async {
        await _drive.restore();
        if (_drive.connected) {
          await _discover();
        }
      });
    }
  }

  String _message(Object error) {
    final strings = context.l10n;
    if (error is DriveFailure) {
      return switch (error.code) {
        'noFiles' => strings.driveNoFiles,
        'multipleExports' => strings.driveMultipleExports,
        'tooLarge' => strings.driveTooLarge,
        'permission' => strings.drivePermission,
        'notFound' => strings.driveNotFound,
        'rateLimited' => strings.driveRateLimited,
        'folderTooLarge' || 'incomplete' => strings.driveChooseFolder,
        _ => strings.driveError,
      };
    }
    if (error is PlatformException && error.code == 'drive_not_configured') {
      return strings.driveNotConfigured;
    }
    return strings.driveError;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on DuplicateFollowerFileException catch (error) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.duplicateFollowerTitle),
          content: Text(context.l10n.duplicateFollowerDescription(error.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted &&
          !(error is PlatformException && error.code == 'drive_cancelled')) {
        setState(() => _error = _message(error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _discover() async {
    final exports = await _drive.discoverExports();
    if (!mounted) return;
    _discovering = true;
    _folders.clear();
    _items = exports;
  }

  Future<void> _open(DriveItem folder) async {
    final items = await _drive.listFolder(folder.id);
    await _drive.rememberFolder(
      folder.id,
      folder.id == 'root' ? null : folder.name,
    );
    if (!mounted) return;
    _discovering = false;
    _folders.add(folder);
    _items = items;
  }

  Future<void> _import(DriveItem item) async {
    final export = await _drive.readExport(item);
    if (!mounted) return;
    final app = context.read<AppProvider>();
    final mode = app.hasFollowersFile || app.hasFollowingFile
        ? await showArchiveImportModeDialog(
            context,
            title: context.l10n.driveImportModeTitle,
          )
        : ArchiveImportMode.all;
    if (mode == null || !mounted) return;
    final date =
        export.date ??
        await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2010),
          lastDate: DateTime.now(),
          helpText: context.l10n.exportDateHelp,
          confirmText: context.l10n.importAction,
          cancelText: context.l10n.cancel,
        );
    if (date == null || !mounted) return;
    var cancelled = false;
    await app.loadDriveFiles(
      export.files,
      exportDate: date,
      driveExportId: item.id,
      mode: mode,
      resolveUsernameChanges: (candidates) async {
        if (!mounted) {
          cancelled = true;
          return null;
        }
        final selected = await showDialog<Map<String, String>>(
          context: context,
          barrierDismissible: false,
          builder: (_) => UsernameChangesDialog(candidates: candidates),
        );
        cancelled = selected == null;
        return selected;
      },
    );
    if (!mounted || cancelled) return;
    if (app.errorMessage != null) {
      setState(() => _error = app.errorMessage);
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.driveImportComplete)));
    if (app.hasData) await showInstagramExportNoticeIfNeeded(context);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final header = <Widget>[
      Padding(
        padding: const EdgeInsets.all(16),
        child: Text(strings.driveDescription),
      ),
      if (!_supported)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(strings.androidOnly),
        )
      else if (!_drive.connected)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FilledButton.icon(
            key: const ValueKey('drive-connect'),
            icon: const Icon(Icons.add_to_drive),
            label: Text(strings.driveConnect),
            onPressed: _busy
                ? null
                : () => _run(() async {
                    await _drive.connect();
                    if (mounted) await _discover();
                  }),
          ),
        )
      else ...[
        ListTile(
          title: Text(_drive.email!),
          trailing: IconButton(
            tooltip: strings.driveDisconnect,
            icon: const Icon(Icons.link_off),
            onPressed: _busy
                ? null
                : () => _run(() async {
                    await _drive.disconnect();
                    _folders.clear();
                    _items = [];
                  }),
          ),
        ),
        Row(
          children: [
            IconButton(
              tooltip: strings.driveDiscover,
              icon: const Icon(Icons.manage_search),
              onPressed: _busy ? null : () => _run(_discover),
            ),
            IconButton(
              tooltip: strings.driveRoot,
              icon: const Icon(Icons.home_outlined),
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                      await _open(_root);
                      _folders
                        ..clear()
                        ..add(_root);
                    }),
            ),
            if (!_discovering && (_folders.length > 1 || _folder.id != 'root'))
              IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        final parent = _folders.length > 1
                            ? _folders[_folders.length - 2]
                            : _root;
                        final items = await _drive.listFolder(parent.id);
                        await _drive.rememberFolder(
                          parent.id,
                          parent.id == 'root' ? null : parent.name,
                        );
                        _folders.removeLast();
                        if (_folders.isEmpty) _folders.add(parent);
                        _items = items;
                      }),
              ),
            Expanded(
              child: Text(
                _discovering
                    ? strings.driveDiscover
                    : _folder.id == 'root'
                    ? strings.driveRoot
                    : _folder.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              tooltip: strings.driveRefresh,
              icon: const Icon(Icons.refresh),
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                      if (_discovering) {
                        await _discover();
                      } else {
                        _items = await _drive.listFolder(_folder.id);
                      }
                    }),
            ),
          ],
        ),
        if (!_discovering && _folder.id != 'root')
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              icon: const Icon(Icons.download_outlined),
              label: Text(strings.driveImportFolder),
              onPressed: _busy ? null : () => _run(() => _import(_folder)),
            ),
          ),
      ],
      if (_drive.connected && _discovering)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(strings.driveDiscoverDescription),
        ),
      if (_busy) const LinearProgressIndicator(),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      if (_drive.connected && _items.isEmpty && !_busy)
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _discovering ? strings.driveNoExports : strings.driveEmpty,
          ),
        ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(strings.driveTitle)),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: header,
              ),
            ),
            if (_drive.connected)
              SliverList.builder(
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return ListTile(
                    leading: Icon(
                      item.isFolder
                          ? Icons.folder_outlined
                          : item.isZip
                          ? Icons.folder_zip_outlined
                          : Icons.data_object,
                    ),
                    title: Text(item.name),
                    subtitle: (item.metaExportTime ?? item.modifiedTime) == null
                        ? null
                        : Text(
                            MaterialLocalizations.of(context).formatCompactDate(
                              (item.metaExportTime ?? item.modifiedTime)!,
                            ),
                          ),
                    trailing: Icon(
                      !_discovering && item.isFolder
                          ? Icons.chevron_right
                          : Icons.download_outlined,
                    ),
                    enabled: !_busy,
                    onTap: () => _run(
                      () => _discovering
                          ? _import(item)
                          : item.isFolder
                          ? _open(item)
                          : _import(item.isZip ? item : _folder),
                    ),
                  );
                },
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}
