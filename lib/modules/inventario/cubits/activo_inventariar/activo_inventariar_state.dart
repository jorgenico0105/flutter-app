part of 'activo_inventariar_cubit.dart';

enum ActivoInventariarStatus { initial, loading, success, failure }

class ActivoInventariarState extends Equatable {
  final ActivoInventariarStatus status;
  final ActivoInventarioForm? inventarioActivoForm;
  final ActivoInventariadoResponse? activoInventariadoResp;
  final String? error;

  const ActivoInventariarState({
    this.status = ActivoInventariarStatus.initial,
    this.inventarioActivoForm,
    this.activoInventariadoResp,
    this.error,
  });

  bool get isFormValid => 
      inventarioActivoForm != null &&
      inventarioActivoForm!.idInv != null &&
      inventarioActivoForm!.idActivo != null;

  ActivoInventariarState copyWith({
    ActivoInventariarStatus? status,
    Object? inventarioActivoForm = _unset,
    Object? activoInventariadoResp = _unset,
    Object? error = _unset,
  }) {
    return ActivoInventariarState(
      status: status ?? this.status,
      inventarioActivoForm: identical(inventarioActivoForm, _unset) 
          ? this.inventarioActivoForm 
          : inventarioActivoForm as ActivoInventarioForm?,
      activoInventariadoResp: identical(activoInventariadoResp, _unset) 
          ? this.activoInventariadoResp 
          : activoInventariadoResp as ActivoInventariadoResponse?,
      error: identical(error, _unset) 
          ? this.error 
          : error as String?,
    );
  }

  @override
  List<Object?> get props => [
        status,
        inventarioActivoForm,
        activoInventariadoResp,
        error,
      ];
}

const _unset = Object();