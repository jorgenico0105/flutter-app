import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/core/utils/funtions_utils.dart';
import 'package:app_inventario/models/inventario_detail_model.dart';
import 'package:app_inventario/models/post_invt_model.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_detail/inventario_detail_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_finalize/inventario_finalize_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class InventarioDetailScreen extends StatefulWidget {
  final String id;
  const InventarioDetailScreen({super.key, required this.id});

  @override
  State<InventarioDetailScreen> createState() => _InventarioDetailScreenState();
}

class _InventarioDetailScreenState extends State<InventarioDetailScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant InventarioDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _load();
  }

  void _load() {
    context.read<InventarioDetailCubit>().getOneInventario(widget.id);
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _generateReport() async {
    final inventario = context
        .read<InventarioDetailCubit>()
        .state
        .inventarioDetail;
    if (inventario != null) {
      context.read<InventarioFinalizeCubit>().getReporte(inventario.invId);
    }
  }

  Future<void> _continueInventory() async {
    final inventario = context
        .read<InventarioDetailCubit>()
        .state
        .inventarioDetail;
    if (inventario != null) {
      final continueInv = PostInvResponse(
        msg: "Continuando inventario",
        data: Data(
          id: inventario.invId,
          agencia: inventario.invAgencia,
          estado: "A",
          initiatedBy: inventario.invInitiatedBy,
          finishedAt: null,
        ),
      );

      final inventariadosIds = inventario.activos
          .map((activo) => activo.aId)
          .toSet();

      if (context.mounted) {
        context.push(
          '/continuar-inventario',
          extra: {
            'inventario': continueInv,
            'inventariadosIds': inventariadosIds,
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Inventario'),
        actions: [
          IconButton(
            onPressed: _generateReport,
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Generar reporte PDF',
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<InventarioFinalizeCubit, InventarioFinalizeState>(
            listenWhen: (p, c) => p.reportStatus != c.reportStatus,
            listener: (context, state) {
              switch (state.reportStatus) {
                case ReportStatus.loading:
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Generando reporte...'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                  break;
                case ReportStatus.success:
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reporte generado exitosamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  break;
                case ReportStatus.failure:
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.error ?? 'Error generando reporte'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  break;
                default:
                  break;
              }
            },
          ),
        ],
        child: BlocBuilder<InventarioDetailCubit, InventarioDetailState>(
          builder: (context, state) {
            if (state.status == InventarioDetailStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == InventarioDetailStatus.failure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.error ?? 'Error obteniendo los datos',
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _load,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              );
            }

            final inventario = state.inventarioDetail;
            if (inventario == null) {
              return const Center(child: Text('Sin datos del inventario'));
            }

            final isAbierto = inventario.invEstado.toUpperCase().startsWith(
              'A',
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  Environment.agenciasMap[inventario
                                          .invAgencia] ??
                                      'Agencia ${inventario.invAgencia}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isAbierto ? Colors.red : Colors.green,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  isAbierto ? 'Abierto' : 'Cerrado',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow('ID Inventario', inventario.invId),
                          _buildInfoRow(
                            'Iniciado por',
                            inventario.invInitiatedBy,
                          ),
                          _buildInfoRow(
                            'Fecha de inicio',
                            _formatDate(inventario.invInitiatedAt),
                          ),
                          _buildInfoRow(
                            'Activos inventariados',
                            '${inventario.activos.length}',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (isAbierto)
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.play_arrow,
                              size: 48,
                              color: Colors.green,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Inventario en progreso',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Puedes continuar inventariando activos',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _continueInventory,
                              icon: const Icon(Icons.inventory),
                              label: const Text('Continuar Inventario'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 45),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (isAbierto) const SizedBox(height: 16),

                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.1),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.inventory_2_outlined),
                              const SizedBox(width: 8),
                              Text(
                                'Activos Inventariados (${inventario.activos.length})',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (inventario.activos.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 8),
                                Text('No hay activos en este inventario'),
                              ],
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(16),
                            itemCount: inventario.activos.length,
                            itemBuilder: (context, index) {
                              final activo = inventario.activos[index];
                              return _ActivoCard(
                                activo: activo,
                                onTap: () =>
                                    context.push('/activo/${activo.aId}'),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'N/A',
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivoCard extends StatelessWidget {
  final Activo activo;
  final VoidCallback onTap;

  const _ActivoCard({required this.activo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasComment = activo.ivdComment.isNotEmpty;
    final estadoChanged = activo.ivdChangeState == 1;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ExpansionTile(
        leading: const Icon(Icons.inventory_2_outlined),
        title: Text(
          activo.aName,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'Código: ${activo.aCodContabilidad}',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onTap,
              icon: const Icon(Icons.visibility),
              tooltip: 'Ver detalles del activo',
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Custodio', activo.aUserCustodio),
                _buildDetailRow('Cantidad', activo.aCantidad),
                Row(
                  children: [
                    const Text(
                      'Estado Físico: ',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: HelperFunts.getEstadoFisicoColor(
                          activo.aEstadoUso,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        activo.aEstadoUso == 'E' ? 'Excelente' : 'Regular',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasComment) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.orange.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.comment_outlined,
                              size: 16,
                              color: Colors.orange[700],
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Comentario:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange[700],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activo.ivdComment,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.orange[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (estadoChanged) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.red.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_outlined,
                          size: 16,
                          color: Colors.red[700],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Estado del activo fue modificado durante el inventario',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
