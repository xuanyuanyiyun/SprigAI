import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/child_profile.dart';
import '../../data/repositories/device_repository.dart';

part 'children_event.dart';
part 'children_state.dart';

class ChildrenBloc extends Bloc<ChildrenEvent, ChildrenState> {
  final DeviceRepository deviceRepository;

  ChildrenBloc({required this.deviceRepository}) : super(const ChildrenInitial()) {
    on<LoadChildren>(_onLoadChildren);
    on<AddChild>(_onAddChild);
    on<UpdateChild>(_onUpdateChild);
    on<DeleteChild>(_onDeleteChild);
  }

  Future<void> _onLoadChildren(
    LoadChildren event,
    Emitter<ChildrenState> emit,
  ) async {
    emit(const ChildrenLoading());
    try {
      final children = await deviceRepository.getChildren();
      emit(ChildrenLoaded(children: children));
    } catch (e) {
      emit(ChildrenError(e.toString()));
    }
  }

  Future<void> _onAddChild(
    AddChild event,
    Emitter<ChildrenState> emit,
  ) async {
    final currentState = state;
    if (currentState is ChildrenLoaded) {
      try {
        final newChild = await deviceRepository.addChild(
          name: event.name,
          birthDate: event.birthDate,
          protectionMode: event.protectionMode,
        );
        final updatedChildren = [...currentState.children, newChild];
        emit(ChildrenLoaded(children: updatedChildren));
      } catch (e) {
        emit(ChildrenError(e.toString()));
      }
    }
  }

  Future<void> _onUpdateChild(
    UpdateChild event,
    Emitter<ChildrenState> emit,
  ) async {
    final currentState = state;
    if (currentState is ChildrenLoaded) {
      try {
        final updatedChild = await deviceRepository.updateChild(event.child);
        final updatedChildren = currentState.children.map((c) {
          return c.id == updatedChild.id ? updatedChild : c;
        }).toList();
        emit(ChildrenLoaded(children: updatedChildren));
      } catch (e) {
        emit(ChildrenError(e.toString()));
      }
    }
  }

  Future<void> _onDeleteChild(
    DeleteChild event,
    Emitter<ChildrenState> emit,
  ) async {
    final currentState = state;
    if (currentState is ChildrenLoaded) {
      try {
        await deviceRepository.deleteChild(event.childId);
        final updatedChildren = currentState.children
            .where((c) => c.id != event.childId)
            .toList();
        emit(ChildrenLoaded(children: updatedChildren));
      } catch (e) {
        emit(ChildrenError(e.toString()));
      }
    }
  }
}
