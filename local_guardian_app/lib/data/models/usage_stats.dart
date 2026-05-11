import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'usage_stats.g.dart';

@HiveType(typeId: 6)
class UsageStats extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String childId;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final int totalScreenTimeMinutes;

  @HiveField(4)
  final Map<String, int> appUsageMinutes;

  @HiveField(5)
  final Map<String, int> categoryUsageMinutes;

  @HiveField(6)
  final int riskEventsCount;

  @HiveField(7)
  final List<String> topApps;

  @HiveField(8)
  final DateTime? lastActiveTime;

  const UsageStats({
    required this.id,
    required this.childId,
    required this.date,
    required this.totalScreenTimeMinutes,
    required this.appUsageMinutes,
    required this.categoryUsageMinutes,
    required this.riskEventsCount,
    required this.topApps,
    this.lastActiveTime,
  });

  Duration get totalScreenTime => Duration(minutes: totalScreenTimeMinutes);

  String get formattedScreenTime {
    final hours = totalScreenTimeMinutes ~/ 60;
    final minutes = totalScreenTimeMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}分钟';
  }

  String get formattedCategoryTime {
    final sorted = categoryUsageMinutes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).map((e) => '${e.key}:${e.value}分钟').join(', ');
  }

  UsageStats copyWith({
    String? id,
    String? childId,
    DateTime? date,
    int? totalScreenTimeMinutes,
    Map<String, int>? appUsageMinutes,
    Map<String, int>? categoryUsageMinutes,
    int? riskEventsCount,
    List<String>? topApps,
    DateTime? lastActiveTime,
  }) {
    return UsageStats(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      totalScreenTimeMinutes: totalScreenTimeMinutes ?? this.totalScreenTimeMinutes,
      appUsageMinutes: appUsageMinutes ?? this.appUsageMinutes,
      categoryUsageMinutes: categoryUsageMinutes ?? this.categoryUsageMinutes,
      riskEventsCount: riskEventsCount ?? this.riskEventsCount,
      topApps: topApps ?? this.topApps,
      lastActiveTime: lastActiveTime ?? this.lastActiveTime,
    );
  }

  @override
  List<Object?> get props => [
    id, childId, date, totalScreenTimeMinutes,
    appUsageMinutes, categoryUsageMinutes, riskEventsCount,
    topApps, lastActiveTime,
  ];
}

class UsageStatsAdapter extends TypeAdapter<UsageStats> {
  @override
  final int typeId = 6;

  @override
  UsageStats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) 
        reader.readByte(): reader.read(),
    };
    return UsageStats(
      id: fields[0] as String,
      childId: fields[1] as String,
      date: fields[2] as DateTime,
      totalScreenTimeMinutes: fields[3] as int,
      appUsageMinutes: (fields[4] as Map).cast<String, int>(),
      categoryUsageMinutes: (fields[5] as Map).cast<String, int>(),
      riskEventsCount: fields[6] as int,
      topApps: (fields[7] as List).cast<String>(),
      lastActiveTime: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UsageStats obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.childId)
      ..writeByte(2)..write(obj.date)
      ..writeByte(3)..write(obj.totalScreenTimeMinutes)
      ..writeByte(4)..write(obj.appUsageMinutes)
      ..writeByte(5)..write(obj.categoryUsageMinutes)
      ..writeByte(6)..write(obj.riskEventsCount)
      ..writeByte(7)..write(obj.topApps)
      ..writeByte(8)..write(obj.lastActiveTime);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UsageStatsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
