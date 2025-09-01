import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:app_inventario/modules/inventario/services/inventario_service.dart';

part 'delete_inventario_state.dart';

class DeleteInventarioCubit extends Cubit<DeleteInventarioState> {
  final InventarioService _inventarioService = InventarioService();

  DeleteInventarioCubit() : super(DeleteInventarioInitial());

  Future<void> deleteInventario(String inventarioId) async {
    emit(DeleteInventarioLoading());
    final int idInv = int.parse(inventarioId);
    try {
      final response = await _inventarioService.deleteInventario(idInv);

      if (response.success) {
        emit(
          DeleteInventarioSuccess(
            message: response.message.isNotEmpty
                ? response.message
                : 'Inventario eliminado correctamente',
          ),
        );
      } else {
        emit(
          DeleteInventarioFailure(
            error: response.message.isNotEmpty
                ? response.message
                : 'Error al eliminar el inventario',
          ),
        );
      }
    } catch (e) {
      emit(DeleteInventarioFailure(error: 'Error inesperado: ${e.toString()}'));
    }
  }

  void resetState() {
    emit(DeleteInventarioInitial());
  }
}
