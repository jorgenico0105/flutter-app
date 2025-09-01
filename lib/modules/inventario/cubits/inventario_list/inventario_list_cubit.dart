import 'dart:developer';
import 'package:app_inventario/models/inventario_list_model.dart';
import 'package:app_inventario/modules/inventario/services/inventario_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'inventario_list_state.dart';

class InventarioListCubit extends Cubit<InventarioListState> {
  InventarioListCubit() : super(const InventarioListState());
  
  final _inventarioService = InventarioService();

  Future<void> getInventarios(String user) async {
    emit(state.copyWith(
      status: InventariosListStatus.loading,
      selectedUser: user,
    ));
    
    try {
      final resp = await _inventarioService.getInventarios(user);
      if (resp.success) {
        emit(state.copyWith(
          status: InventariosListStatus.success,
          inventarios: resp.data,
          hasReachedMax: false,
          error: null,
        ));
      } else {
        emit(state.copyWith(
          status: InventariosListStatus.failure,
          error: resp.message,
        ));
      }
    } catch (e) {
      log('Error getting inventarios: ${e.toString()}');
      String errorMessage = 'Error al cargar los inventarios';
      if (e.toString().contains('Exception:')) {
        errorMessage = e.toString().replaceAll('Exception:', '').trim();
      }
      emit(state.copyWith(
        status: InventariosListStatus.failure,
        error: errorMessage,
      ));
    }
  }

  Future<void> loadMore() async {
    if (state.hasReachedMax || 
        state.status == InventariosListStatus.loading ||
        state.status == InventariosListStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(status: InventariosListStatus.loadingMore));
    
    emit(state.copyWith(
      status: InventariosListStatus.success,
      hasReachedMax: true,
    ));
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void clearSearch() {
    emit(state.copyWith(searchQuery: null));
  }

  void resetExceptUser() {
    emit(InventarioListState(
      selectedUser: state.selectedUser,
    ));
  }

  void reset() {
    emit(const InventarioListState());
  }
}