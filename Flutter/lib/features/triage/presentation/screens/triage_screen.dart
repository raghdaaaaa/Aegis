import 'dart:async';

import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/utils/responsive.dart';

import '../../data/data_sources/triage_queue_data_source.dart';
import '../../data/models/triage_models.dart';
import '../../data/view_model/triage_queue_view_model.dart';
import '../widgets/triage_shared_widgets.dart';
import '../widgets/triage_queue_widgets.dart';
import 'case_details_screen.dart';
import 'fraud_stopped_screen.dart';
import 'verification_screen.dart';

class TriageScreen extends StatefulWidget {
  const TriageScreen({
    super.key,
    this.viewModel,
    this.dataSource,
  });

  final TriageQueueViewModel? viewModel;
  final TriageQueueDataSource? dataSource;

  @override
  State<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends State<TriageScreen> {
  late final TriageQueueViewModel _viewModel;
  late final bool _ownsViewModel;
  late final TriageQueueDataSource? _dataSource;
  late final bool _ownsDataSource;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    if (_ownsViewModel) {
      _ownsDataSource = widget.dataSource == null;
      _dataSource = widget.dataSource ?? TriageQueueDataSource();
      _viewModel = TriageQueueViewModel(dataSource: _dataSource);
    } else {
      _ownsDataSource = false;
      _dataSource = widget.dataSource;
      _viewModel = widget.viewModel!;
    }
    _viewModel.addListener(_onQueueChanged);
    if (_viewModel.autoLoads) unawaited(_viewModel.load());
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onQueueChanged);
    if (_ownsViewModel) _viewModel.dispose();
    if (_ownsDataSource) _dataSource?.dispose();
    super.dispose();
  }

  void _onQueueChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _recordDecision(TriageDecision decision) async {
    final activeCase = _viewModel.currentCase;
    if (activeCase == null) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _dragOffset = 0);

    final result = await _viewModel.decide(decision);
    if (!mounted) return;
    if (result.error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not save this decision: ${result.error}')),
      );
      return;
    }
    if (decision == TriageDecision.fraud && result.applied) {
      await _showFraudStopped(activeCase);
    }
  }

  Future<void> _showFraudStopped(TriageCase triageCase) async {
    final action = await Navigator.of(context).push<FraudStoppedAction>(
      MaterialPageRoute<FraudStoppedAction>(
        builder: (routeContext) => FraudStoppedScreen(
          triageCase: triageCase,
          nextCaseLabel: _viewModel.nextCaseLabel,
          onUndo: () => Navigator.of(routeContext).pop(FraudStoppedAction.undo),
        ),
      ),
    );
    if (!mounted) return;
    if (action == FraudStoppedAction.undo) {
      await _handleUndo();
    }
  }

  Future<void> _handleUndo() async {
    if (!_viewModel.canUndo) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _dragOffset = 0);

    final error = await _viewModel.undo();
    if (!mounted || error == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Could not undo this decision: $error')),
    );
  }

  Future<void> _openFullCase(TriageCase triageCase) async {
    final decision = await Navigator.of(context).push<TriageDecision>(
      MaterialPageRoute<TriageDecision>(
        builder: (_) => CaseDetailsScreen(triageCase: triageCase),
      ),
    );
    if (!mounted || decision == null) return;
    final messenger = ScaffoldMessenger.of(context);

    final result = await _viewModel.decideIfActive(triageCase.id, decision);
    if (!mounted) return;
    if (result.error != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Could not save this decision: ${result.error}'),
        ),
      );
      return;
    }
    if (result.applied && decision == TriageDecision.fraud) {
      await _showFraudStopped(triageCase);
    }
  }

  Future<void> _openVerification(TriageCase triageCase) async {
    final result = await Navigator.of(context).push<TriageDecision>(
      MaterialPageRoute<TriageDecision>(
        builder: (_) => VerificationScreen(triageCase: triageCase),
      ),
    );
    if (!mounted || result == null) return;
    final messenger = ScaffoldMessenger.of(context);

    final outcome = await _viewModel.decideIfActive(triageCase.id, result);
    if (!mounted) return;
    if (outcome.error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not save this decision: ${outcome.error}')),
      );
    }
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset = (_dragOffset + details.delta.dx).clamp(-160.0, 160.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    const commitThreshold = 85.0;
    if (_dragOffset >= commitThreshold) {
      _recordDecision(TriageDecision.legit);
    } else if (_dragOffset <= -commitThreshold) {
      _recordDecision(TriageDecision.fraud);
    } else {
      setState(() => _dragOffset = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                pagePadding.left,
                AppSpacing.md,
                pagePadding.right,
                AppSpacing.md,
              ),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) => _buildContent(context, scale),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, double scale) {
    final activeCase = _viewModel.currentCase;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TriageTopBar(
          caseLabel: _viewModel.caseProgressLabel,
          progress: _viewModel.progressFraction,
          canUndo: _viewModel.canUndo,
          onClose: () => Navigator.of(context).maybePop(),
          onUndo: _viewModel.canUndo ? _handleUndo : null,
        ),
        SizedBox(height: scale * 16),
        Expanded(
          child: _buildDeck(activeCase, scale),
        ),
        if (activeCase != null) ...[
          SizedBox(height: scale * 14),
          TriageDecisionBar(
            onLegit: () => _recordDecision(TriageDecision.legit),
            onOtp: () => _openVerification(activeCase),
            onFraud: () => _recordDecision(TriageDecision.fraud),
            helperCaption:
                'Swipe right for legit · left for fraud · message sends an OTP',
          ),
        ],
      ],
    );
  }

  Widget _buildDeck(TriageCase? activeCase, double scale) {
    if (_viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final loadError = _viewModel.loadError;
    if (loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load triage cases'),
            const SizedBox(height: 8),
            Text(loadError, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _viewModel.load,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (activeCase == null) {
      if (_viewModel.isLoadingMore || _viewModel.hasMore) {
        return const Center(child: CircularProgressIndicator());
      }
      return CompletedQueueCard(
        viewModel: _viewModel,
        onReset: _viewModel.reset,
        onUndo: _viewModel.canUndo ? _handleUndo : null,
      );
    }

    return _buildStackedCaseDeck(activeCase, scale);
  }

  Widget _buildStackedCaseDeck(TriageCase activeCase, double scale) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 16,
                right: 16,
                bottom: 0,
                height: 30,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.warm,
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    border: Border.all(color: AppColors.border),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                height: 30,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    border: Border.all(color: AppColors.border),
                  ),
                ),
              ),
              Positioned.fill(
                bottom: 16,
                child: GestureDetector(
                  key: const ValueKey('triage-swipe-card'),
                  onHorizontalDragUpdate: _onDragUpdate,
                  onHorizontalDragEnd: _onDragEnd,
                  child: AnimatedContainer(
                    duration: _dragOffset == 0
                        ? const Duration(milliseconds: 180)
                        : Duration.zero,
                    curve: Curves.easeOut,
                    transform: Matrix4.translationValues(_dragOffset, 0, 0)
                      ..rotateZ(_dragOffset * 0.0005),
                    transformAlignment: Alignment.center,
                    child: TriageCaseCard(
                      triageCase: activeCase,
                      scale: scale,
                      dragOffset: _dragOffset,
                      onOpenFullCase: () => _openFullCase(activeCase),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
