import 'package:app_inventario/modules/scanner/cubit/scanner_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _controller = MobileScannerController();
  bool _closing = false;
  Barcode? _barcode;

  void _handleBarcode(BarcodeCapture barcodes) {
    if (!mounted || _closing) return;
    final code = barcodes.barcodes.firstOrNull;
    _barcode = code;
    final raw = code?.rawValue ?? '';
    if (raw.isEmpty) return;
    context.read<ScannerCubit>().onDetect(raw);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _closeWithResult([String? id]) async {
    if (_closing) return;
    _closing = true;
    await _controller.stop();
    if (!mounted) return;
    context.read<ScannerCubit>().clear();
    Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    const double boxSize = 300;

    return BlocListener<ScannerCubit, ScannerState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) async {
        if (state.status == ScannerStatus.success && state.data.isNotEmpty) {
          await _closeWithResult(state.data);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Escáner'),
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: () => _closeWithResult(),
            icon: const Icon(Icons.arrow_back_ios),
          ),
        ),
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: boxSize,
                  height: boxSize,
                  child: MobileScanner(
                    controller: _controller,
                    onDetect: _handleBarcode,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: Center(
                child: Container(
                  width: boxSize,
                  height: boxSize,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 90,
                color: const Color.fromRGBO(0, 0, 0, 0.4),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _barcode?.displayValue ??
                      'Apunta el código dentro del recuadro',
                  style: const TextStyle(color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
