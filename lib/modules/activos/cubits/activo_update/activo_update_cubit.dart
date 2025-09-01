import 'package:app_inventario/models/activo_edit_model.dart';
import 'package:app_inventario/modules/activos/services/activos_service.dart';
import 'package:app_inventario/modules/activos/cubits/activo_detail/activo_detail_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'activo_update_state.dart';

class ActivoUpdateCubit extends Cubit<ActivoUpdateState> {
  ActivoUpdateCubit({this.detailCubit}) : super(const ActivoUpdateState());

  final _activoService = ActivosService();
  final ActivoDetailCubit? detailCubit;

  Future<void> uploadImg(String filePath) async {
    emit(
      state.copyWith(
        status: ActivoUpdateStatus.uploading,
        uploadedImagePath: filePath,
      ),
    );

    try {
      final response = await _activoService.uploadImg(filePath);
      if (response.success) {
        setUpdateInfo(imagen: response.data);
        emit(state.copyWith(status: ActivoUpdateStatus.uploaded, error: null));
      } else {
        emit(
          state.copyWith(
            status: ActivoUpdateStatus.uploadError,
            error: response.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: ActivoUpdateStatus.uploadError,
          error: 'Error subiendo imagen: ${e.toString()}',
        ),
      );
    }
  }

  void setUpdateInfo({
    String? estado,
    String? estadoUso,
    String? imagen,
    String? custodio,
  }) {
    final currentForm = state.updateForm ?? ActivoPatch();
    final newForm = currentForm.copyWith(
      estado: estado,
      estadoUso: estadoUso,
      urlImg: imagen,
      userCustodio: custodio,
    );
    emit(state.copyWith(updateForm: newForm));
  }

  Future<void> saveActivoChanges(int id, ActivoPatch data) async {
    emit(state.copyWith(status: ActivoUpdateStatus.saving));

    try {
      final resp = await _activoService.editActivo(id, data);
      if (resp.success) {
        emit(
          state.copyWith(
            status: ActivoUpdateStatus.saved,
            updateForm: null,
            error: null,
          ),
        );
        detailCubit?.refreshActivo();
      } else {
        emit(
          state.copyWith(
            status: ActivoUpdateStatus.saveError,
            error: resp.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: ActivoUpdateStatus.saveError,
          error: 'Error guardando cambios: ${e.toString()}',
        ),
      );
    }
  }

  void reset() {
    emit(const ActivoUpdateState());
  }
}
