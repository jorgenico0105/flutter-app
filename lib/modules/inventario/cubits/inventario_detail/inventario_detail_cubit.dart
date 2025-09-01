import 'dart:developer';
import 'package:app_inventario/models/inventario_detail_model.dart';
import 'package:app_inventario/modules/inventario/services/inventario_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'inventario_detail_state.dart';

class InventarioDetailCubit extends Cubit<InventarioDetailState> {
  InventarioDetailCubit() : super(const InventarioDetailState());
  
  final _inventarioService = InventarioService();

  Future<void> getOneInventario(String id) async {
    emit(state.copyWith(
      status: InventarioDetailStatus.loading,
      selectedId: id,
    ));
    
    try {
      final resp = await _inventarioService.getInventarioDetail(id);
      if (resp.success) {
        log('Inventario detail loaded: ${resp.data}');
        emit(state.copyWith(
          status: InventarioDetailStatus.success,
          inventarioDetail: resp.data,
          error: null,
        ));
      } else {
        emit(state.copyWith(
          status: InventarioDetailStatus.failure,
          error: resp.message,
        ));
      }
    } catch (e) {
      log('Error getting inventario detail: ${e.toString()}');
      String errorMessage = 'Error al cargar el inventario';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(state.copyWith(
        status: InventarioDetailStatus.failure,
        error: errorMessage,
      ));
    }
  }

  Future<void> refreshInventario() async {
    if (state.selectedId != null) {
      await getOneInventario(state.selectedId!);
    }
  }

  void reset() {
    emit(const InventarioDetailState());
  }

  void resetExceptSelection() {
    emit(InventarioDetailState(
      selectedId: state.selectedId,
    ));
  }
}