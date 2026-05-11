import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'child_profile.g.dart';

enum ProtectionMode {
  strict,
  moderate,
  growing,
}

@HiveType(typeId: 0)
class ChildProfile extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final DateTime birthDate;

  @HiveField(3)
  final ProtectionMode protectionMode;

  @HiveField(4)
  final List<String> deviceIds;

  @HiveField(5)
  final String? avatarUrl;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final DateTime updatedAt;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.protectionMode,
    required this.deviceIds,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  int get age {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  ProtectionMode get recommendedMode {
    if (age < 7) return ProtectionMode.strict;
    if (age < 13) return ProtectionMode.moderate;
    return ProtectionMode.growing;
  }

  String get modeDisplayName {
    switch (protectionMode) {
      case ProtectionMode.strict:
        return '严格模式';
      case ProtectionMode.moderate:
        return '适中模式';
      case ProtectionMode.growing:
        return '成长模式';
    }
  }

  String get modeDescription {
    switch (protectionMode) {
      case ProtectionMode.strict:
        return '全方位守护，仅允许教育类应用';
      case ProtectionMode.moderate:
        return '平衡模式，允许部分娱乐应用';
      case ProtectionMode.growing:
        return '自主管理，培养自律能力';
    }
  }

  ChildProfile copyWith({
    String? id,
    String? name,
    DateTime? birthDate,
    ProtectionMode? protectionMode,
    List<String>? deviceIds,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      protectionMode: protectionMode ?? this.protectionMode,
      deviceIds: deviceIds ?? this.deviceIds,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        birthDate,
        protectionMode,
        deviceIds,
        avatarUrl,
        createdAt,
        updatedAt,
      ];
}

class ChildProfileAdapter extends TypeAdapter<ChildProfile> {
  @override
  final int typeId = 0;

  @override
  ChildProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChildProfile(
      id: fields[0] as String,
      name: fields[1] as String,
      birthDate: fields[2] as DateTime,
      protectionMode: ProtectionMode.values[fields[3] as int],
      deviceIds: (fields[4] as List).cast<String>(),
      avatarUrl: fields[5] as String?,
      createdAt: fields[6] as DateTime,
      updatedAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ChildProfile obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.birthDate)
      ..writeByte(3)
      ..write(obj.protectionMode.index)
      ..writeByte(4)
      ..write(obj.deviceIds)
      ..writeByte(5)
      ..write(obj.avatarUrl)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChildProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ProtectionModeAdapter extends TypeAdapter<ProtectionMode> {
  @override
  final int typeId = 1;

  @override
  ProtectionMode read(BinaryReader reader) {
    return ProtectionMode.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, ProtectionMode obj) {
    writer.writeByte(obj.index);
  }
}
