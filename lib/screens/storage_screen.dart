import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_provider.dart';
import '../providers/theme_provider.dart';
import '../services/profile_photo_service.dart';
import '../services/storage_cleanup_service.dart';
import '../theme/app_theme.dart';
import '../widgets/settings_toggle_tile.dart';
import '../widgets/storage_cleanup.dart';

class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key, this.service, this.photos});
  final StorageCleanupService? service;
  final ProfilePhotoService? photos;
  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  StorageCleanupService get _service =>
      widget.service ?? StorageCleanupService.instance;
  ProfilePhotoService get _photos =>
      widget.photos ?? ProfilePhotoService.instance;
  StorageBreakdown? _data;
  bool _automatic = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait<Object>([
        _service.breakdown(),
        _service.automaticEnabled(),
      ]);
      if (mounted) {
        setState(() {
          _data = values[0] as StorageBreakdown;
          _automatic = values[1] as bool;
          _error = null;
        });
      }
    } on Exception {
      if (mounted) setState(() => _error = context.l10n.storageCleanupError);
    }
  }

  String _format(int bytes) {
    const units = ['B', 'KB', 'MB', 'GB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${NumberFormat(unit == 0 ? '#,##0' : '#,##0.0', context.l10n.localeName).format(value)} ${units[unit]}';
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.storageCategoryCleared)),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.storageCleanupError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm(
    String title,
    String description,
    Future<void> Function() action,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(description),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _run(action);
  }

  Future<void> _oldData() async {
    setState(() => _busy = true);
    try {
      final usage = await _service.usage();
      if (!mounted) return;
      await showStorageCleanupDialog(context, usage, warning: false);
      await _load();
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.storageCleanupError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setAutomatic(bool value) async {
    setState(() => _busy = true);
    try {
      await _service.setAutomatic(value);
      if (mounted) setState(() => _automatic = value);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.savePreferenceError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _category({
    required String title,
    required String description,
    required int bytes,
    required IconData icon,
    required Color color,
    required String action,
    required Key actionKey,
    required VoidCallback? onPressed,
    bool memory = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (memory)
                  Chip(
                    label: Text(context.l10n.storageMemoryBadge),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              _format(bytes),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              key: actionKey,
              onPressed: _busy ? null : onPressed,
              icon: const Icon(Icons.delete_outline, size: 19),
              label: Text(action),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final data = _data;
    final images =
        _photos.cachedBytes +
        PaintingBinding.instance.imageCache.currentSizeBytes;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: AppTheme.getBgColor(context),
        appBar: AppBar(
          title: Text(strings.storageTitle),
          backgroundColor: AppTheme.getBgColor(context),
        ),
        body: SafeArea(
          top: false,
          child: _error != null && data == null
              ? Center(
                  child: TextButton(
                    onPressed: _load,
                    child: Text(strings.retry),
                  ),
                )
              : data == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _busy ? () async {} : _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    children: [
                      if (_busy) const LinearProgressIndicator(),
                      Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.only(bottom: 24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              colors.primaryContainer,
                              colors.surfaceContainerHigh,
                            ],
                          ),
                          border: Border.all(
                            color: colors.outlineVariant.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.storage_rounded,
                              size: 30,
                              color: colors.onPrimaryContainer,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              strings.storageDiskTotal,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _format(data.diskBytes),
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(height: 20),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                height: 10,
                                child: data.diskBytes == 0
                                    ? ColoredBox(color: colors.outlineVariant)
                                    : Row(
                                        children: [
                                          if (data.importedBytes > 0)
                                            Expanded(
                                              flex: data.importedBytes,
                                              child: ColoredBox(
                                                color: colors.primary,
                                              ),
                                            ),
                                          if (data.cacheBytes > 0)
                                            Expanded(
                                              flex: data.cacheBytes,
                                              child: ColoredBox(
                                                color: colors.tertiary,
                                              ),
                                            ),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                _legend(colors.primary, strings.storageFiles),
                                _legend(colors.tertiary, strings.storageCache),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _category(
                        title: strings.storageFiles,
                        description: strings.storageFilesDescription,
                        bytes: data.importedBytes,
                        icon: Icons.folder_copy_outlined,
                        color: colors.primary,
                        action: strings.storageDeleteFiles,
                        actionKey: const ValueKey('storage-clear-imports'),
                        onPressed: !data.hasImports
                            ? null
                            : () => _confirm(
                                strings.storageDeleteFiles,
                                strings.storageDeleteFilesConfirmation,
                                () => context
                                    .read<AppProvider>()
                                    .clearImportedData(),
                              ),
                      ),
                      _category(
                        title: strings.storageCache,
                        description: strings.storageCacheDescription,
                        bytes: data.cacheBytes,
                        icon: Icons.cached_rounded,
                        color: colors.tertiary,
                        action: strings.storageClearCache,
                        actionKey: const ValueKey('storage-clear-cache'),
                        onPressed: data.cacheBytes == 0
                            ? null
                            : () => _run(_service.clearDerivedCache),
                      ),
                      _category(
                        title: strings.storagePhotos,
                        description: strings.storagePhotosDescription,
                        bytes: images,
                        icon: Icons.photo_library_outlined,
                        color: colors.secondary,
                        memory: true,
                        action: strings.storageClearPhotos,
                        actionKey: const ValueKey('storage-clear-photos'),
                        onPressed: images == 0
                            ? null
                            : () => _run(() async {
                                _photos.clearCache();
                                PaintingBinding.instance.imageCache.clear();
                                PaintingBinding.instance.imageCache
                                    .clearLiveImages();
                              }),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 24),
                        child: Text(
                          strings.storageScopeNote,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                      Text(
                        strings.storageMaintenance,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SettingsToggleTile(
                              title: strings.storageAutomatic,
                              subtitle: strings.storageAutomaticDescription,
                              value: _automatic,
                              isSamsung: context.select<ThemeProvider?, bool>(
                                (theme) => theme?.isSamsungTheme ?? false,
                              ),
                              onChanged: _busy ? null : _setAutomatic,
                            ),
                            ListTile(
                              leading: const Icon(Icons.auto_delete_outlined),
                              title: Text(strings.storageCleanAction),
                              subtitle: Text(strings.storageOldDataDescription),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: _busy ? null : _oldData,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _legend(Color color, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(text, style: Theme.of(context).textTheme.labelMedium),
      ),
    ],
  );
}
