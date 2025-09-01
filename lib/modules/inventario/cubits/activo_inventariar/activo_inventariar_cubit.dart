import 'dart:developer';
import 'package:app_inventario/models/activo_inve_model.dart';
import 'package:app_inventario/modules/inventario/services/inventario_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'activo_inventariar_state.dart';

class ActivoInventariarCubit extends Cubit<ActivoInventariarState> {
  ActivoInventariarCubit() : super(const ActivoInventariarState());

  final _inventarioService = InventarioService();

  void setActivoInventarioForm({
    int? idInv,
    int? idActivo,
    String? comment,
    bool? changeState,
    bool? isLost,
    String? qrId,
  }) {
    final currentForm = state.inventarioActivoForm ?? ActivoInventarioForm();

    emit(
      state.copyWith(
        inventarioActivoForm: currentForm.copyWith(
          idInv: idInv,
          idActivo: idActivo,
          comment: comment,
          isLost: isLost,
          changeState: changeState,
          qrId: qrId,
        ),
      ),
    );
  }

  void clearForm() {
    emit(
      state.copyWith(
        inventarioActivoForm: null,
        activoInventariadoResp: null,
        error: null,
      ),
    );
  }

  Future<void> inventariarActivo() async {
    if (state.inventarioActivoForm == null) {
      emit(
        state.copyWith(
          status: ActivoInventariarStatus.failure,
          error: 'Formulario de inventario no inicializado',
        ),
      );
      return;
    }

    emit(state.copyWith(status: ActivoInventariarStatus.loading));

    try {
      var resp = await _inventarioService.inventariarActivo(
        state.inventarioActivoForm!,
      );
      if (resp.success) {
        emit(
          state.copyWith(
            status: ActivoInventariarStatus.success,
            activoInventariadoResp: resp.data,
            error: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: ActivoInventariarStatus.failure,
            error: resp.message,
          ),
        );
      }
    } catch (e) {
      log('Error  activo: ${e.toString()}');
      String errorMessage = 'Error al inventariar activo';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(
        state.copyWith(
          status: ActivoInventariarStatus.failure,
          error: errorMessage,
        ),
      );
    }
  }

  void reset() {
    emit(const ActivoInventariarState());
  }
}
