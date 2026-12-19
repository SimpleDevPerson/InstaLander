import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/import_snapshot.dart';
import '../providers/app_provider.dart';
import '../services/drive_auto_import_service.dart';
import '../services/google_drive_service.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/archive_import_mode_dialog.dart';
import '../widgets/instagram_export_notice.dart';
import '../widgets/one_ui_segmented_selector.dart';
import '../widgets/username_changes_dialog.dart';

enum _DriveTask { loading, connecting, importing }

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
  _DriveTask _task = _DriveTask.loading;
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

  Future<void> _run(
    Future<void> Function() action, {
    _DriveTask task = _DriveTask.loading,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _task = task;
      _error = null;
    });
    try {
      await _drive.withSession(action);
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
    await DriveAutoImportService.instance.requestUpdatePermission();
    if (!mounted) return;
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

  Future<void> _browseRoot() async {
    await _open(_root);
    _folders
      ..clear()
      ..add(_root);
  }

  Future<void> _back() async {
    final parent = _folders.length > 1 ? _folders[_folders.length - 2] : _root;
    final items = await _drive.listFolder(parent.id);
    await _drive.rememberFolder(
      parent.id,
      parent.id == 'root' ? null : parent.name,
    );
    if (!mounted) return;
    _folders.removeLast();
    if (_folders.isEmpty) _folders.add(parent);
    _items = items;
  }

  Future<void> _refresh() async {
    if (_discovering) {
      await _discover();
    } else {
      final items = await _drive.listFolder(_folder.id);
      if (mounted) _items = items;
    }
  }

  void _connect() => _run(() async {
    await _drive.connect();
    if (mounted) await _discover();
  }, task: _DriveTask.connecting);

  Widget _iconTile(IconData icon, {bool large = false}) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: large ? 64 : 44,
      height: large ? 64 : 44,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(large ? 22 : 14),
      ),
      child: Icon(
        icon,
        size: large ? 32 : 23,
        color: colors.onPrimaryContainer,
      ),
    );
  }

  Widget _badge(String label, {IconData? icon, bool highlighted = false}) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: highlighted
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 14,
              color: highlighted
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: highlighted
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _connectionCard() {
    final strings = context.l10n;
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('drive-connection-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _iconTile(Icons.add_to_drive, large: true),
            ),
            const SizedBox(height: 20),
            Text(
              strings.driveIntroTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              strings.driveDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _badge(strings.driveReadOnly, icon: Icons.lock_outline),
                _badge('JSON / ZIP', icon: Icons.folder_zip_outlined),
              ],
            ),
            const SizedBox(height: 24),
            if (_supported)
              FilledButton.icon(
                key: const ValueKey('drive-connect'),
                icon: const Icon(Icons.add_to_drive),
                label: Text(strings.driveConnect, textAlign: TextAlign.center),
                onPressed: _busy ? null : _connect,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              )
            else
              Text(strings.androidOnly),
          ],
        ),
      ),
    );
  }

  Widget _accountCard() {
    final strings = context.l10n;
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('drive-account-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _iconTile(Icons.cloud_done_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.driveConnectedAccount,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _drive.email!,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _badge(strings.driveReadOnly, icon: Icons.lock_outline),
                ],
              ),
            ),
            PopupMenuButton<String>(
              key: const ValueKey('drive-account-menu'),
              tooltip: strings.driveAccountOptions,
              enabled: !_busy,
              icon: const Icon(Icons.more_horiz),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'disconnect',
                  child: Text(strings.driveDisconnect),
                ),
              ],
              onSelected: (_) => _run(() async {
                await _drive.disconnect();
                _folders.clear();
                _items = [];
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _browserLocation() {
    final strings = context.l10n;
    return Card(
      key: const ValueKey('drive-location-card'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_folder.id != 'root')
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('drive-root'),
                  onPressed: _busy ? null : () => _run(_browseRoot),
                  icon: const Icon(Icons.drive_file_move_outlined, size: 18),
                  label: Text(strings.driveRoot),
                ),
              ),
            Row(
              children: [
                if (_folders.length > 1 || _folder.id != 'root')
                  IconButton(
                    key: const ValueKey('drive-back'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _busy ? null : () => _run(_back),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.folder_open_outlined),
                  ),
                Expanded(
                  child: Text(
                    _folder.id == 'root' ? strings.driveRoot : _folder.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (_folder.id != 'root')
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(
                          () => _import(_folder),
                          task: _DriveTask.importing,
                        ),
                  icon: const Icon(Icons.download_outlined),
                  label: Text(
                    strings.driveImportFolder,
                    textAlign: TextAlign.center,
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    String? description,
    bool error = false,
    Widget? action,
  }) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: error ? theme.colorScheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              icon,
              size: 30,
              color: error
                  ? theme.colorScheme.onErrorContainer
                  : theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: error ? theme.colorScheme.onErrorContainer : null,
              ),
            ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.4,
                  color: error
                      ? theme.colorScheme.onErrorContainer
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action],
          ],
        ),
      ),
    );
  }

  Widget _itemCard(DriveItem item, int index) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final date = item.metaExportTime ?? item.modifiedTime;
    final latest = _discovering && index == 0;
    final prettyName = _discovering && date != null
        ? strings.driveExportDate(
            MaterialLocalizations.of(context).formatMediumDate(date),
          )
        : item.name;
    return Card(
      key: ValueKey('drive-item-${item.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      color: latest
          ? Color.alphaBlend(
              theme.colorScheme.primary.withValues(alpha: 0.06),
              theme.colorScheme.surface,
            )
          : null,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        enabled: !_busy,
        child: InkWell(
          onTap: _busy
              ? null
              : () => _run(
                  () => _discovering
                      ? _import(item)
                      : item.isFolder
                      ? _open(item)
                      : _import(item.isZip ? item : _folder),
                  task: _discovering || !item.isFolder
                      ? _DriveTask.importing
                      : _DriveTask.loading,
                ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _iconTile(
                  item.isFolder
                      ? Icons.folder_outlined
                      : item.isZip
                      ? Icons.folder_zip_outlined
                      : Icons.data_object,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        prettyName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _discovering
                            ? item.name
                            : date == null
                            ? ''
                            : MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(date),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (latest)
                            _badge(strings.driveLatest, highlighted: true),
                          _badge(
                            item.isFolder
                                ? strings.driveFolder
                                : item.isZip
                                ? strings.driveZip
                                : 'JSON',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Icon(
                    !_discovering && item.isFolder
                        ? Icons.chevron_right
                        : Icons.download_outlined,
                    size: 22,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final header = <Widget>[
      if (!_drive.connected)
        _connectionCard()
      else ...[
        _accountCard(),
        const SizedBox(height: 20),
        OneUiSegmentedSelector<bool>(
          value: _discovering,
          options: [
            SelectorOption(
              true,
              strings.driveExports,
              icon: Icons.inventory_2_outlined,
              key: const ValueKey('drive-mode-exports'),
            ),
            SelectorOption(
              false,
              strings.driveBrowse,
              icon: Icons.home_outlined,
              key: const ValueKey('drive-mode-browse'),
            ),
          ],
          onChanged: _busy
              ? null
              : (value) => _run(value ? _discover : _browseRoot),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                _discovering ? strings.driveDiscover : strings.driveBrowse,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              key: const ValueKey('drive-refresh'),
              style: IconButton.styleFrom(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
              ),
              tooltip: strings.driveRefresh,
              onPressed: _busy ? null : () => _run(_refresh),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _discovering
              ? strings.driveDiscoverDescription
              : strings.driveBrowseDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        if (!_discovering) _browserLocation(),
      ],
      if (_busy)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Semantics(
            liveRegion: true,
            child: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(switch (_task) {
                    _DriveTask.connecting => strings.driveConnecting,
                    _DriveTask.importing => strings.driveImporting,
                    _DriveTask.loading => strings.driveLoading,
                  }),
                ),
              ],
            ),
          ),
        ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: _statusCard(
            icon: Icons.error_outline,
            title: strings.driveErrorTitle,
            description: _error,
            error: true,
          ),
        ),
      if (_drive.connected && _items.isEmpty && !_busy && _error == null)
        _statusCard(
          icon: _discovering
              ? Icons.cloud_queue_outlined
              : Icons.folder_open_outlined,
          title: _discovering
              ? strings.driveNoExportsTitle
              : strings.driveEmptyTitle,
          description: _discovering
              ? strings.driveNoExports
              : strings.driveEmpty,
          action: _discovering
              ? OutlinedButton.icon(
                  onPressed: () => _run(_browseRoot),
                  icon: const Icon(Icons.folder_open_outlined),
                  label: Text(strings.driveBrowse),
                )
              : null,
        ),
    ];
    return Scaffold(
      backgroundColor: AppTheme.getBgColor(context),
      appBar: AppBar(
        title: Text(strings.driveTitle),
        backgroundColor: AppTheme.getBgColor(context),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: header,
                ),
              ),
            ),
            if (_drive.connected)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) =>
                      _itemCard(_items[index], index),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}
