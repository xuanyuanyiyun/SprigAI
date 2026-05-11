part of 'dashboard_bloc.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final List<ChildProfile> children;
  final ChildProfile selectedChild;
  final List<RiskEvent> recentRisks;
  final UsageStats? todayStats;
  final List<UsageStats> weeklyStats;
  final int connectedDevices;
  final int pendingReviewCount;
  final DateTime lastSync;

  const DashboardLoaded({
    required this.children,
    required this.selectedChild,
    required this.recentRisks,
    required this.todayStats,
    required this.weeklyStats,
    required this.connectedDevices,
    required this.pendingReviewCount,
    required this.lastSync,
  });

  int get highRiskCount => recentRisks
      .where((r) => r.level == RiskLevel.high || r.level == RiskLevel.critical)
      .length;

  int get blockedCount => recentRisks
      .where((r) => r.action == EventAction.blocked)
      .length;

  int get safeScore {
    if (recentRisks.isEmpty) return 95;
    final blockRate = blockedCount / recentRisks.length;
    return (60 + (blockRate * 35)).clamp(0, 100).toInt();
  }

  @override
  List<Object?> get props => [
        children,
        selectedChild,
        recentRisks,
        todayStats,
        weeklyStats,
        connectedDevices,
        pendingReviewCount,
        lastSync,
      ];

  DashboardLoaded copyWith({
    List<ChildProfile>? children,
    ChildProfile? selectedChild,
    List<RiskEvent>? recentRisks,
    UsageStats? todayStats,
    List<UsageStats>? weeklyStats,
    int? connectedDevices,
    int? pendingReviewCount,
    DateTime? lastSync,
  }) {
    return DashboardLoaded(
      children: children ?? this.children,
      selectedChild: selectedChild ?? this.selectedChild,
      recentRisks: recentRisks ?? this.recentRisks,
      todayStats: todayStats ?? this.todayStats,
      weeklyStats: weeklyStats ?? this.weeklyStats,
      connectedDevices: connectedDevices ?? this.connectedDevices,
      pendingReviewCount: pendingReviewCount ?? this.pendingReviewCount,
      lastSync: lastSync ?? this.lastSync,
    );
  }
}

class DashboardEmpty extends DashboardState {
  final int connectedDevices;
  final DateTime lastSync;

  const DashboardEmpty({
    required this.connectedDevices,
    required this.lastSync,
  });
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
