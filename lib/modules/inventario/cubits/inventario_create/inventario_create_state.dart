part of 'inventario_create_cubit.dart';

enum InitInvStatus { initial, loading, success, failure }

class InventarioCreateState extends Equatable {
  final InitInvStatus status;
  final InventarioFormModel? credenciales;
  final PostInvResponse? postInvResponse;
  final String? error;

  const InventarioCreateState({
    this.status = InitInvStatus.initial,
    this.credenciales,
    this.postInvResponse,
    this.error,
  });

  bool get isFormValid => 
      credenciales != null && 
      credenciales!.agencia != null && 
      credenciales!.agencia!.isNotEmpty &&
      credenciales!.initiatedBy != null && 
      credenciales!.initiatedBy!.isNotEmpty;

  InventarioCreateState copyWith({
    InitInvStatus? status,
    Object? credenciales = _unset,
    Object? postInvResponse = _unset,
    Object? error = _unset,
  }) {
    return InventarioCreateState(
      status: status ?? this.status,
      credenciales: identical(credenciales, _unset) 
          ? this.credenciales 
          : credenciales as InventarioFormModel?,
      postInvResponse: identical(postInvResponse, _unset) 
          ? this.postInvResponse 
          : postInvResponse as PostInvResponse?,
      error: identical(error, _unset) 
          ? this.error 
          : error as String?,
    );
  }

  @override
  List<Object?> get props => [
        status,
        credenciales,
        postInvResponse,
        error,
      ];
}

const _unset = Object();