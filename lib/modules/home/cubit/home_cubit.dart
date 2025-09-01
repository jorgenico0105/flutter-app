import 'package:app_inventario/models/categoria_model.dart';
import 'package:app_inventario/modules/activos/services/activos_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  final _activoService = ActivosService();
  void setGlobalAgencia() {}
  void getCategorias() async {
    emit(state.copyWith(status: HomeStatus.loading));
    final response = await _activoService.getCategorias();
    if (response.success) {
      emit(
        state.copyWith(status: HomeStatus.success, categorias: response.data),
      );
    } else {
      emit(state.copyWith(status: HomeStatus.failure));
    }
  }
}
