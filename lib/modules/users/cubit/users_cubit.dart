import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_inventario/services/users_service.dart';
import 'package:app_inventario/models/users_model.dart';
import 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  UsersCubit() : super(const UsersState());

  final UserService _userService = UserService();

  final Map<String, List<UsuariosResponse>> _usersCache = {};

  Future<void> getUsuarios(String agencia) async {
    if (_usersCache.containsKey(agencia)) {
      emit(
        state.copyWith(
          status: UsersStatus.success,
          users: _usersCache[agencia]!,
        ),
      );
      return;
    }

    emit(state.copyWith(status: UsersStatus.loading));

    try {
      final response = await _userService.getUsuarios(agencia);

      if (response.success && response.data != null) {
        final List<UsuariosResponse> usersList =
            response.data as List<UsuariosResponse>;
        _usersCache[agencia] = usersList;

        emit(state.copyWith(status: UsersStatus.success, users: usersList));
      } else {
        emit(
          state.copyWith(
            status: UsersStatus.failure,
            error: response.message.isEmpty
                ? 'Error desconocido'
                : response.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: UsersStatus.failure,
          error: 'Error al cargar usuarios: ${e.toString()}',
        ),
      );
    }
  }

  void clearCache() {
    _usersCache.clear();
    emit(const UsersState());
  }

  void resetAll() {
    clearCache();
    emit(const UsersState());
  }

  List<UsuariosResponse>? getCachedUsers(String agencia) {
    return _usersCache[agencia];
  }
}
