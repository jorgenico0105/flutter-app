part of 'categorias_cubit.dart';

enum CategoriasStatus { initial, loading, success, failure }

class CategoriasState extends Equatable {
  final CategoriasStatus status;
  final List<Categoria> categorias;
  final Map<String, int> activosCounts;
  final String? error;

  const CategoriasState({
    this.status = CategoriasStatus.initial,
    this.categorias = const [],
    this.activosCounts = const {},
    this.error,
  });

  CategoriasState copyWith({
    CategoriasStatus? status,
    List<Categoria>? categorias,
    Map<String, int>? activosCounts,
    String? error,
  }) {
    return CategoriasState(
      status: status ?? this.status,
      categorias: categorias ?? this.categorias,
      activosCounts: activosCounts ?? this.activosCounts,
      error: error ?? this.error,
    );
  }

  List<Categoria> get categoriasOrEmpty => categorias;

  @override
  List<Object?> get props => [
        status,
        categorias,
        activosCounts,
        error,
      ];
}