part of 'inventario_detail_cubit.dart';

enum InventarioDetailStatus { initial, loading, success, failure }

class InventarioDetailState extends Equatable {
  final InventarioDetailStatus status;
  final InventarioRes? inventarioDetail;
  final String? selectedId;
  final String? error;

  const InventarioDetailState({
    this.status = InventarioDetailStatus.initial,
    this.inventarioDetail,
    this.selectedId,
    this.error,
  });

  InventarioDetailState copyWith({
    InventarioDetailStatus? status,
    InventarioRes? inventarioDetail,
    String? selectedId,
    Object? error = _unset,
  }) {
    return InventarioDetailState(
      status: status ?? this.status,
      inventarioDetail: inventarioDetail ?? this.inventarioDetail,
      selectedId: selectedId ?? this.selectedId,
      error: identical(error, _unset) 
          ? this.error 
          : error as String?,
    );
  }

  @override
  List<Object?> get props => [
        status,
        inventarioDetail,
        selectedId,
        error,
      ];
}

const _unset = Object();