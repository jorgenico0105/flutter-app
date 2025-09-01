// scanner_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'scanner_state.dart';

class ScannerCubit extends Cubit<ScannerState> {
  ScannerCubit() : super(ScannerInitial());

  void start() => emit(state.copyWith(status: ScannerStatus.init));

  void onDetect(String raw) {
    final id = extractId(raw);
    if (id == null) {
      return;
    }
    emit(ScannerState(status: ScannerStatus.success, data: id));
  }

  void clear() => emit(ScannerState(status: ScannerStatus.init, data: ''));

  void resetAll() => emit(ScannerInitial());
}

String? extractId(String raw) {
  final s = raw.trim();
  final m = RegExp(r'\d+').firstMatch(s)?.group(0);
  if (m != null && m.isNotEmpty) return m;
  return null;
}
