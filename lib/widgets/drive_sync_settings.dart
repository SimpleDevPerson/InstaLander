import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/app_provider.dart';
import '../services/drive_auto_import_service.dart';
import 'one_ui_segmented_selector.dart';
import 'settings_toggle_tile.dart';

class DriveSyncSettingsCard extends StatefulWidget {
  const DriveSyncSettingsCard({
    super.key,
    required this.isSamsung,
    this.service,
  });
  final bool isSamsung;
  final DriveAutoImportService? service;
  @override
  State<DriveSyncSettingsCard> createState() => _DriveSyncSettingsCardState();
}

class _DriveSyncSettingsCardState extends State<DriveSyncSettingsCard>
    with WidgetsBindingObserver {
  DriveSyncSettings _state = const DriveSyncSettings();
  bool _busy = false;
  DriveAutoImportService get _service =>
      widget.service ?? DriveAutoImportService.instance;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reload();
  }

  Future<void> _reload() async {
    final value = await _service.settings();
    if (mounted) setState(() => _state = value);
  }

  Future<void> _change({
    bool? enabled,
    bool? background,
    DriveSyncInterval? interval,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _service.configure(
        enabled: enabled ?? _state.enabled,
        background: background ?? _state.background,
        interval: interval ?? _state.interval,
      );
      await _reload();
      if (mounted &&
          _state.enabled &&
          (enabled == true || background == true)) {
        final app = context.read<AppProvider>();
        final result = await _service.run(force: true);
        if (result.imported > 0) await app.refreshImportedData();
        await _reload();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.driveSyncSetup)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final ready = context.watch<AppProvider>().hasData;
    final supported = DriveAutoImportService.supported;
    final options = [
      SelectorOption(
        DriveSyncInterval.day,
        strings.driveSyncDaily,
        key: const ValueKey('drive-sync-day'),
      ),
      SelectorOption(
        DriveSyncInterval.week,
        strings.driveSyncWeekly,
        key: const ValueKey('drive-sync-week'),
      ),
      SelectorOption(
        DriveSyncInterval.month,
        strings.driveSyncMonthly,
        key: const ValueKey('drive-sync-month'),
      ),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsToggleTile(
            key: const ValueKey('drive-sync-enabled'),
            title: strings.driveSyncTitle,
            subtitle: !supported
                ? strings.androidOnly
                : ready
                ? strings.driveSyncDescription
                : strings.driveSyncSetup,
            value: _state.enabled,
            isSamsung: widget.isSamsung,
            onChanged: supported && !_busy && (ready || _state.enabled)
                ? (value) => _change(enabled: value)
                : null,
          ),
          if (_state.enabled) ...[
            SettingsToggleTile(
              key: const ValueKey('drive-sync-background'),
              title: strings.driveSyncBackground,
              subtitle: strings.driveSyncBackgroundDescription,
              value: _state.background,
              isSamsung: widget.isSamsung,
              onChanged: _busy ? null : (value) => _change(background: value),
            ),
            if (_state.background)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 300 ||
                        MediaQuery.textScalerOf(context).scale(14) > 20) {
                      return RadioGroup<DriveSyncInterval>(
                        groupValue: _state.interval,
                        onChanged: (value) {
                          if (!_busy && value != null) _change(interval: value);
                        },
                        child: Column(
                          children: [
                            for (final option in options)
                              RadioListTile<DriveSyncInterval>(
                                value: option.value,
                                title: Text(option.label),
                                enabled: !_busy,
                              ),
                          ],
                        ),
                      );
                    }
                    return widget.isSamsung
                        ? OneUiSegmentedSelector<DriveSyncInterval>(
                            value: _state.interval,
                            options: options,
                            onChanged: _busy
                                ? null
                                : (value) => _change(interval: value),
                          )
                        : SegmentedButton<DriveSyncInterval>(
                            segments: [
                              for (final option in options)
                                ButtonSegment(
                                  value: option.value,
                                  label: Text(option.label),
                                ),
                            ],
                            selected: {_state.interval},
                            showSelectedIcon: false,
                            onSelectionChanged: _busy
                                ? null
                                : (values) => _change(interval: values.first),
                          );
                  },
                ),
              ),
            if (['attention', 'pending', 'error'].contains(_state.status))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  _state.status == 'pending'
                      ? strings.driveSyncPending
                      : strings.driveSyncAttention,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}
