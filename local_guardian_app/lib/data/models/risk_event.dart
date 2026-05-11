import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'risk_event.g.dart';

enum RiskCategory {
  pornographic,
  violent,
  gambling,
  cyberbullying,
  scam,
  deepfake,
  inappropriate,
  other,
}

enum RiskLevel {
  low,
  medium,
  high,
  critical,
}

enum EventAction {
  blocked,
  warned,
  notifiedParent,
  allowed,
  pendingReview,
}

@HiveType(typeId: 2)
class RiskEvent extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String childId;

  @HiveField(2)
  final RiskCategory category;

  @HiveField(3)
  final RiskLevel level;

  @HiveField(4)
  final String domain;

  @HiveField(5)
  final String? contentSnippet;

  @HiveField(6)
  final List<String> evidenceHashes;

  @HiveField(7)
  final EventAction action;

  @HiveField(8)
  final DateTime timestamp;

  @HiveField(9)
  final bool reviewed;

  @HiveField(10)
  final String? parentNote;

  @HiveField(11)
  final String? appName;

  @HiveField(12)
  final String? deviceId;

  const RiskEvent({
    required this.id,
    required this.childId,
    required this.category,
    required this.level,
    required this.domain,
    this.contentSnippet,
    required this.evidenceHashes,
    required this.action,
    required this.timestamp,
    this.reviewed = false,
    this.parentNote,
    this.appName,
    this.deviceId,
  });

  bool get requiresReview => action == EventAction.pendingReview;
  
  bool get isRecent => DateTime.now().difference(timestamp).inHours < 24;
  
  bool get isHighRisk => 
    level == RiskLevel.high || level == RiskLevel.critical;

  String get categoryDisplayName {
    switch (category) {
      case RiskCategory.pornographic:
        return '色情内容';
      case RiskCategory.violent:
        return '暴力内容';
      case RiskCategory.gambling:
        return '赌博内容';
      case RiskCategory.cyberbullying:
        return '网络欺凌';
      case RiskCategory.scam:
        return '诈骗信息';
      case RiskCategory.deepfake:
        return '深度伪造';
      case RiskCategory.inappropriate:
        return '不良内容';
      case RiskCategory.other:
        return '其他风险';
    }
  }

  String get levelDisplayName {
    switch (level) {
      case RiskLevel.critical:
        return '严重';
      case RiskLevel.high:
        return '高危';
      case RiskLevel.medium:
        return '中等';
      case RiskLevel.low:
        return '低危';
    }
  }

  String get actionDisplayName {
    switch (action) {
      case EventAction.blocked:
        return '已拦截';
      case EventAction.warned:
        return '已警告';
      case EventAction.notifiedParent:
        return '已通知';
      case EventAction.allowed:
        return '已允许';
      case EventAction.pendingReview:
        return '待审核';
    }
  }

  RiskEvent copyWith({
    String? id,
    String? childId,
    RiskCategory? category,
    RiskLevel? level,
    String? domain,
    String? contentSnippet,
    List<String>? evidenceHashes,
    EventAction? action,
    DateTime? timestamp,
    bool? reviewed,
    String? parentNote,
    String? appName,
    String? deviceId,
  }) {
    return RiskEvent(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      category: category ?? this.category,
      level: level ?? this.level,
      domain: domain ?? this.domain,
      contentSnippet: contentSnippet ?? this.contentSnippet,
      evidenceHashes: evidenceHashes ?? this.evidenceHashes,
      action: action ?? this.action,
      timestamp: timestamp ?? this.timestamp,
      reviewed: reviewed ?? this.reviewed,
      parentNote: parentNote ?? this.parentNote,
      appName: appName ?? this.appName,
      deviceId: deviceId ?? this.deviceId,
    );
  }

  @override
  List<Object?> get props => [
    id, childId, category, level, domain, contentSnippet,
    evidenceHashes, action, timestamp, reviewed, parentNote,
    appName, deviceId,
  ];
}

class RiskEventAdapter extends TypeAdapter<RiskEvent> {
  @override
  final int typeId = 2;

  @override
  RiskEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) 
        reader.readByte(): reader.read(),
    };
    return RiskEvent(
      id: fields[0] as String,
      childId: fields[1] as String,
      category: RiskCategory.values[fields[2] as int],
      level: RiskLevel.values[fields[3] as int],
      domain: fields[4] as String,
      contentSnippet: fields[5] as String?,
      evidenceHashes: (fields[6] as List).cast<String>(),
      action: EventAction.values[fields[7] as int],
      timestamp: fields[8] as DateTime,
      reviewed: fields[9] as bool? ?? false,
      parentNote: fields[10] as String?,
      appName: fields[11] as String?,
      deviceId: fields[12] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, RiskEvent obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.childId)
      ..writeByte(2)..write(obj.category.index)
      ..writeByte(3)..write(obj.level.index)
      ..writeByte(4)..write(obj.domain)
      ..writeByte(5)..write(obj.contentSnippet)
      ..writeByte(6)..write(obj.evidenceHashes)
      ..writeByte(7)..write(obj.action.index)
      ..writeByte(8)..write(obj.timestamp)
      ..writeByte(9)..write(obj.reviewed)
      ..writeByte(10)..write(obj.parentNote)
      ..writeByte(11)..write(obj.appName)
      ..writeByte(12)..write(obj.deviceId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RiskEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RiskCategoryAdapter extends TypeAdapter<RiskCategory> {
  @override
  final int typeId = 3;
  @override
  RiskCategory read(BinaryReader reader) => 
    RiskCategory.values[reader.readByte()];
  @override
  void write(BinaryWriter writer, RiskCategory obj) => 
    writer.writeByte(obj.index);
}

class RiskLevelAdapter extends TypeAdapter<RiskLevel> {
  @override
  final int typeId = 4;
  @override
  RiskLevel read(BinaryReader reader) => 
    RiskLevel.values[reader.readByte()];
  @override
  void write(BinaryWriter writer, RiskLevel obj) => 
    writer.writeByte(obj.index);
}

class EventActionAdapter extends TypeAdapter<EventAction> {
  @override
  final int typeId = 5;
  @override
  EventAction read(BinaryReader reader) => 
    EventAction.values[reader.readByte()];
  @override
  void write(BinaryWriter writer, EventAction obj) => 
    writer.writeByte(obj.index);
}
