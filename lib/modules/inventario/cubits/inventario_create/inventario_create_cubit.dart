import 'dart:developer';
import 'package:app_inventario/models/post_invt_model.dart';
import 'package:app_inventario/models/inventario_detail_model.dart';
import 'package:app_inventario/modules/inventario/services/inventario_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'inventario_create_state.dart';

class InventarioCreateCubit extends Cubit<InventarioCreateState> {
  InventarioCreateCubit() : super(const InventarioCreateState());
  
  final _inventarioService = InventarioService();

  void setCredenciales({String? agencia, String? initiatedBy}) {
    final currentForm = state.credenciales ?? InventarioFormModel();
    emit(state.copyWith(
      credenciales: currentForm.copyWith(
        agencia: agencia,
        initiatedBy: initiatedBy,
      ),
    ));
  }

  void clearForm() {
    emit(state.copyWith(
      credenciales: null,
      postInvResponse: null,
      error: null,
    ));
  }

  Future<void> iniciarInv() async {
    if (state.credenciales == null) {
      emit(state.copyWith(
        status: InitInvStatus.failure,
        error: 'Credenciales no configuradas',
      ));
      return;
    }

    emit(state.copyWith(status: InitInvStatus.loading));
    
    try {
      var resp = await _inventarioService.initInventario(state.credenciales!);
      if (resp.success) {
        emit(state.copyWith(
          status: InitInvStatus.success,
          postInvResponse: resp.data,
          error: null,
        ));
      } else {
        emit(state.copyWith(
          status: InitInvStatus.failure,
          error: resp.message,
        ));
      }
    } catch (e) {
      log('Error creating inventario: ${e.toString()}');
      String errorMessage = 'Error al crear el inventario';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(state.copyWith(
        status: InitInvStatus.failure,
        error: errorMessage,
      ));
    }
  }

  void reset() {
    emit(const InventarioCreateState());
  }
}