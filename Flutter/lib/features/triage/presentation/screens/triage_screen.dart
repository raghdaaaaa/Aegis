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
  late final TriageQueueDataSource _dataSource;
  late final bool _ownsDataSource;
  static const int _pageSize = 30;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _scanOffset = 0;
  String? _loadError;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? TriageQueueViewModel();
    _dataSource = widget.dataSource ?? TriageQueueDataSource();
    _ownsDataSource = widget.dataSource == null;
    _hasMore = _ownsViewModel;
    _viewModel.addListener(_onQueueChanged);
    if (_ownsViewModel) unawaited(_loadQueue());
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onQueueChanged);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    if (_ownsDataSource) _dataSource.dispose();
    super.dispose();
  }

  Future<void> _loadQueue() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
      _hasMore = true;
      _scanOffset = 0;
    });
    try {
      final page = await _dataSource.getFlaggedCasePage(limit: _pageSize);
      if (!mounted) return;
      _scanOffset = page.scanOffset;
      _hasMore = page.hasMore;
      _viewModel.replaceCases(page.cases);
      _maybeLoadMore();
    } catch (error) {
      _loadError = error.toString().replaceFirst('Exception: ', '');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    try {
      final page = await _dataSource.getFlaggedCasePage(
        limit: _pageSize,
        scanOffset: _scanOffset,
      );
      if (!mounted) return;
      _scanOffset = page.scanOffset;
      _hasMore = page.hasMore;
      _viewModel.appendCases(page.cases);
      if (_viewModel.isCompleted && _hasMore) {
        _isLoadingMore = false;
        await _loadNextPage();
        return;
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.toString().replaceFirst('Exception: ', '');
          _hasMore = false;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  void _maybeLoadMore() {
    if (!_ownsViewModel) return;
    if (_viewModel.isCompleted && _hasMore && !_isLoadingMore) {
      unawaited(_loadNextPage());
    }
  }

  void _onQueueChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _recordDecision(TriageDecision decision) async {
    final activeCase = _viewModel.currentCase;
    if (activeCase == null) return;
    setState(() => _dragOffset = 0);
    if (!await _persistDecision(activeCase, decision)) return;
    _viewModel.applyDecision(decision);
    _maybeLoadMore();

    if (decision == TriageDecision.fraud) {
      await _showFraudStopped(activeCase);
    }
  }

  Future<void> _showFraudStopped(TriageCase triageCase) async {
    final remaining =
        (_viewModel.displayTotalCount - _viewModel.reviewedCount)
            .clamp(0, _viewModel.displayTotalCount);
    final action = await Navigator.of(context).push<FraudStoppedAction>(
      MaterialPageRoute<FraudStoppedAction>(
        builder: (_) => FraudStoppedScreen(
          triageCase: triageCase,
          remainingCasesCount: remaining,
        ),
      ),
    );
    if (!mounted) return;
    if (action == FraudStoppedAction.undo) {
      _handleUndo();
    }
  }

  Future<void> _handleUndo() async {
    if (!_viewModel.canUndo) return;
    final lastDecision = _viewModel.lastDecision;
    if (lastDecision == null) return;
    if (_ownsViewModel) {
      try {
        await _dataSource.deleteDecision(lastDecision.triageCase.id);
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Could not undo this decision: ${error.toString().replaceFirst('Exception: ', '')}',
              ),
            ),
          );
        }
        return;
      }
    }
    if (!mounted) return;
    setState(() => _dragOffset = 0);
    _viewModel.undoLast();
  }

  Future<void> _openFullCase(TriageCase triageCase) async {
    final decision = await Navigator.of(context).push<TriageDecision>(
      MaterialPageRoute<TriageDecision>(
        builder: (_) => CaseDetailsScreen(triageCase: triageCase),
      ),
    );
    if (!mounted || decision == null) return;
    if (!await _persistDecision(triageCase, decision)) return;
    final applied = _viewModel.applyDecisionIfActive(triageCase.id, decision);
    if (applied) {
      _maybeLoadMore();
      if (decision == TriageDecision.fraud) {
        await _showFraudStopped(triageCase);
      }
    }
  }

  Future<void> _openVerification(TriageCase triageCase) async {
    final result = await Navigator.of(context).push<TriageDecision>(
      MaterialPageRoute<TriageDecision>(
        builder: (_) => VerificationScreen(triageCase: triageCase),
      ),
    );
    if (!mounted || result == null) return;
    if (!await _persistDecision(triageCase, result)) return;
    _viewModel.applyDecisionIfActive(triageCase.id, result);
    _maybeLoadMore();
  }

  Future<bool> _persistDecision(
    TriageCase triageCase,
    TriageDecision decision,
  ) async {
    if (!_ownsViewModel) return true;
    try {
      await _dataSource.recordDecision(triageCase.id, decision);
      return true;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not save this decision: ${error.toString().replaceFirst('Exception: ', '')}',
            ),
          ),
        );
      }
      return false;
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
    final activeCase = _viewModel.currentCase;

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TriageTopBar(
                    caseNumber: _viewModel.currentDisplayNumber,
                    totalCases: _viewModel.displayTotalCount,
                    progress: _viewModel.progressFraction,
                    canUndo: _viewModel.canUndo,
                    onClose: () => Navigator.of(context).maybePop(),
                    onUndo: _viewModel.canUndo ? _handleUndo : null,
                  ),
                  SizedBox(height: scale * 16),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _loadError != null
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('Could not load triage cases'),
                                    const SizedBox(height: 8),
                                    Text(_loadError!, textAlign: TextAlign.center),
                                    const SizedBox(height: 12),
                                    FilledButton(
                                      onPressed: _loadQueue,
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              )
                            : activeCase == null
                        ? (_isLoadingMore || _hasMore)
                            ? const Center(child: CircularProgressIndicator())
                            : CompletedQueueCard(
                                viewModel: _viewModel,
                                onReset: _viewModel.reset,
                                onUndo: _viewModel.canUndo ? _handleUndo : null,
                              )
                        : _buildStackedCaseDeck(activeCase, scale),
                  ),
                  if (activeCase != null) ...[
                    SizedBox(height: scale * 14),
                    TriageDecisionBar(
                      onLegit: () => _recordDecision(TriageDecision.legit),
                      onOtp: () => _openVerification(activeCase),
                      onFraud: () => _recordDecision(TriageDecision.fraud),
                      helperCaption:
                          'Swipe right for legit · left for fraud · OTP is a local preview',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStackedCaseDeck(TriageCase activeCase, double scale) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 8),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: -8,
                    height: 36,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        border: Border.all(color: AppColors.border),
                      ),
                    ),
                  ),
                  GestureDetector(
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
