import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/common/themes/app_theme.dart';
import 'package:app_inventario/core/utils/toast_utils.dart';
import 'package:app_inventario/models/auth_models.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_create/inventario_create_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class NewInventarioModal extends StatefulWidget {
  final Usuario usuario;

  const NewInventarioModal({super.key, required this.usuario});

  @override
  State<NewInventarioModal> createState() => _NewInventarioModalState();
}

class _NewInventarioModalState extends State<NewInventarioModal> {
  String? _selectedAgencia;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InventarioCreateCubit, InventarioCreateState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == InitInvStatus.success) {
          CustomToast.showToast(
            context: context,
            texto: 'Inventario iniciado exitosamente',
            tipo: TiposAlertas.success,
          );
          context.push('/nuevo', extra: state.postInvResponse);
        }
      },
      builder: (context, state) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Nuevo Inventario',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Selecciona la agencia para iniciar un nuevo inventario',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 30),

              Text(
                'Agencia',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedAgencia,
                    hint: const Text('Selecciona una agencia'),
                    isExpanded: true,
                    items: Environment.agenciasMap.entries.map((entry) {
                      return DropdownMenuItem<String>(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedAgencia = value;
                      });
                      if (value != null) {
                        context.read<InventarioCreateCubit>().setCredenciales(
                          agencia: value,
                          initiatedBy: widget.usuario.codigo,
                        );
                      }
                    },
                  ),
                ),
              ),

              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed:
                      _selectedAgencia != null &&
                          state.status != InitInvStatus.loading
                      ? () => context.read<InventarioCreateCubit>().iniciarInv()
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorSeed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: state.status == InitInvStatus.loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'INICIAR',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
