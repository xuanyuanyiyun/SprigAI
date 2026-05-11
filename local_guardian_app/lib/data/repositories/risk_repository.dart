import 'dart:async';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/risk_event.dart';
import '../models/usage_stats.dart';

class RiskRepository {
  static const String _risksBoxName = 'risks';
  static const String _statsBoxName = 'usage_stats';
  final _uuid = const Uuid();
  final _riskController = StreamController<RiskEvent>.broadcast();

  Stream<RiskEvent> get riskStream => _riskController.stream;

  Future<List<RiskEvent>> getRecentRisks({
    String? childId,
    int limit = 10,
  }) async {
    final box = Hive.box<RiskEvent>(_risksBoxName);
    var risks = box.values.toList();
    
    if (childId != null) {
      risks = risks.where((r) => r.childId == childId).toList();
    }
    
    risks.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return risks.take(limit).toList();
  }

  Future<List<RiskEvent>> getRisksByDateRange({
    required DateTime start,
    required DateTime end,
    String? childId,
  }) async {
    final box = Hive.box<RiskEvent>(_risksBoxName);
    var risks = box.values.where((r) =>
      r.timestamp.isAfter(start) && r.timestamp.isBefore(end)
    ).toList();
    
    if (childId != null) {
      risks = risks.where((r) => r.childId == childId).toList();
    }
    
    risks.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return risks;
  }

  Future<RiskEvent> addRisk(RiskEvent risk) async {
    final box = Hive.box<RiskEvent>(_risksBoxName);
    final newRisk = RiskEvent(
      id: risk.id.isEmpty ? _uuid.v4() : risk.id,
      childId: risk.childId,
      category: risk.category,
      level: risk.level,
      domain: risk.domain,
      contentSnippet: risk.contentSnippet,
      evidenceHashes: risk.evidenceHashes,
      action: risk.action,
      timestamp: risk.timestamp,
      reviewed: risk.reviewed,
      parentNote: risk.parentNote,
      appName: risk.appName,
      deviceId: risk.deviceId,
    );
    await box.put(newRisk.id, newRisk);
    _riskController.add(newRisk);
    return newRisk;
  }

  Future<RiskEvent> markAsReviewed(String riskId, {String? note}) async {
    final box = Hive.box<RiskEvent>(_risksBoxName);
    final risk = box.get(riskId);
    if (risk == null) throw Exception('Risk not found');
    
    final updated = risk.copyWith(
      reviewed: true,
      parentNote: note,
    );
    await box.put(riskId, updated);
    return updated;
  }

  Future<void> deleteRisk(String riskId) async {
    final box = Hive.box<RiskEvent>(_risksBoxName);
    await box.delete(riskId);
  }

  Future<UsageStats?> getTodayStats({String? childId}) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return getStatsByDate(
      date: startOfDay,
      childId: childId,
    );
  }

  Future<UsageStats?> getStatsByDate({
    required DateTime date,
    String? childId,
  }) async {
    final box = Hive.box<UsageStats>(_statsBoxName);
    final startOfDay = DateTime(date.year, date.month, date.day);
    final stats = box.values.where((s) =>
      s.date.year == startOfDay.year &&
      s.date.month == startOfDay.month &&
      s.date.day == startOfDay.day &&
      (childId == null || s.childId == childId)
    );
    
    return stats.isNotEmpty ? stats.first : _generateMockStats(date, childId);
  }

  Future<List<UsageStats>> getWeeklyStats({String? childId}) async {
    final today = DateTime.now();
    final stats = <UsageStats>[];
    
    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dayStat = await getStatsByDate(date: date, childId: childId);
      if (dayStat != null) {
        stats.add(dayStat);
      }
    }
    
    return stats;
  }

  Future<UsageStats> addUsageStats(UsageStats stats) async {
    final box = Hive.box<UsageStats>(_statsBoxName);
    final newStats = UsageStats(
      id: stats.id.isEmpty ? _uuid.v4() : stats.id,
      childId: stats.childId,
      date: stats.date,
      totalScreenTimeMinutes: stats.totalScreenTimeMinutes,
      appUsageMinutes: stats.appUsageMinutes,
      categoryUsageMinutes: stats.categoryUsageMinutes,
      riskEventsCount: stats.riskEventsCount,
      topApps: stats.topApps,
      lastActiveTime: stats.lastActiveTime,
    );
    await box.put(newStats.id, newStats);
    return newStats;
  }

  UsageStats _generateMockStats(DateTime date, String? childId) {
    final random = DateTime.now().millisecond % 3;
    final baseMinutes = [180, 210, 150][random];
    
    return UsageStats(
      id: _uuid.v4(),
      childId: childId ?? 'default',
      date: date,
      totalScreenTimeMinutes: baseMinutes + (date.day % 30),
      appUsageMinutes: {
        '微信': 45,
        '抖音': 38,
        '王者荣耀': 32,
        '作业帮': 25,
        '其他': baseMinutes - 140,
      },
      categoryUsageMinutes: {
        '社交': 50,
        '娱乐': 70,
        '学习': 40,
        '游戏': 45,
      },
      riskEventsCount: random,
      topApps: ['微信', '抖音', '王者荣耀'],
      lastActiveTime: date.add(Duration(hours: 20 + random)),
    );
  }

  Future<Map<RiskCategory, int>> getRiskStatsByCategory({
    String? childId,
    int days = 7,
  }) async {
    final start = DateTime.now().subtract(Duration(days: days));
    final risks = await getRisksByDateRange(
      start: start,
      end: DateTime.now(),
      childId: childId,
    );
    
    final stats = <RiskCategory, int>{};
    for (final risk in risks) {
      stats[risk.category] = (stats[risk.category] ?? 0) + 1;
    }
    return stats;
  }

  Future<int> getTotalRisksCount({String? childId}) async {
    final box = Hive.box<RiskEvent>(_risksBoxName);
    if (childId == null) return box.length;
    return box.values.where((r) => r.childId == childId).length;
  }

  Future<int> getUnreviewedRisksCount({String? childId}) async {
    final risks = await getRecentRisks(childId: childId);
    return risks.where((r) => !r.reviewed).length;
  }

  void dispose() {
    _riskController.close();
  }
}
