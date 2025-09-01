part of 'home_cubit.dart';

enum HomeStatus { init, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final String codAgencia;
  final String nameAgencia;
  final List<Categoria> categorias;

  const HomeState({
    this.status = HomeStatus.init,
    this.codAgencia = '',
    this.nameAgencia = '',
    this.categorias = const [],
  });

  HomeState copyWith({
    HomeStatus? status,
    String? codAgencia,
    String? nameAgencia,
    List<Categoria>? categorias,
  }) {
    return HomeState(
      status: status ?? this.status,
      codAgencia: codAgencia ?? this.codAgencia,
      nameAgencia: nameAgencia ?? this.nameAgencia,
      categorias: categorias ?? this.categorias,
    );
  }

  @override
  List<Object?> get props => [status, codAgencia, nameAgencia, categorias];
}

final class HomeInitial extends HomeState {}
