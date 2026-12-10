import 'dart:async';

import 'package:aegis/core/errors/app_exceptions.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
import 'package:aegis/features/triage/data/repositories/today_dashboard_repository.dart';
import 'package:aegis/features/triage/data/view_model/today_dashboard_view_model.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TodayDashboardViewModel', () {
    test('starts in loading and exposes the loaded snapshot', () async {
      final source = _FakeDashboardSource(
        handler: () async => _snapshot,
      );
      final viewModel = _viewModelFor(source);
      addTearDown(viewModel.dispose);

      expect(viewModel.status, TodayDashboardStatus.loading);
      expect(viewModel.snapshot, isNull);

      await viewModel.load();

      expect(viewModel.status, TodayDashboardStatus.success);
      expect(viewModel.snapshot?.queueCount, 7);
      expect(viewModel.snapshot?.reviewedCount, 4);
      expect(viewModel.errorMessage, isNull);
    });

    test('distinguishes an empty dashboard from a loaded one', () async {
      final source = _FakeDashboardSource(
        handler: () async => const TodayDashboardSnapshot(
          queueCount: 0,
          confirmedFraudValue: 0,
          reviewedCount: 0,
          otpSentCount: 0,
          attentionEntries: [],
        ),
      );
      final viewModel = _viewModelFor(source);
      addTearDown(viewModel.dispose);

      await viewModel.load();

      expect(viewModel.status, TodayDashboardStatus.empty);
    });

    test('maps unauthorized failures to a safe session message', () async {
      final source = _FakeDashboardSource(
        handler: () async => throw const UnauthorizedException(),
      );
      final viewModel = _viewModelFor(source);
      addTearDown(viewModel.dispose);

      await viewModel.load();

      expect(viewModel.status, TodayDashboardStatus.error);
      expect(viewModel.snapshot, isNull);
      expect(viewModel.errorMessage, contains('session'));
      expect(viewModel.errorMessage, isNot(contains('401')));
    });

    test('maps unexpected failures to a generic safe message', () async {
      final source = _FakeDashboardSource(
        handler: () async => throw StateError('database details'),
      );
      final viewModel = _viewModelFor(source);
      addTearDown(viewModel.dispose);

      await viewModel.load();

      expect(viewModel.errorMessage, 'Something went wrong. Please try again.');
      expect(viewModel.errorMessage, isNot(contains('database')));
    });

    test('reloads the dashboard after a saved decision', () async {
      final source = _FakeDashboardSource(
        handler: () async => _snapshot,
      );
      final viewModel = _viewModelFor(source);
      addTearDown(viewModel.dispose);

      await viewModel.load();
      final saved = await viewModel.recordDecision(
        'tx-1',
        TriageDecision.fraud,
      );

      expect(saved, isTrue);
      expect(source.decisionCalls, 1);
      expect(source.dashboardCalls, 2);
      expect(viewModel.lastActionError, isNull);
    });

    test('surfaces a safe action error when saving fails', () async {
      final source = _FakeDashboardSource(
        handler: () async => _snapshot,
        decisionError: const ServerException('database exploded'),
      );
      final viewModel = _viewModelFor(source);
      addTearDown(viewModel.dispose);

      await viewModel.load();
      final saved = await viewModel.recordDecision(
        'tx-1',
        TriageDecision.legit,
      );

      expect(saved, isFalse);
      expect(viewModel.lastActionError, contains('unavailable'));
      expect(viewModel.lastActionError, isNot(contains('database')));
    });
  });

  group('TodayScreen dashboard states', () {
    testWidgets('shows loading, then real metrics', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final completer = Completer<TodayDashboardSnapshot>();
      final source = _FakeDashboardSource(handler: () => completer.future);
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('today-dashboard-loading')),
        findsOneWidget,
      );
      expect(find.text('\$ 1250'), findsNothing);

      completer.complete(_snapshot);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('today-dashboard-loading')),
        findsNothing,
      );
      expect(find.text('7'), findsOneWidget);
      expect(find.text('\$ 1250'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('today-dashboard-error')),
        findsNothing,
      );
    });

    testWidgets('shows a safe error and retries into real data', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _FakeDashboardSource(
        handler: () async => throw const NetworkException('socket refused'),
      );
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('today-dashboard-error')),
        findsOneWidget,
      );
      expect(find.text('Dashboard unavailable'), findsOneWidget);
      expect(find.textContaining('internet connection'), findsOneWidget);
      expect(find.textContaining('socket refused'), findsNothing);

      source.handler = () async => _snapshot;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('today-dashboard-error')),
        findsNothing,
      );
      expect(find.text('7'), findsOneWidget);
      expect(find.text('\$ 1250'), findsOneWidget);
    });

    testWidgets('renders an honest empty state', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _FakeDashboardSource(
        handler: () async => const TodayDashboardSnapshot(
          queueCount: 0,
          confirmedFraudValue: 0,
          reviewedCount: 0,
          otpSentCount: 0,
          attentionEntries: [],
        ),
      );
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      expect(find.text('0'), findsWidgets);
      expect(find.text('No attention items yet'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('today-dashboard-error')),
        findsNothing,
      );
    });
  });
}

const _snapshot = TodayDashboardSnapshot(
  queueCount: 7,
  confirmedFraudValue: 1250,
  reviewedCount: 4,
  otpSentCount: 2,
  attentionEntries: [],
);

TodayDashboardViewModel _viewModelFor(_FakeDashboardSource source) {
  return TodayDashboardViewModel(
    repository: TodayDashboardRepository(dataSource: source),
  );
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _FakeDashboardSource extends TriageQueueDataSource {
  _FakeDashboardSource({
    required this.handler,
    this.decisionError,
  });

  Future<TodayDashboardSnapshot> Function() handler;
  final Object? decisionError;
  int dashboardCalls = 0;
  int decisionCalls = 0;

  @override
  Future<TodayDashboardSnapshot> getDashboard() {
    dashboardCalls += 1;
    return handler();
  }

  @override
  Future<void> recordDecision(
    String transactionId,
    TriageDecision decision,
  ) async {
    decisionCalls += 1;
    if (decisionError != null) throw decisionError!;
  }
}
