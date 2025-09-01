part of 'inventario_finalize_cubit.dart';

enum FinInventarioStatus { initial, loading, success, failure }
enum ReportStatus { initial, loading, success, failure }

class InventarioFinalizeState extends Equatable {
  final FinInventarioStatus finalizeStatus;
  final ReportStatus reportStatus;
  final FinInventarioResponse? finInvResponse;
  final int? inventarioId;
  final dynamic reportId;
  final String? error;

  const InventarioFinalizeState({
    this.finalizeStatus = FinInventarioStatus.initial,
    this.reportStatus = ReportStatus.initial,
    this.finInvResponse,
    this.inventarioId,
    this.reportId,
    this.error,
  });

  InventarioFinalizeState copyWith({
    FinInventarioStatus? finalizeStatus,
    ReportStatus? reportStatus,
    FinInventarioResponse? finInvResponse,
    int? inventarioId,
    dynamic reportId,
    Object? error = _unset,
  }) {
    return InventarioFinalizeState(
      finalizeStatus: finalizeStatus ?? this.finalizeStatus,
      reportStatus: reportStatus ?? this.reportStatus,
      finInvResponse: finInvResponse ?? this.finInvResponse,
      inventarioId: inventarioId ?? this.inventarioId,
      reportId: reportId ?? this.reportId,
      error: identical(error, _unset) 
          ? this.error 
          : error as String?,
    );
  }

  @override
  List<Object?> get props => [
        finalizeStatus,
        reportStatus,
        finInvResponse,
        inventarioId,
        reportId,
        error,
      ];
}

const _unset = Object();