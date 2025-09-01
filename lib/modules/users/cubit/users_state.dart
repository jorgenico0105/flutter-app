import 'package:equatable/equatable.dart';
import 'package:app_inventario/models/users_model.dart';

enum UsersStatus { initial, loading, success, failure }

class UsersState extends Equatable {
  const UsersState({
    this.status = UsersStatus.initial,
    this.users = const <UsuariosResponse>[],
    this.error,
  });

  final UsersStatus status;
  final List<UsuariosResponse> users;
  final String? error;

  UsersState copyWith({
    UsersStatus? status,
    List<UsuariosResponse>? users,
    String? error,
  }) {
    return UsersState(
      status: status ?? this.status,
      users: users ?? this.users,
      error: error ?? this.error,
    );
  }

  List<UsuariosResponse> get usersOrEmpty => users;

  @override
  List<Object?> get props => [status, users, error];
}