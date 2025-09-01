part of 'auth_cubit.dart';

enum AuthStatus { init, loading, success, error }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.init,
    this.message = '',
    this.credentialsModel,
    this.loginResponse,
    this.empresa = '',
    this.sessionKey = '', // clave de sesión (cambia en cada login)
  });

  final AuthStatus status;
  final String message;
  final CredencialesModel? credentialsModel;
  final LoginResponse? loginResponse;
  final String empresa;
  final String sessionKey;

  bool get isAuthenticated =>
      status == AuthStatus.success && loginResponse != null;

  AuthState copyWith({
    AuthStatus? status,
    String? message,
    CredencialesModel? credentialsModel,
    LoginResponse? loginResponse,
    String? empresa,
    String? sessionKey,
  }) {
    return AuthState(
      status: status ?? this.status,
      message: message ?? this.message,
      credentialsModel: credentialsModel ?? this.credentialsModel,
      loginResponse: loginResponse ?? this.loginResponse,
      empresa: empresa ?? this.empresa,
      sessionKey: sessionKey ?? this.sessionKey,
    );
  }

  @override
  List<Object?> get props => [
    status,
    message,
    credentialsModel,
    loginResponse,
    empresa,
    sessionKey,
  ];
}
