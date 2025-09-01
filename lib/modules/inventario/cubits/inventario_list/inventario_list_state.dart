part of 'inventario_list_cubit.dart';

enum InventariosListStatus { initial, loading, loadingMore, success, failure }

class InventarioListState extends Equatable {
  final InventariosListStatus status;
  final List<InventarioListRes> inventarios;
  final bool hasReachedMax;
  final String? selectedUser;
  final String? searchQuery;
  final String? error;

  const InventarioListState({
    this.status = InventariosListStatus.initial,
    this.inventarios = const [],
    this.hasReachedMax = false,
    this.selectedUser,
    this.searchQuery,
    this.error,
  });

  List<InventarioListRes> get inventariosOrEmpty => inventarios;

  List<InventarioListRes> get filteredInventarios {
    if (searchQuery == null || searchQuery!.isEmpty) {
      return inventarios;
    }
    
    return inventarios.where((inventario) {
      final query = searchQuery!.toLowerCase();
      final matchesId = inventario.id?.toLowerCase().contains(query) ?? false;
      final matchesAgencia = inventario.agencia?.toLowerCase().contains(query) ?? false;
      final matchesInitiatedBy = inventario.initiatedBy?.toLowerCase().contains(query) ?? false;
      
      return matchesId || matchesAgencia || matchesInitiatedBy;
    }).toList();
  }

  InventarioListState copyWith({
    InventariosListStatus? status,
    List<InventarioListRes>? inventarios,
    bool? hasReachedMax,
    String? selectedUser,
    Object? searchQuery = _unset,
    Object? error = _unset,
  }) {
    return InventarioListState(
      status: status ?? this.status,
      inventarios: inventarios ?? this.inventarios,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      selectedUser: selectedUser ?? this.selectedUser,
      searchQuery: identical(searchQuery, _unset) 
          ? this.searchQuery 
          : searchQuery as String?,
      error: identical(error, _unset) 
          ? this.error 
          : error as String?,
    );
  }

  @override
  List<Object?> get props => [
        status,
        inventarios,
        hasReachedMax,
        selectedUser,
        searchQuery,
        error,
      ];
}

const _unset = Object();