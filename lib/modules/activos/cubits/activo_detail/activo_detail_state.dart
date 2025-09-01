part of 'activo_detail_cubit.dart';

enum ActivoDetailStatus { initial, loading, success, failure }

class ActivoDetailState extends Equatable {
  final ActivoDetailStatus status;
  final ActivoResponse? activo;
  final String? error;

  const ActivoDetailState({
    this.status = ActivoDetailStatus.initial,
    this.activo,
    this.error,
  });

  ActivoDetailState copyWith({
    ActivoDetailStatus? status,
    ActivoResponse? activo,
    String? error,
  }) {
    return ActivoDetailState(
      status: status ?? this.status,
      activo: activo ?? this.activo,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, activo, error];
}