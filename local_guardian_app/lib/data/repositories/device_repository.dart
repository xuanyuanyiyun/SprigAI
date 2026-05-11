import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/child_profile.dart';
import '../models/family_policy.dart';

class DeviceRepository {
  static const String _childrenBoxName = 'children';
  static const String _policiesBoxName = 'policies';
  final _uuid = const Uuid();

  Future<List<ChildProfile>> getChildren() async {
    final box = Hive.box<ChildProfile>(_childrenBoxName);
    return box.values.toList();
  }

  Future<ChildProfile?> getChildById(String id) async {
    final box = Hive.box<ChildProfile>(_childrenBoxName);
    return box.get(id);
  }

  Future<ChildProfile> addChild({
    required String name,
    required DateTime birthDate,
    required ProtectionMode protectionMode,
    List<String>? deviceIds,
  }) async {
    final box = Hive.box<ChildProfile>(_childrenBoxName);
    final now = DateTime.now();
    final child = ChildProfile(
      id: _uuid.v4(),
      name: name,
      birthDate: birthDate,
      protectionMode: protectionMode,
      deviceIds: deviceIds ?? [],
      createdAt: now,
      updatedAt: now,
    );
    await box.put(child.id, child);

    final policiesBox = Hive.box<FamilyPolicy>(_policiesBoxName);
    final policy = FamilyPolicy.defaultForAge(child.age).copyWith(
      id: _uuid.v4(),
      familyId: 'default',
      childId: child.id,
    );
    await policiesBox.put(policy.id, policy);

    return child;
  }

  Future<ChildProfile> updateChild(ChildProfile child) async {
    final box = Hive.box<ChildProfile>(_childrenBoxName);
    final updated = child.copyWith(updatedAt: DateTime.now());
    await box.put(updated.id, updated);
    return updated;
  }

  Future<void> deleteChild(String id) async {
    final box = Hive.box<ChildProfile>(_childrenBoxName);
    await box.delete(id);

    final policiesBox = Hive.box<FamilyPolicy>(_policiesBoxName);
    final policies = policiesBox.values.where((p) => p.childId == id);
    for (final policy in policies) {
      await policiesBox.delete(policy.id);
    }
  }

  Future<FamilyPolicy?> getPolicyForChild(String childId) async {
    final box = Hive.box<FamilyPolicy>(_policiesBoxName);
    final policies = box.values.where((p) => p.childId == childId);
    return policies.isNotEmpty ? policies.first : null;
  }

  Future<FamilyPolicy> updatePolicy(FamilyPolicy policy) async {
    final box = Hive.box<FamilyPolicy>(_policiesBoxName);
    final updated = FamilyPolicy(
      id: policy.id,
      familyId: policy.familyId,
      childId: policy.childId,
      timePolicy: policy.timePolicy,
      contentPolicy: policy.contentPolicy,
      updatedAt: DateTime.now(),
    );
    await box.put(updated.id, updated);
    return updated;
  }

  Future<int> getConnectedDevicesCount() async {
    final children = await getChildren();
    return children.fold<int>(
      0,
      (sum, child) => sum + child.deviceIds.length,
    );
  }

  Future<void> addDeviceToChild(String childId, String deviceId) async {
    final child = await getChildById(childId);
    if (child != null) {
      final updatedDevices = List<String>.from(child.deviceIds)..add(deviceId);
      await updateChild(child.copyWith(deviceIds: updatedDevices));
    }
  }

  Future<void> removeDeviceFromChild(String childId, String deviceId) async {
    final child = await getChildById(childId);
    if (child != null) {
      final updatedDevices = List<String>.from(child.deviceIds)
        ..remove(deviceId);
      await updateChild(child.copyWith(deviceIds: updatedDevices));
    }
  }
}
