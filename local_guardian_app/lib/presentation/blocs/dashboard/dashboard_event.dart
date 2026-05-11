part of 'dashboard_bloc.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboard extends DashboardEvent {
  const LoadDashboard();
}

class RefreshDashboard extends DashboardEvent {
  const RefreshDashboard();
}

class SelectChild extends DashboardEvent {
  final String childId;

  const SelectChild(this.childId);

  @override
  List<Object?> get props => [childId];
}

class SwitchToChild extends DashboardEvent {
  final ChildProfile child;

  const SwitchToChild(this.child);

  @override
  List<Object?> get props => [child];
}

class MarkRiskReviewed extends DashboardEvent {
  final String riskEventId;
  final String? note;

  const MarkRiskReviewed(this.riskEventId, {this.note});

  @override
  List<Object?> get props => [riskEventId, note];
}
