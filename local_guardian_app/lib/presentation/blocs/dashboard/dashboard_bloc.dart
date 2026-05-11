import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/child_profile.dart';
import '../../data/models/risk_event.dart';
import '../../data/models/usage_stats.dart';
import '../../data/repositories/device_repository.dart';
import '../../data/repositories/risk_repository.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DeviceRepository deviceRepository;
  final RiskRepository riskRepository;

  DashboardBloc({
    required this.deviceRepository,
    required this.riskRepository,
  }) : super(const DashboardInitial()) {
    on<LoadDashboard>(_onLoadDashboard);
    on<RefreshDashboard>(_onRefreshDashboard);
    on<SelectChild>(_onSelectChild);
    on<MarkRiskReviewed>(_onMarkRiskReviewed);
    on<SwitchToChild>(_onSwitchToChild);
  }

  Future<void> _onLoadDashboard(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());

    try {
      final results = await Future.wait([
        deviceRepository.getChildren(),
        deviceRepository.getConnectedDevicesCount(),
        riskRepository.getRecentRisks(limit: 10),
        riskRepository.getTodayStats(),
        riskRepository.getWeeklyStats(),
        riskRepository.getUnreviewedRisksCount(),
      ]);

      final children = results[0] as List<ChildProfile>;
      final connectedDevices = results[1] as int;
      final recentRisks = results[2] as List<RiskEvent>;
      final todayStats = results[3] as UsageStats?;
      final weeklyStats = results[4] as List<UsageStats>;
      final pendingCount = results[5] as int;

      if (children.isEmpty) {
        emit(DashboardEmpty(
          connectedDevices: connectedDevices,
          lastSync: DateTime.now(),
        ));
        return;
      }

      final weeklyStatsOrEmpty = weeklyStats.isEmpty
          ? _generateMockWeeklyStats()
          : weeklyStats;

      emit(DashboardLoaded(
        children: children,
        selectedChild: children.first,
        recentRisks: recentRisks,
        todayStats: todayStats ?? _createEmptyStats(children.first.id),
        weeklyStats: weeklyStatsOrEmpty,
        connectedDevices: connectedDevices,
        pendingReviewCount: pendingCount,
        lastSync: DateTime.now(),
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onRefreshDashboard(
    RefreshDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      try {
        final results = await Future.wait([
          riskRepository.getRecentRisks(
            childId: currentState.selectedChild.id,
            limit: 10,
          ),
          riskRepository.getTodayStats(
            childId: currentState.selectedChild.id,
          ),
          riskRepository.getUnreviewedRisksCount(
            childId: currentState.selectedChild.id,
          ),
        ]);

        emit(currentState.copyWith(
          recentRisks: results[0] as List<RiskEvent>,
          todayStats: results[1] as UsageStats?,
          pendingReviewCount: results[2] as int,
          lastSync: DateTime.now(),
        ));
      } catch (e) {
        // 静默失败，保持当前状态
      }
    }
  }

  Future<void> _onSelectChild(
    SelectChild event,
    Emitter<DashboardState> emit,
  ) async {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      final selectedChild = currentState.children.firstWhere(
        (c) => c.id == event.childId,
        orElse: () => currentState.children.first,
      );

      try {
        final results = await Future.wait([
          riskRepository.getRecentRisks(childId: event.childId),
          riskRepository.getTodayStats(childId: event.childId),
          riskRepository.getWeeklyStats(childId: event.childId),
          riskRepository.getUnreviewedRisksCount(childId: event.childId),
        ]);

        emit(currentState.copyWith(
          selectedChild: selectedChild,
          recentRisks: results[0] as List<RiskEvent>,
          todayStats: results[1] as UsageStats?,
          weeklyStats: (results[2] as List<UsageStats>).isEmpty
              ? _generateMockWeeklyStats()
              : results[2] as List<UsageStats>,
          pendingReviewCount: results[3] as int,
        ));
      } catch (e) {
        emit(DashboardError(e.toString()));
      }
    }
  }

  Future<void> _onMarkRiskReviewed(
    MarkRiskReviewed event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await riskRepository.markAsReviewed(
        event.riskEventId,
        note: event.note,
      );
      add(const RefreshDashboard());
    } catch (e) {
      // 静默失败
    }
  }

  Future<void> _onSwitchToChild(
    SwitchToChild event,
    Emitter<DashboardState> emit,
  ) async {
    add(SelectChild(event.childId));
  }

  List<UsageStats> _generateMockWeeklyStats() {
    final stats = <UsageStats>[];
    final today = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      stats.add(UsageStats(
        id: '',
        childId: '',
        date: date,
        totalScreenTimeMinutes: 150 + (7 - i) * 10,
        appUsageMinutes: {
          '微信': 30,
          '抖音': 25,
          '游戏': 40,
        },
        categoryUsageMinutes: {
          '社交': 35,
          '娱乐': 50,
          '学习': 30,
        },
        riskEventsCount: i % 3,
        topApps: ['微信', '抖音'],
        lastActiveTime: date.add(const Duration(hours: 20)),
      ));
    }
    
    return stats;
  }

  UsageStats _createEmptyStats(String childId) {
    return UsageStats(
      id: '',
      childId: childId,
      date: DateTime.now(),
      totalScreenTimeMinutes: 0,
      appUsageMinutes: {},
      categoryUsageMinutes: {},
      riskEventsCount: 0,
      topApps: [],
    );
  }
}
