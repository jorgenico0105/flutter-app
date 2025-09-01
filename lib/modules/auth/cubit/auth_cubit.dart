import 'package:app_inventario/core/storage/general_preferences.dart';
import 'package:app_inventario/core/storage/user_preferences.dart';
import 'package:app_inventario/modules/auth/services/auth_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_inventario/models/auth_models.dart';
import 'package:equatable/equatable.dart';
part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState());
  final AuthService _authService = AuthService();
  void init() async {
    CredencialesModel cm = CredencialesModel(
      codigo: '',
      clave: '',
      empresa: '',
    );
    emit(state.copyWith(credentialsModel: cm));
  }

  void login() async {
    emit(state.copyWith(status: AuthStatus.loading));
    final empresaName = state.credentialsModel?.empresa ?? '';
    try {
      var serviceResponse = await _authService.loginApp(
        state.credentialsModel!,
      );
      if (serviceResponse.success) {
        emit(
          state.copyWith(
            status: AuthStatus.success,
            loginResponse: serviceResponse.data,
            empresa: empresaName,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            message: serviceResponse.message,
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.error, message: e.toString()));
    }
  }

  void setCredentials({String? codigo, String? clave, String? empresa}) {
    emit(
      state.copyWith(
        credentialsModel: state.credentialsModel!.copyWith(
          clave: clave,
          codigo: codigo,
          empresa: empresa,
        ),
      ),
    );
  }

  void logout() async {
    try {
      await GeneralPreferences.setGeneralPreferences(
        GeneralPreferences.generalPreferences,
      );
      await UsuarioPreferences.clear();

      emit(
        state.copyWith(
          status: AuthStatus.init,
          credentialsModel: null,
          loginResponse: null,
          empresa: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.error,
          message: 'Error al cerrar sesión: ${e.toString()}',
        ),
      );
    }
  }
}
