import 'dart:developer';
import 'package:app_inventario/models/activos_list_model.dart';
import 'package:app_inventario/modules/activos/services/activos_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'activos_list_state.dart';

class ActivosListCubit extends Cubit<ActivosListState> {
  ActivosListCubit() : super(const ActivosListState());

  final _activoService = ActivosService();

  Future<void> getAllActivos(String agenciaId) async {
    emit(
      state.copyWith(
        status: ActivosListStatus.loading,
        selectedAgencia: agenciaId,
      ),
    );

    try {
      final response = await _activoService.getAllActivosAgencia(agenciaId);
      if (response.success) {
        emit(
          state.copyWith(
            status: ActivosListStatus.success,
            activos: response.data,
            hasReachedMax: false,
            error: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: ActivosListStatus.failure,
            error: response.message,
          ),
        );
      }
    } catch (e) {
      log('Error getting activos: ${e.toString()}');
      String errorMessage = 'Error al cargar los activos';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(
        state.copyWith(status: ActivosListStatus.failure, error: errorMessage),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.hasReachedMax ||
        state.status == ActivosListStatus.loading ||
        state.status == ActivosListStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(status: ActivosListStatus.loadingMore));

    emit(
      state.copyWith(status: ActivosListStatus.success, hasReachedMax: true),
    );
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void clearSearch() {
    emit(state.copyWith(searchQuery: null));
  }

  void resetExceptSelection() {
    emit(ActivosListState(selectedAgencia: state.selectedAgencia));
  }

  void reset() {
    emit(const ActivosListState());
  }
}
