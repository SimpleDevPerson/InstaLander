import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

enum OnboardingMode { app, instagramExport }

enum _ExportMethod { local, drive }

class OnboardingScreen extends StatefulWidget {
  final Future<void> Function() onComplete;
  final OnboardingMode mode;
  final String? completionLabel;

  const OnboardingScreen({
    super.key,
    required this.onComplete,
    this.mode = OnboardingMode.app,
    this.completionLabel,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  List<_OnboardingStep> get _appSteps => [
    _OnboardingStep(
      icon: Icons.lock_outline_rounded,
      eyebrow: context.l10n.onboardingStep1of4,
      title: context.l10n.privateReportTitle,
      description: context.l10n.privateReportDescription,
    ),
    _OnboardingStep(
      icon: Icons.analytics_outlined,
      eyebrow: context.l10n.onboardingStep2of4,
      title: context.l10n.loadReportTitle,
      description: context.l10n.loadReportDescription,
    ),
    _OnboardingStep(
      icon: Icons.favorite_outline_rounded,
      eyebrow: context.l10n.onboardingStep3of4,
      title: context.l10n.chooseWhitelistTitle,
      description: context.l10n.chooseWhitelistDescription,
    ),
    _OnboardingStep(
      icon: Icons.timeline_rounded,
      eyebrow: context.l10n.onboardingStep4of4,
      title: context.l10n.timelineIntroTitle,
      description: context.l10n.timelineIntroDescription,
    ),
  ];

  List<_OnboardingStep> get _exportSteps => [
    _OnboardingStep(
      icon: Icons.account_circle_outlined,
      eyebrow: context.l10n.exportStep1of6,
      title: context.l10n.accountsCenterTitle,
      description: context.l10n.accountsCenterDescription,
    ),
    _OnboardingStep(
      icon: Icons.folder_open_outlined,
      eyebrow: context.l10n.exportStep2of6,
      title: context.l10n.requestDataTitle,
      description: context.l10n.requestDataDescription,
    ),
    _OnboardingStep(
      icon: Icons.checklist_rounded,
      eyebrow: context.l10n.exportStep3of6,
      title: context.l10n.selectFollowDataTitle,
      description: context.l10n.selectFollowDataDescription,
    ),
    _OnboardingStep(
      icon: Icons.date_range_outlined,
      eyebrow: context.l10n.exportStep4of6,
      title: context.l10n.exportDateRangeTitle,
      description: context.l10n.exportDateRangeDescription,
    ),
    _OnboardingStep(
      icon: Icons.data_object,
      eyebrow: context.l10n.exportStep5of6,
      title: context.l10n.chooseJsonTitle,
      description: context.l10n.chooseJsonDescription,
    ),
    _OnboardingStep(
      icon: Icons.download_done_outlined,
      eyebrow: context.l10n.exportStep6of6,
      title: context.l10n.downloadArchiveTitle,
      description: context.l10n.downloadArchiveDescription,
    ),
  ];

  List<_OnboardingStep> get _driveSteps => [
    ..._exportSteps.take(2),
    _OnboardingStep(
      icon: Icons.add_to_drive_outlined,
      eyebrow: context.l10n.exportStep3of6,
      title: context.l10n.driveGuideDestinationTitle,
      description: context.l10n.driveGuideDestinationDescription,
    ),
    _OnboardingStep(
      icon: Icons.tune_rounded,
      eyebrow: context.l10n.exportStep4of6,
      title: context.l10n.driveGuideDataTitle,
      description: context.l10n.driveGuideDataDescription,
    ),
    _OnboardingStep(
      icon: Icons.cloud_upload_outlined,
      eyebrow: context.l10n.exportStep5of6,
      title: context.l10n.driveGuideStartTitle,
      description: context.l10n.driveGuideStartDescription,
    ),
    _OnboardingStep(
      icon: Icons.sync_rounded,
      eyebrow: context.l10n.exportStep6of6,
      title: context.l10n.driveGuideImportTitle,
      description: context.l10n.driveGuideImportDescription,
    ),
  ];

  List<_OnboardingStep> get _steps =>
      widget.mode != OnboardingMode.instagramExport
      ? _appSteps
      : _exportMethod == _ExportMethod.drive
      ? _driveSteps
      : _exportSteps;

  late final PageController _pageController;
  int _currentStep = 0;
  bool _isCompleting = false;
  _ExportMethod? _exportMethod;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(keepPage: false);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);
    try {
      await widget.onComplete();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.saveOnboardingError(error.toString())),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  Future<void> _advance() async {
    if (_currentStep == _steps.length - 1) return _complete();
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _goBack() {
    if (_currentStep == 0 && widget.mode == OnboardingMode.instagramExport) {
      setState(() => _exportMethod = null);
      return;
    }
    _pageController.previousPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isExport = widget.mode == OnboardingMode.instagramExport;
    final choosingMethod = isExport && _exportMethod == null;
    final colorScheme = Theme.of(context).colorScheme;
    final isLastStep = _currentStep == _steps.length - 1;

    return PopScope(
      canPop: !isExport || choosingMethod,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isCompleting) _goBack();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/app_logo_transparent.png',
                      width: 64,
                      height: 64,
                      cacheWidth: (64 * MediaQuery.devicePixelRatioOf(context))
                          .ceil(),
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'InstaLander',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (!choosingMethod)
                      Text(
                        '${_currentStep + 1}/${_steps.length}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!choosingMethod)
                  LinearProgressIndicator(
                    value: (_currentStep + 1) / _steps.length,
                    borderRadius: BorderRadius.circular(4),
                  ),
                if (widget.mode == OnboardingMode.instagramExport)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isCompleting ? null : _complete,
                      child: Text(context.l10n.skip),
                    ),
                  ),
                if (choosingMethod)
                  Expanded(child: _buildMethodChoice(context))
                else ...[
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _steps.length,
                      onPageChanged: (index) =>
                          setState(() => _currentStep = index),
                      itemBuilder: (context, index) =>
                          _buildStep(context, _steps[index]),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _steps.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: index == _currentStep ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: index == _currentStep
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  OverflowBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 8,
                    overflowSpacing: 8,
                    children: [
                      if (_currentStep > 0 || isExport)
                        TextButton(
                          onPressed: _isCompleting ? null : _goBack,
                          style: TextButton.styleFrom(
                            foregroundColor: colorScheme.onSurface,
                          ),
                          child: Text(
                            _currentStep == 0 && isExport
                                ? context.l10n.exportChangeMethod
                                : context.l10n.back,
                          ),
                        )
                      else
                        const SizedBox(width: 80),
                      FilledButton(
                        onPressed: _isCompleting ? null : _advance,
                        style: FilledButton.styleFrom(
                          foregroundColor: colorScheme.onPrimary,
                        ),
                        child: _isCompleting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                isLastStep
                                    ? widget.completionLabel ??
                                          (widget.mode ==
                                                  OnboardingMode.instagramExport
                                              ? context.l10n.backToReport
                                              : context.l10n.startApp)
                                    : context.l10n.next,
                                textAlign: TextAlign.center,
                              ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMethodChoice(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            Text(
              context.l10n.exportMethodTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.exportMethodDescription,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            _buildMethodCard(
              context,
              _ExportMethod.drive,
              Icons.add_to_drive_outlined,
              'Google Drive',
              context.l10n.exportDriveDescription,
            ),
            const SizedBox(height: 16),
            _buildMethodCard(
              context,
              _ExportMethod.local,
              Icons.phone_android_outlined,
              context.l10n.exportLocalTitle,
              context.l10n.exportLocalDescription,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodCard(
    BuildContext context,
    _ExportMethod method,
    IconData icon,
    String title,
    String description,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          key: ValueKey('export-method-${method.name}'),
          onTap: _isCompleting
              ? null
              : () => setState(() {
                  _currentStep = 0;
                  _exportMethod = method;
                }),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 32, color: colors.primary),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        title,
                        key: ValueKey('export-method-title-${method.name}'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, _OnboardingStep step) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 24),
                SizedBox(
                  width: 144,
                  height: 144,
                  child: Icon(step.icon, size: 72, color: colorScheme.primary),
                ),
                const SizedBox(height: 32),
                Text(
                  step.eyebrow,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  step.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  step.description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OnboardingStep {
  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;

  const _OnboardingStep({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.description,
  });
}
