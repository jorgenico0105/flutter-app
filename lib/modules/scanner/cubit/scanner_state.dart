part of 'scanner_cubit.dart';

enum ScannerStatus { loading, success, init }

class ScannerState extends Equatable {
  final ScannerStatus status;
  final String data;

  const ScannerState({this.status = ScannerStatus.init, this.data = ''});

  ScannerState copyWith({String? data, ScannerStatus? status}) {
    return ScannerState(data: data ?? this.data, status: status ?? this.status);
  }

  @override
  List<Object> get props => [status, data];
}

final class ScannerInitial extends ScannerState {}
