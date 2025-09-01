import 'dart:developer';
import 'package:app_inventario/models/post_invt_model.dart';
import 'package:app_inventario/modules/inventario/services/inventario_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'inventario_finalize_state.dart';

class InventarioFinalizeCubit extends Cubit<InventarioFinalizeState> {
  InventarioFinalizeCubit() : super(const InventarioFinalizeState());
  
  final _inventarioService = InventarioService();

  Future<void> finalizarInventario(int id) async {
    emit(state.copyWith(
      finalizeStatus: FinInventarioStatus.loading,
      inventarioId: id,
    ));
    
    try {
      final resp = await _inventarioService.finalizarInvetario(id);
      if (resp.success) {
        emit(state.copyWith(
          finalizeStatus: FinInventarioStatus.success,
          finInvResponse: resp.data,
          error: null,
        ));
      } else {
        emit(state.copyWith(
          finalizeStatus: FinInventarioStatus.failure,
          error: resp.message,
        ));
      }
    } catch (e) {
      log('Error finalizing inventario: ${e.toString()}');
      String errorMessage = 'Error al finalizar el inventario';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(state.copyWith(
        finalizeStatus: FinInventarioStatus.failure,
        error: errorMessage,
      ));
    }
  }

  Future<void> getReporte(dynamic id) async {
    emit(state.copyWith(
      reportStatus: ReportStatus.loading,
      reportId: id,
    ));
    
    try {
      final res = await _inventarioService.getReport(id);
      if (res.success) {
        emit(state.copyWith(
          reportStatus: ReportStatus.success,
          error: null,
        ));
      } else {
        emit(state.copyWith(
          reportStatus: ReportStatus.failure,
          error: res.message,
        ));
      }
    } catch (e) {
      log('Error getting report: ${e.toString()}');
      String errorMessage = 'Error al obtener el reporte';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(state.copyWith(
        reportStatus: ReportStatus.failure,
        error: errorMessage,
      ));
    }
  }

  void reset() {
    emit(const InventarioFinalizeState());
  }
}