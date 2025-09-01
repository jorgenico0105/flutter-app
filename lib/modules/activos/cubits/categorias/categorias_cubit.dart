import 'dart:developer';
import 'package:app_inventario/models/categoria_model.dart';
import 'package:app_inventario/models/activos_list_model.dart' hide Categoria;
import 'package:app_inventario/modules/activos/services/activos_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'categorias_state.dart';

class CategoriasCubit extends Cubit<CategoriasState> {
  CategoriasCubit() : super(const CategoriasState());
  
  final _activoService = ActivosService();
  Future<void> getCategorias() async {
    emit(state.copyWith(status: CategoriasStatus.loading));
    
    try {
      final response = await _activoService.getCategorias();
      if (response.success) {
        emit(state.copyWith(
          status: CategoriasStatus.success,
          categorias: response.data,
          error: null,
        ));
      } else {
        emit(state.copyWith(
          status: CategoriasStatus.failure,
          error: response.message,
        ));
      }
    } catch (e) {
      log('Error loading categories: ${e.toString()}');
      String errorMessage = 'Error al cargar las categorías';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(state.copyWith(
        status: CategoriasStatus.failure,
        error: errorMessage,
      ));
    }
  }

  Map<String, int> getActivosCounts(
    String agenciaId, 
    List<ActivosListResponse> activos
  ) {
    final counts = <String, int>{};
    for (final categoria in state.categorias) {
      if (categoria.id != null) {
        counts[categoria.id!] = activos
            .where((a) => a.categoria?.id == categoria.id)
            .length;
      }
    }
    return counts;
  }

  void updateActivosCounts(String agenciaId, List<ActivosListResponse> activos) {
    final counts = getActivosCounts(agenciaId, activos);
    emit(state.copyWith(activosCounts: counts));
  }

  void reset() {
    emit(const CategoriasState());
  }
}