import 'dart:developer';
import 'package:app_inventario/models/activo_model.dart';
import 'package:app_inventario/modules/activos/services/activos_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'activo_detail_state.dart';

class ActivoDetailCubit extends Cubit<ActivoDetailState> {
  ActivoDetailCubit() : super(const ActivoDetailState());
  
  final _activoService = ActivosService();

  Future<void> getDetailActivo(int id) async {
    emit(state.copyWith(status: ActivoDetailStatus.loading));
    try {
      final response = await _activoService.getOneActivo(id);
      if (response.success) {
        emit(state.copyWith(
          status: ActivoDetailStatus.success,
          activo: response.data,
          error: null,
        ));
      } else {
        emit(state.copyWith(
          status: ActivoDetailStatus.failure,
          error: response.message,
        ));
      }
    } catch (e) {
      log(e.toString());
      String errorMessage = 'Error al cargar el activo';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(state.copyWith(
        status: ActivoDetailStatus.failure,
        error: errorMessage,
      ));
    }
  }

  Future<void> refreshActivo() async {
    if (state.activo != null) {
      await getDetailActivo(int.parse(state.activo!.id!));
    }
  }

  void reset() {
    emit(const ActivoDetailState());
  }
}