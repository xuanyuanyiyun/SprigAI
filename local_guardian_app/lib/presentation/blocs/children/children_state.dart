part of 'children_bloc.dart';

abstract class ChildrenState extends Equatable {
  const ChildrenState();

  @override
  List<Object?> get props => [];
}

class ChildrenInitial extends ChildrenState {
  const ChildrenInitial();
}

class ChildrenLoading extends ChildrenState {
  const ChildrenLoading();
}

class ChildrenLoaded extends ChildrenState {
  final List<ChildProfile> children;

  const ChildrenLoaded({required this.children});

  @override
  List<Object?> get props => [children];
}

class ChildrenError extends ChildrenState {
  final String message;

  const ChildrenError(this.message);

  @override
  List<Object?> get props => [message];
}
