import 'package:app_inventario/common/themes/app_theme.dart';
import 'package:app_inventario/core/utils/toast_utils.dart';
import 'package:app_inventario/models/activo_model.dart';
import 'package:app_inventario/models/activos_list_model.dart';
import 'package:app_inventario/models/post_invt_model.dart';
import 'package:app_inventario/modules/activos/cubits/activo_update/activo_update_cubit.dart';
import 'package:app_inventario/modules/activos/cubits/activos_list/activos_list_cubit.dart';
import 'package:app_inventario/modules/activos/services/activos_service.dart';
import 'package:app_inventario/modules/inventario/cubits/activo_inventariar/activo_inventariar_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_finalize/inventario_finalize_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_list/inventario_list_cubit.dart';
import 'package:app_inventario/modules/users/cubit/users_cubit.dart';
import 'package:app_inventario/modules/users/cubit/users_state.dart';
import 'package:app_inventario/models/users_model.dart';
import 'package:app_inventario/core/storage/user_preferences.dart';
import 'package:app_inventario/shared/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TomaInvScreen extends StatefulWidget {
  final PostInvResponse inventario;
  final Set<String>? inventariadosIds;

  const TomaInvScreen({
    super.key,
    required this.inventario,
    this.inventariadosIds,
  });

  @override
  State<TomaInvScreen> createState() => _TomaInvScreenState();
}

class _TomaInvScreenState extends State<TomaInvScreen> {
  final Set<String> _inventariadosIds = <String>{};
  final TextEditingController _commentController = TextEditingController();
  bool _changeState = false;
  final bool _isLostActivo = false;
  EstadoFisico? _stateF;
  EstadoActivo? _estadoActivo;
  UsuariosResponse? _selectedUser;
  bool _isProcessing = false;
  final _activosService = ActivosService();

  List<EstadoFisico> estadoFisico = [
    EstadoFisico(e: 'R', t: 'Regular'),
    EstadoFisico(e: 'E', t: 'Excelente'),
  ];

  List<EstadoActivo> estadosActivo = [
    EstadoActivo(codigo: 'A', nombre: 'Activo'),
    EstadoActivo(codigo: 'I', nombre: 'Inactivo'),
  ];

  ActivoUpdateCubit get cubit => context.read<ActivoUpdateCubit>();
  @override
  void initState() {
    super.initState();
    if (widget.inventariadosIds != null) {
      _inventariadosIds.addAll(widget.inventariadosIds!);
    }
    _load();
    _loadUsers();
  }

  void _loadUsers() {
    final idAgencia = widget.inventario.data.agencia;
    context.read<UsersCubit>().getUsuarios(idAgencia);
  }

  void _load() {
    final idAgencia = widget.inventario.data.agencia;
    context.read<ActivosListCubit>().getAllActivos(idAgencia);
  }

  Future<void> _saveInvActivoModal(
    ActivosListResponse activo,
    String qrId,
  ) async {
    _commentController.clear();
    _changeState = false;
    _stateF = null;
    _estadoActivo = null;
    _selectedUser = null;

    if (mounted) {
      context.read<ActivoInventariarCubit>().reset();
    }
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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

                  const Text(
                    'Inventariar Activo',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  CustomTextFormField(
                    controller: _commentController,
                    label: 'Comentarios (opcional)',
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Icon(
                        Icons.build_outlined,
                        color: _changeState ? colorSeed : Colors.grey[600],
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Cambiar Estado Físico',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                      Switch(
                        value: _changeState,
                        onChanged: (value) {
                          setModalState(() {
                            _changeState = value;
                          });
                        },
                        activeColor: colorSeed,
                      ),
                      Center(),
                    ],
                  ),
                  const SizedBox(height: 30),
                  if (_changeState)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Editar activo:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),

                          const Text(
                            'Custodio:',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          BlocBuilder<UsersCubit, UsersState>(
                            builder: (context, userState) {
                              return DropdownButtonFormField<UsuariosResponse>(
                                hint: const Text('Seleccionar usuario'),
                                value: _selectedUser,
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: Colors.grey[400]!,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: Colors.grey[400]!,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: colorSeed,
                                      width: 2,
                                    ),
                                  ),
                                  fillColor: Colors.white,
                                  filled: true,
                                ),
                                items: userState.status == UsersStatus.success
                                    ? userState.users
                                          .map(
                                            (
                                              user,
                                            ) => DropdownMenuItem<UsuariosResponse>(
                                              value: user,
                                              child: Text(
                                                '${user.eNombre1 ?? ''} ${user.eApellido1 ?? ''}'
                                                        .trim()
                                                        .isEmpty
                                                    ? user.eCodigo ??
                                                          'Sin nombre'
                                                    : '${user.eNombre1 ?? ''} ${user.eApellido1 ?? ''}'
                                                          .trim(),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                          .toList()
                                    : <DropdownMenuItem<UsuariosResponse>>[],
                                onChanged: (user) {
                                  setModalState(() {
                                    _selectedUser = user;
                                  });
                                  if (mounted) {
                                    setState(() {
                                      _selectedUser = user;
                                      cubit.setUpdateInfo(custodio: user?.eId);
                                    });
                                  }
                                },
                              );
                            },
                          ),

                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Estado:',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    DropdownButtonFormField<EstadoActivo>(
                                      hint: const Text('A/I'),
                                      value: _estadoActivo,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 8,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey[400]!,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey[400]!,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: BorderSide(
                                            color: colorSeed,
                                            width: 2,
                                          ),
                                        ),
                                        fillColor: Colors.white,
                                        filled: true,
                                      ),
                                      items: estadosActivo
                                          .map(
                                            (e) =>
                                                DropdownMenuItem<EstadoActivo>(
                                                  value: e,
                                                  child: Text(
                                                    e.nombre,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                          )
                                          .toList(),
                                      onChanged: (e) {
                                        setModalState(() {
                                          _estadoActivo = e;
                                        });
                                        if (mounted) {
                                          setState(() {
                                            _estadoActivo = e;
                                          });
                                          cubit.setUpdateInfo(
                                            estado: e?.codigo,
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Estado Físico:',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    DropdownButtonFormField<EstadoFisico>(
                                      hint: const Text('R/E'),
                                      value: _stateF,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 8,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey[400]!,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey[400]!,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: BorderSide(
                                            color: colorSeed,
                                            width: 2,
                                          ),
                                        ),
                                        fillColor: Colors.white,
                                        filled: true,
                                      ),
                                      items: estadoFisico
                                          .map(
                                            (e) =>
                                                DropdownMenuItem<EstadoFisico>(
                                                  value: e,
                                                  child: Text(
                                                    e.t,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                          )
                                          .toList(),
                                      onChanged: (e) {
                                        setModalState(() {
                                          _stateF = e;
                                        });
                                        if (mounted) {
                                          setState(() {
                                            _stateF = e;
                                          });
                                        }
                                        cubit.setUpdateInfo(estadoUso: e?.e);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child:
                            BlocConsumer<
                              ActivoInventariarCubit,
                              ActivoInventariarState
                            >(
                              listener: (context, state) {
                                if (state.status ==
                                    ActivoInventariarStatus.success) {
                                  Future.delayed(
                                    const Duration(milliseconds: 100),
                                    () {
                                      if (context.mounted) {
                                        Navigator.of(context).pop(true);
                                      }
                                    },
                                  );
                                } else if (state.status ==
                                    ActivoInventariarStatus.failure) {
                                  if (context.mounted) {
                                    CustomToast.showToast(
                                      context: context,
                                      texto: 'Error al inventariar activo',
                                      tipo: TiposAlertas.error,
                                    );
                                  }
                                }
                              },
                              builder: (context, state) {
                                final isLoading =
                                    state.status ==
                                    ActivoInventariarStatus.loading;

                                return ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                          final inventarioId =
                                              int.tryParse(
                                                widget.inventario.data.id,
                                              ) ??
                                              0;
                                          final activoId =
                                              int.tryParse(activo.id ?? '0') ??
                                              0;

                                          if (cubit.state.updateForm != null) {
                                            cubit.saveActivoChanges(
                                              activoId,
                                              cubit.state.updateForm!,
                                            );
                                            cubit.reset();
                                          }
                                          context
                                              .read<ActivoInventariarCubit>()
                                              .setActivoInventarioForm(
                                                idInv: inventarioId,
                                                idActivo: activoId,
                                                isLost: _isLostActivo,
                                                comment: _commentController.text
                                                    .trim(),
                                                changeState: _changeState,
                                                qrId: 'qrId',
                                              );
                                          context
                                              .read<ActivoInventariarCubit>()
                                              .inventariarActivo();
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorSeed,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('Inventariar'),
                                );
                              },
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        _inventariadosIds.add(activo.id!);
      });

      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          CustomToast.showToast(
            context: context,
            texto: 'Activo inventariado correctamente',
            tipo: TiposAlertas.success,
          );
        }
      });
    }
  }

  Future<void> _scanAndCompare(ActivosListResponse activo) async {
    try {
      if (_isProcessing || !mounted) return;

      setState(() {
        _isProcessing = true;
      });

      final scannedId = await context.push<String>('/scanner');

      if (!mounted) return;

      if (scannedId != null && scannedId.isNotEmpty) {
        if (scannedId == activo.id && activo.id != null) {
          await Future.delayed(const Duration(milliseconds: 100));
          if (mounted) {
            await _saveInvActivoModal(activo, scannedId);
          }
        } else {
          if (mounted) {
            await _showIncorrectQrInfo(scannedId);
          }
        }
      }
    } catch (e) {
      debugPrint('Scanner error: $e');
      if (mounted) {
        CustomToast.showToast(
          context: context,
          texto: 'Error al escanear QR',
          tipo: TiposAlertas.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActivosListCubit, ActivosListState>(
      listener: (context, state) {},
      builder: (context, state) {
        final totalActivos = state.activos.length;
        final inventariadosCount = _inventariadosIds.length;
        final progress = totalActivos > 0
            ? inventariadosCount / totalActivos
            : 0.0;

        return Scaffold(
          appBar: AppBar(
            title: Text('Inventario ${widget.inventario.data.id}'),
            backgroundColor: colorSeed,
            foregroundColor: Colors.white,
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Progreso del Inventario',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '$inventariadosCount / $totalActivos',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: colorSeed,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(colorSeed),
                          minHeight: 8,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(progress * 100).toStringAsFixed(1)}% completado',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (state.status == ActivosListStatus.loading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),

              if (state.status == ActivosListStatus.failure)
                Expanded(
                  child: Center(
                    child: Card(
                      color: Colors.red[50],
                      margin: const EdgeInsets.all(16.0),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              state.error ?? 'Error cargando activos',
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              if (state.status == ActivosListStatus.success)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final nonInventariedActivos = state.activos
                          .where(
                            (activo) => !_inventariadosIds.contains(activo.id),
                          )
                          .toList();

                      return nonInventariedActivos.isEmpty
                          ? const Center(
                              child: Text(
                                'Todos los activos han sido inventariados',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              itemCount: nonInventariedActivos.length,
                              itemBuilder: (context, index) {
                                final activo = nonInventariedActivos[index];

                                return Dismissible(
                                  key: Key('activo_${activo.id}'),
                                  direction: DismissDirection.endToStart,
                                  confirmDismiss: (direction) async {
                                    if (direction ==
                                        DismissDirection.endToStart) {
                                      await _handleNovedadAction(activo);
                                    }
                                    return false;
                                  },
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    margin: const EdgeInsets.only(bottom: 12.0),
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.warning_rounded,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Novedad',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  child: Card(
                                    margin: const EdgeInsets.only(bottom: 12.0),
                                    elevation: 2,
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(
                                        16.0,
                                      ),
                                      leading: Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                            width: 1,
                                          ),
                                        ),
                                        // child: ClipRRect(
                                        //   borderRadius: BorderRadius.circular(7),
                                        //   child:
                                        //       activo.urlImg != null &&
                                        //           activo.urlImg!.isNotEmpty
                                        //       ? Image.network(
                                        //           urlImg,
                                        //           fit: BoxFit.cover,
                                        //           loadingBuilder: (context, child, loadingProgress) {
                                        //             if (loadingProgress == null) {
                                        //               return child;
                                        //             }
                                        //             return Container(
                                        //               color: Colors.grey[100],
                                        //               child: Center(
                                        //                 child: SizedBox(
                                        //                   width: 20,
                                        //                   height: 20,
                                        //                   child: CircularProgressIndicator(
                                        //                     strokeWidth: 2,
                                        //                     value:
                                        //                         loadingProgress
                                        //                                 .expectedTotalBytes !=
                                        //                             null
                                        //                         ? loadingProgress
                                        //                                   .cumulativeBytesLoaded /
                                        //                               loadingProgress
                                        //                                   .expectedTotalBytes!
                                        //                         : null,
                                        //                   ),
                                        //                 ),
                                        //               ),
                                        //             );
                                        //           },
                                        //         )
                                        //       : Container(
                                        //           color: Colors.grey[100],
                                        //           child: Icon(
                                        //             Icons.inventory_2_outlined,
                                        //             color: Colors.grey[400],
                                        //             size: 24,
                                        //           ),
                                        //         ),
                                        // ),
                                      ),
                                      title: Text(
                                        activo.name ?? 'Sin nombre',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: 4),
                                          Text(
                                            'Código: ${activo.codContabilidad ?? 'N/A'}',
                                          ),
                                          Text(
                                            'Estado: ${activo.estado?.name ?? 'N/A'}',
                                          ),
                                        ],
                                      ),
                                      trailing: IconButton(
                                        onPressed: _isProcessing
                                            ? null
                                            : () => _scanAndCompare(activo),
                                        icon: Icon(
                                          Icons.qr_code_scanner,
                                          color: _isProcessing
                                              ? Colors.grey
                                              : colorSeed,
                                          size: 28,
                                        ),
                                        tooltip: _isProcessing
                                            ? 'Procesando...'
                                            : 'Escanear QR',
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                    },
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child:
                      BlocConsumer<
                        InventarioFinalizeCubit,
                        InventarioFinalizeState
                      >(
                        listener: (context, finalizeState) {
                          if (finalizeState.finalizeStatus ==
                              FinInventarioStatus.success) {
                            CustomToast.showToast(
                              context: context,
                              texto: 'Inventario finalizado correctamente',
                              tipo: TiposAlertas.success,
                            );

                            final usuario = UsuarioPreferences.getUsuario();
                            context.read<InventarioListCubit>().getInventarios(
                              usuario.codigo,
                            );
                            context.go('/inventarios');
                          } else if (finalizeState.finalizeStatus ==
                              FinInventarioStatus.failure) {
                            CustomToast.showToast(
                              context: context,
                              texto:
                                  finalizeState.error ??
                                  'Error al finalizar inventario',
                              tipo: TiposAlertas.error,
                            );
                          }
                        },
                        builder: (context, finalizeState) {
                          final isLoading =
                              finalizeState.finalizeStatus ==
                              FinInventarioStatus.loading;

                          return ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    final inventarioId =
                                        int.tryParse(
                                          widget.inventario.data.id,
                                        ) ??
                                        0;
                                    if (inventarioId > 0) {
                                      context
                                          .read<InventarioFinalizeCubit>()
                                          .finalizarInventario(inventarioId);
                                    } else {
                                      CustomToast.showToast(
                                        context: context,
                                        texto: 'ID de inventario inválido',
                                        tipo: TiposAlertas.error,
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorSeed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Finalizar',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          );
                        },
                      ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showIncorrectQrInfo(String scannedId) async {
    try {
      final response = await _activosService.getActivoByQrId(scannedId);

      if (!mounted) return;

      if (response.success && response.data != null) {
        final activo = response.data as ActivoResponse;
        CustomToast.showToast(
          context: context,
          texto:
              'QR incorrecto. Este código pertenece a:\n"${activo.name ?? 'Sin nombre'}" - Código: ${activo.codContabilidad ?? 'N/A'}',
          tipo: TiposAlertas.error,
        );
      } else {
        CustomToast.showToast(
          context: context,
          texto: 'El código QR no corresponde a este activo',
          tipo: TiposAlertas.error,
        );
      }
    } catch (e) {
      if (!mounted) return;
      CustomToast.showToast(
        context: context,
        texto: 'El código QR no corresponde a este activo',
        tipo: TiposAlertas.error,
      );
    }
  }

  Future<void> _handleNovedadAction(ActivosListResponse activo) async {
    if (!mounted) return;

    try {
      final updateCubit = context.read<ActivoUpdateCubit>();
      updateCubit.setUpdateInfo(estado: "P");
      await updateCubit.saveActivoChanges(
        int.parse(activo.id!),
        updateCubit.state.updateForm!,
      );
      updateCubit.reset();
      if (!mounted) return;

      final inventarioId = int.parse(widget.inventario.data.id);
      final activoId = int.parse(activo.id!);

      context.read<ActivoInventariarCubit>().setActivoInventarioForm(
        idInv: inventarioId,
        idActivo: activoId,
        isLost: true,
        comment: 'Activo marcado como novedad/perdido',
        changeState: true,
        qrId: activo.id,
      );

      if (!mounted) return;
      await context.read<ActivoInventariarCubit>().inventariarActivo();

      setState(() {
        _inventariadosIds.add(activo.id!);
      });

      if (mounted) {
        CustomToast.showToast(
          context: context,
          texto: 'Activo marcado como perdido: ${activo.name ?? 'Sin nombre'}',
          tipo: TiposAlertas.warning,
        );
      }
    } catch (e) {
      if (mounted) {
        CustomToast.showToast(
          context: context,
          texto: 'Error al procesar novedad: ${e.toString()}',
          tipo: TiposAlertas.error,
        );
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}
