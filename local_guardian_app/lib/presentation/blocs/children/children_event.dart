part of 'children_bloc.dart';

abstract class ChildrenEvent extends Equatable {
  const ChildrenEvent();

  @override
  List<Object?> get props => [];
}

class LoadChildren extends ChildrenEvent {
  const LoadChildren();
}

class AddChild extends ChildrenEvent {
  final String name;
  final DateTime birthDate;
  final ProtectionMode protectionMode;

  const AddChild({
    required this.name,
    required this.birthDate,
    required this.protectionMode,
  });

  @override
  List<Object?> get props => [name, birthDate, protectionMode];
}

class UpdateChild extends ChildrenEvent {
  final ChildProfile child;

  const UpdateChild(this.child);

  @override
  List<Object?> get props => [child];
}

class DeleteChild extends ChildrenEvent {
  final String childId;

  const DeleteChild(this.childId);

  @override
  List<Object?> get props => [childId];
}
