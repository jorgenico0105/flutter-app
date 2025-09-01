import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/common/themes/app_theme.dart';
import 'package:app_inventario/core/storage/user_preferences.dart';
import 'package:app_inventario/core/utils/toast_utils.dart';
import 'package:app_inventario/models/inventario_detail_model.dart';
import 'package:app_inventario/models/inventario_list_model.dart';
import 'package:app_inventario/modules/activos/cubits/cubits.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_list/inventario_list_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_create/inventario_create_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/delete-cubit/delete_inventario_cubit.dart';
import 'package:app_inventario/shared/widgets/agency_dropdown.dart';
import 'package:app_inventario/shared/widgets/new_inventario_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ListaInventariosScreen extends StatefulWidget {
  const ListaInventariosScreen({Key? key}) : super(key: key);

  @override
  State<ListaInventariosScreen> createState() => _ListaInventariosScreenState();
}

class _ListaInventariosScreenState extends State<ListaInventariosScreen> {
  final _usuario = UsuarioPreferences.getUsuario();
  String? _selectedAgenciaId;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _load();
    _initCredentials();
  }

  void _initCredentials() {
    final credenciales = InventarioFormModel(
      agencia: '',
      initiatedBy: _usuario.codigo,
    );
    context.read<InventarioCreateCubit>().setCredenciales(
      agencia: credenciales.agencia,
      initiatedBy: credenciales.initiatedBy,
    );
  }

  void _load() {
    context.read<InventarioListCubit>().getInventarios(_usuario.codigo);
  }

  Future<void> _refresh() async => _load();

  void _showDeleteConfirmDialog(InventarioListRes inventario) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar eliminación'),
          content: Text(
            '¿Estás seguro de que deseas eliminar el inventario de la agencia "${Environment.agenciasMap[inventario.agencia] ?? 'Sin agencia'}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            BlocBuilder<DeleteInventarioCubit, DeleteInventarioState>(
              builder: (context, state) {
                final isLoading = state is DeleteInventarioLoading;
                return TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          context
                              .read<DeleteInventarioCubit>()
                              .deleteInventario(inventario.id!);
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Eliminar',
                          style: TextStyle(color: Colors.red),
                        ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showNewInventarioModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => NewInventarioModal(usuario: _usuario),
    );
  }

  String _fmtDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final mon = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$day/$mon/$year';
  }

  void _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: colorSeed),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  bool _isInventarioInDateRange(InventarioListRes inventario) {
    if (_selectedDateRange == null || inventario.initiatedAt == null) {
      return true;
    }

    final inventarioDate = inventario.initiatedAt!;
    final startDate = _selectedDateRange!.start;
    final endDate = _selectedDateRange!.end.add(const Duration(days: 1));

    return inventarioDate.isAfter(
          startDate.subtract(const Duration(days: 1)),
        ) &&
        inventarioDate.isBefore(endDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Inventarios"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.read<ActivosListCubit>().reset();
            context.go('/home');
          },
        ),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<InventarioListCubit, InventarioListState>(
            listenWhen: (prev, curr) => prev.status != curr.status,
            listener: (context, state) {
              if (state.status == InventariosListStatus.failure) {
                CustomToast.showToast(
                  context: context,
                  texto: state.error ?? 'Error cargando inventarios',
                  tipo: TiposAlertas.error,
                );
              }
            },
          ),
          BlocListener<DeleteInventarioCubit, DeleteInventarioState>(
            listener: (context, state) {
              if (state is DeleteInventarioSuccess) {
                CustomToast.showToast(
                  context: context,
                  texto: state.message,
                  tipo: TiposAlertas.success,
                );
                _load(); // Recargar la lista
              } else if (state is DeleteInventarioFailure) {
                CustomToast.showToast(
                  context: context,
                  texto: state.error,
                  tipo: TiposAlertas.error,
                );
              }
            },
          ),
        ],
        child: BlocBuilder<InventarioListCubit, InventarioListState>(
          builder: (context, state) {
            if (state.status == InventariosListStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            final allInventarios = state.inventariosOrEmpty;

            // Apply agency filter
            List<InventarioListRes> filteredInventarios =
                _selectedAgenciaId == null
                ? allInventarios
                : allInventarios
                      .where(
                        (inventario) =>
                            inventario.agencia == _selectedAgenciaId,
                      )
                      .toList();

            // Apply date filter
            final inv = filteredInventarios
                .where((inventario) => _isInventarioInDateRange(inventario))
                .toList();

            if (inv.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AgencyDropdown(
                      initialAgenciaId: _selectedAgenciaId,
                      onChanged: (agencia) {
                        setState(() {
                          _selectedAgenciaId = agencia?.id;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Date Range Picker
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _showDateRangePicker,
                            icon: const Icon(Icons.date_range, size: 18),
                            label: Text(
                              _selectedDateRange != null
                                  ? '${_fmtDate(_selectedDateRange!.start)} - ${_fmtDate(_selectedDateRange!.end)}'
                                  : 'Filtrar por fecha',
                              style: const TextStyle(fontSize: 13),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colorSeed,
                              side: BorderSide(
                                color: colorSeed.withValues(alpha: 0.5),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                        if (_selectedDateRange != null)
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _selectedDateRange = null;
                              });
                            },
                            icon: const Icon(Icons.clear, size: 18),
                            tooltip: 'Limpiar filtro de fecha',
                            color: Colors.grey[600],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Clear filters row
                  if (_selectedAgenciaId != null || _selectedDateRange != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          if (_selectedAgenciaId != null)
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _selectedAgenciaId = null;
                                });
                              },
                              icon: const Icon(Icons.clear, size: 16),
                              label: const Text('Mostrar todas las agencias'),
                              style: TextButton.styleFrom(
                                foregroundColor: colorSeed,
                                textStyle: const TextStyle(fontSize: 12),
                              ),
                            ),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedAgenciaId = null;
                                _selectedDateRange = null;
                              });
                            },
                            icon: const Icon(Icons.clear_all, size: 16),
                            label: const Text('Limpiar todos los filtros'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.grey[600],
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),

                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 24,
                        ),
                        children: [
                          const SizedBox(height: 60),
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              _selectedAgenciaId != null ||
                                      _selectedDateRange != null
                                  ? 'No hay inventarios con los filtros aplicados'
                                  : 'No hay inventarios todavía',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AgencyDropdown(
                    initialAgenciaId: _selectedAgenciaId,
                    onChanged: (agencia) {
                      setState(() {
                        _selectedAgenciaId = agencia?.id;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 8),

                // Date Range Picker
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _showDateRangePicker,
                          icon: const Icon(Icons.date_range, size: 18),
                          label: Text(
                            _selectedDateRange != null
                                ? '${_fmtDate(_selectedDateRange!.start)} - ${_fmtDate(_selectedDateRange!.end)}'
                                : 'Filtrar por fecha',
                            style: const TextStyle(fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colorSeed,
                            side: BorderSide(
                              color: colorSeed.withValues(alpha: 0.5),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                      if (_selectedDateRange != null)
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _selectedDateRange = null;
                            });
                          },
                          icon: const Icon(Icons.clear, size: 18),
                          tooltip: 'Limpiar filtro de fecha',
                          color: Colors.grey[600],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Clear filters row
                if (_selectedAgenciaId != null || _selectedDateRange != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        if (_selectedAgenciaId != null)
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedAgenciaId = null;
                              });
                            },
                            icon: const Icon(Icons.clear, size: 16),
                            label: const Text('Mostrar todas las agencias'),
                            style: TextButton.styleFrom(
                              foregroundColor: colorSeed,
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                          ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedAgenciaId = null;
                              _selectedDateRange = null;
                            });
                          },
                          icon: const Icon(Icons.clear_all, size: 16),
                          label: const Text('Limpiar todos los filtros'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.grey[600],
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                      itemCount: inv.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final it = inv[i];
                        return _InventarioCard(
                          inventario: it,
                          agencia:
                              Environment.agenciasMap[it.agencia] ??
                              'Sin agencia',
                          estado: it.estado ?? 'Sin estado',
                          fecha: it.initiatedAt != null
                              ? _fmtDate(it.initiatedAt!)
                              : 'Sin fecha',
                          total: it.detalles?.length ?? 0,
                          onView: () => context.push('/inventario/${it.id}'),
                          onDelete: () => _showDeleteConfirmDialog(it),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewInventarioModal,
        backgroundColor: colorSeed,
        tooltip: 'Nuevo inventario',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _InventarioCard extends StatelessWidget {
  final InventarioListRes inventario;
  final String agencia;
  final String estado;
  final String fecha;
  final int total;
  final VoidCallback onView;
  final VoidCallback onDelete;

  const _InventarioCard({
    required this.inventario,
    required this.agencia,
    required this.estado,
    required this.fecha,
    required this.total,
    required this.onView,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isAbierto = estado.toUpperCase().startsWith('A');

    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onView,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      agencia,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _EstadoBadge(isAbierto: isAbierto),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Eliminar inventario',
                        icon: const Icon(Icons.delete_outline, size: 20),
                        padding: const EdgeInsets.all(2),
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        color: Colors.red.shade400,
                      ),
                      IconButton(
                        onPressed: onView,
                        tooltip: 'Ver detalles',
                        icon: const Icon(Icons.visibility, size: 20),
                        padding: const EdgeInsets.all(2),
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 3),

              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  _Meta(icon: Icons.event, label: 'Fecha', value: fecha),
                  _Meta(
                    icon: Icons.list_alt,
                    label: 'Inventariados',
                    value: '$total',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  final bool isAbierto;
  const _EstadoBadge({required this.isAbierto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isAbierto ? Colors.red : Colors.green,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isAbierto ? 'Abierto' : 'Cerrado',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Meta({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final labelColor = Colors.grey[700];
    final valueColor = Colors.grey[800];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: labelColor),
        const SizedBox(width: 4),
        Text(
          '$label: ',
          style: TextStyle(
            color: labelColor,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        Text(value, style: TextStyle(color: valueColor, fontSize: 12)),
      ],
    );
  }
}
