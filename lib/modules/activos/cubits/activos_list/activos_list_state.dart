part of 'activos_list_cubit.dart';

enum ActivosListStatus { initial, loading, success, failure, loadingMore }

class ActivosListState extends Equatable {
  final ActivosListStatus status;
  final List<ActivosListResponse> activos;
  final String? selectedAgencia;
  final String? searchQuery;
  final bool hasReachedMax;
  final String? error;

  const ActivosListState({
    this.status = ActivosListStatus.initial,
    this.activos = const [],
    this.selectedAgencia,
    this.searchQuery,
    this.hasReachedMax = false,
    this.error,
  });

  ActivosListState copyWith({
    ActivosListStatus? status,
    List<ActivosListResponse>? activos,
    String? selectedAgencia,
    String? searchQuery,
    bool? hasReachedMax,
    String? error,
  }) {
    return ActivosListState(
      status: status ?? this.status,
      activos: activos ?? this.activos,
      selectedAgencia: selectedAgencia ?? this.selectedAgencia,
      searchQuery: searchQuery ?? this.searchQuery,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      error: error ?? this.error,
    );
  }

  List<ActivosListResponse> get filteredActivos {
    if (searchQuery == null || searchQuery!.isEmpty) {
      return activos;
    }
    
    return activos.where((activo) {
      final query = searchQuery!.toLowerCase();
      return (activo.name?.toLowerCase().contains(query) ?? false) ||
             (activo.codContabilidad?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  @override
  List<Object?> get props => [
        status,
        activos,
        selectedAgencia,
        searchQuery,
        hasReachedMax,
        error,
      ];
}