part of 'delete_inventario_cubit.dart';

sealed class DeleteInventarioState extends Equatable {
  const DeleteInventarioState();

  @override
  List<Object?> get props => [];
}

final class DeleteInventarioInitial extends DeleteInventarioState {}

final class DeleteInventarioLoading extends DeleteInventarioState {}

final class DeleteInventarioSuccess extends DeleteInventarioState {
  final String message;
  const DeleteInventarioSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

final class DeleteInventarioFailure extends DeleteInventarioState {
  final String error;
  const DeleteInventarioFailure({required this.error});

  @override
  List<Object?> get props => [error];
}
