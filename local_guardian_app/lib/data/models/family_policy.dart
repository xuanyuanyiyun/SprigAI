import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'family_policy.g.dart';

@HiveType(typeId: 8)
class TimeWindow extends Equatable {
  @HiveField(0)
  final String startTime;

  @HiveField(1)
  final String endTime;

  @HiveField(2)
  final List<int> weekdays;

  const TimeWindow({
    required this.startTime,
    required this.endTime,
    required this.weekdays,
  });

  bool get isWeekday => weekdays.length == 5 && 
    weekdays.every((d) => d >= 1 && d <= 5);
  
  bool get isWeekend => weekdays.length == 2 && 
    weekdays.contains(6) && weekdays.contains(7);

  bool containsTime(TimeOfDay time) {
    final start = _parseTime(startTime);
    final end = _parseTime(endTime);
    
    final currentMinutes = time.hour * 60 + time.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    
    if (startMinutes <= endMinutes) {
      return currentMinutes >= startMinutes && currentMinutes <= endMinutes;
    } else {
      return currentMinutes >= startMinutes || currentMinutes <= endMinutes;
    }
  }

  TimeOfDay _parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  @override
  List<Object?> get props => [startTime, endTime, weekdays];
}

@HiveType(typeId: 9)
class TimePolicy extends Equatable {
  @HiveField(0)
  final int dailyLimitMinutes;

  @HiveField(1)
  final bool allowOvertime;

  @HiveField(2)
  final int maxOvertimeMinutes;

  @HiveField(3)
  final List<TimeWindow> restrictedWindows;

  @HiveField(4)
  final List<TimeWindow> allowedWindows;

  const TimePolicy({
    required this.dailyLimitMinutes,
    this.allowOvertime = false,
    this.maxOvertimeMinutes = 0,
    this.restrictedWindows = const [],
    this.allowedWindows = const [],
  });

  Duration get dailyLimit => Duration(minutes: dailyLimitMinutes);
  
  Duration get maxOvertime => Duration(minutes: maxOvertimeMinutes);

  String get formattedLimit {
    final hours = dailyLimitMinutes ~/ 60;
    if (hours > 0) {
      return '${hours}小时';
    }
    return '${dailyLimitMinutes}分钟';
  }

  bool isWithinAllowedWindow(TimeOfDay current, int weekday) {
    for (final window in restrictedWindows) {
      if (window.weekdays.contains(weekday) && window.containsTime(current)) {
        return false;
      }
    }
    
    if (allowedWindows.isNotEmpty) {
      return allowedWindows.any(
        (w) => w.weekdays.contains(weekday) && w.containsTime(current),
      );
    }
    
    return true;
  }

  @override
  List<Object?> get props => [
    dailyLimitMinutes, allowOvertime, maxOvertimeMinutes,
    restrictedWindows, allowedWindows,
  ];
}

@HiveType(typeId: 10)
class ContentPolicy extends Equatable {
  @HiveField(0)
  final bool blockPornographic;

  @HiveField(1)
  final bool blockViolent;

  @HiveField(2)
  final bool blockGambling;

  @HiveField(3)
  final bool blockCyberbullying;

  @HiveField(4)
  final bool blockScam;

  @HiveField(5)
  final bool blockDeepfake;

  @HiveField(6)
  final bool warnInappropriate;

  @HiveField(7)
  final List<String> customBlockedDomains;

  @HiveField(8)
  final List<String> customAllowedDomains;

  const ContentPolicy({
    this.blockPornographic = true,
    this.blockViolent = true,
    this.blockGambling = true,
    this.blockCyberbullying = true,
    this.blockScam = true,
    this.blockDeepfake = true,
    this.warnInappropriate = true,
    this.customBlockedDomains = const [],
    this.customAllowedDomains = const [],
  });

  bool isBlocked(RiskCategory category) {
    switch (category) {
      case RiskCategory.pornographic:
        return blockPornographic;
      case RiskCategory.violent:
        return blockViolent;
      case RiskCategory.gambling:
        return blockGambling;
      case RiskCategory.cyberbullying:
        return blockCyberbullying;
      case RiskCategory.scam:
        return blockScam;
      case RiskCategory.deepfake:
        return blockDeepfake;
      case RiskCategory.inappropriate:
        return warnInappropriate;
      case RiskCategory.other:
        return false;
    }
  }

  @override
  List<Object?> get props => [
    blockPornographic, blockViolent, blockGambling,
    blockCyberbullying, blockScam, blockDeepfake,
    warnInappropriate, customBlockedDomains, customAllowedDomains,
  ];
}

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

@HiveType(typeId: 11)
class FamilyPolicy extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String familyId;

  @HiveField(2)
  final String childId;

  @HiveField(3)
  final TimePolicy timePolicy;

  @HiveField(4)
  final ContentPolicy contentPolicy;

  @HiveField(5)
  final DateTime updatedAt;

  const FamilyPolicy({
    required this.id,
    required this.familyId,
    required this.childId,
    required this.timePolicy,
    required this.contentPolicy,
    required this.updatedAt,
  });

  static FamilyPolicy defaultForAge(int age) {
    int dailyLimit;
    if (age < 7) {
      dailyLimit = 30;
    } else if (age < 10) {
      dailyLimit = 60;
    } else if (age < 13) {
      dailyLimit = 90;
    } else {
      dailyLimit = 120;
    }

    return FamilyPolicy(
      id: '',
      familyId: '',
      childId: '',
      timePolicy: TimePolicy(
        dailyLimitMinutes: dailyLimit,
        restrictedWindows: [
          const TimeWindow(
            startTime: '21:00',
            endTime: '07:00',
            weekdays: [1, 2, 3, 4, 5],
          ),
          const TimeWindow(
            startTime: '22:00',
            endTime: '08:00',
            weekdays: [6, 7],
          ),
        ],
      ),
      contentPolicy: const ContentPolicy(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    id, familyId, childId, timePolicy, contentPolicy, updatedAt,
  ];
}

class FamilyPolicyAdapter extends TypeAdapter<FamilyPolicy> {
  @override
  final int typeId = 11;

  @override
  FamilyPolicy read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) 
        reader.readByte(): reader.read(),
    };
    return FamilyPolicy(
      id: fields[0] as String,
      familyId: fields[1] as String,
      childId: fields[2] as String,
      timePolicy: fields[3] as TimePolicy,
      contentPolicy: fields[4] as ContentPolicy,
      updatedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, FamilyPolicy obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.familyId)
      ..writeByte(2)..write(obj.childId)
      ..writeByte(3)..write(obj.timePolicy)
      ..writeByte(4)..write(obj.contentPolicy)
      ..writeByte(5)..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FamilyPolicyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TimePolicyAdapter extends TypeAdapter<TimePolicy> {
  @override
  final int typeId = 9;

  @override
  TimePolicy read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) 
        reader.readByte(): reader.read(),
    };
    return TimePolicy(
      dailyLimitMinutes: fields[0] as int,
      allowOvertime: fields[1] as bool? ?? false,
      maxOvertimeMinutes: fields[2] as int? ?? 0,
      restrictedWindows: (fields[3] as List?)?.cast<TimeWindow>() ?? [],
      allowedWindows: (fields[4] as List?)?.cast<TimeWindow>() ?? [],
    );
  }

  @override
  void write(BinaryWriter writer, TimePolicy obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)..write(obj.dailyLimitMinutes)
      ..writeByte(1)..write(obj.allowOvertime)
      ..writeByte(2)..write(obj.maxOvertimeMinutes)
      ..writeByte(3)..write(obj.restrictedWindows)
      ..writeByte(4)..write(obj.allowedWindows);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimePolicyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ContentPolicyAdapter extends TypeAdapter<ContentPolicy> {
  @override
  final int typeId = 10;

  @override
  ContentPolicy read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) 
        reader.readByte(): reader.read(),
    };
    return ContentPolicy(
      blockPornographic: fields[0] as bool? ?? true,
      blockViolent: fields[1] as bool? ?? true,
      blockGambling: fields[2] as bool? ?? true,
      blockCyberbullying: fields[3] as bool? ?? true,
      blockScam: fields[4] as bool? ?? true,
      blockDeepfake: fields[5] as bool? ?? true,
      warnInappropriate: fields[6] as bool? ?? true,
      customBlockedDomains: (fields[7] as List?)?.cast<String>() ?? [],
      customAllowedDomains: (fields[8] as List?)?.cast<String>() ?? [],
    );
  }

  @override
  void write(BinaryWriter writer, ContentPolicy obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)..write(obj.blockPornographic)
      ..writeByte(1)..write(obj.blockViolent)
      ..writeByte(2)..write(obj.blockGambling)
      ..writeByte(3)..write(obj.blockCyberbullying)
      ..writeByte(4)..write(obj.blockScam)
      ..writeByte(5)..write(obj.blockDeepfake)
      ..writeByte(6)..write(obj.warnInappropriate)
      ..writeByte(7)..write(obj.customBlockedDomains)
      ..writeByte(8)..write(obj.customAllowedDomains);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentPolicyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TimeWindowAdapter extends TypeAdapter<TimeWindow> {
  @override
  final int typeId = 8;

  @override
  TimeWindow read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) 
        reader.readByte(): reader.read(),
    };
    return TimeWindow(
      startTime: fields[0] as String,
      endTime: fields[1] as String,
      weekdays: (fields[2] as List).cast<int>(),
    );
  }

  @override
  void write(BinaryWriter writer, TimeWindow obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)..write(obj.startTime)
      ..writeByte(1)..write(obj.endTime)
      ..writeByte(2)..write(obj.weekdays);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeWindowAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
