import 'dart:developer';
import 'dart:io';

import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/core/utils/funtions_utils.dart';
import 'package:app_inventario/modules/activos/cubits/activo_detail/activo_detail_cubit.dart';
import 'package:app_inventario/modules/activos/cubits/activo_update/activo_update_cubit.dart';
import 'package:app_inventario/shared/widgets/dropable_card.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ActivoDetailScreen extends StatefulWidget {
  final String id;
  const ActivoDetailScreen({super.key, required this.id});

  @override
  State<ActivoDetailScreen> createState() => _ActivoDetailScreenState();
}

class _ActivoDetailScreenState extends State<ActivoDetailScreen> {
  int? _id;
  String imagePath = '';
  bool hasChanged = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  _saveChanges() async {
    if (_id == null) return;

    final updateCubit = context.read<ActivoUpdateCubit>();
    final form = updateCubit.state.updateForm;

    if (form == null || form.urlImg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay cambios de imagen para guardar')),
      );
      return;
    }
    log(form.toString());
    await updateCubit.saveActivoChanges(_id!, form);
  }

  @override
  void didUpdateWidget(covariant ActivoDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _load();
  }

  void _load() {
    _id = int.tryParse(widget.id);
    if (_id != null) context.read<ActivoDetailCubit>().getDetailActivo(_id!);
  }

  void _takePicture() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    if (!mounted) return;
    final path = await context.push<String>('/camara', extra: cameras.first);

    if (path != null && mounted) {
      setState(() {
        hasChanged = true;
        imagePath = path;
      });

      if (mounted) {
        final updateCubit = context.read<ActivoUpdateCubit>();
        await updateCubit.uploadImg(imagePath);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de activo'),
        actions: [
          BlocBuilder<ActivoUpdateCubit, ActivoUpdateState>(
            buildWhen: (p, c) => p.status != c.status,
            builder: (context, state) {
              final isSaving = state.status == ActivoUpdateStatus.saving;
              final isUploading = state.status == ActivoUpdateStatus.uploading;

              final isProcessing = isSaving || isUploading;

              return IconButton(
                onPressed: (hasChanged && !isProcessing) ? _saveChanges : null,
                icon: isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
              );
            },
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<ActivoUpdateCubit, ActivoUpdateState>(
            listenWhen: (p, c) => p.status != c.status,
            listener: (context, state) {
              switch (state.status) {
                case ActivoUpdateStatus.saved:
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cambios guardados correctamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  setState(() {
                    hasChanged = false;
                    imagePath = '';
                  });
                  break;
                case ActivoUpdateStatus.saveError:
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.error ?? 'Error guardando cambios'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  break;
                case ActivoUpdateStatus.uploaded:
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Imagen subida correctamente'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                  break;
                default:
                  break;
              }
            },
          ),
        ],
        child: BlocBuilder<ActivoDetailCubit, ActivoDetailState>(
          buildWhen: (p, c) => p.status != c.status || p.activo != c.activo,
          builder: (context, state) {
            if (state.status == ActivoDetailStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == ActivoDetailStatus.failure) {
              return Center(child: Text(state.error ?? 'Error obteniendo la data'));
            }
            final a = state.activo;
            if (a == null) {
              return const Center(child: Text('Sin datos del activo'));
            }
          final String urlImg =
              '${Environment.imgsApiUrl}/${a.urlImg.toString()}';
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
                        Text(
                          a.name ?? 'Sin nombre',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow('Código Contabilidad', a.codContabilidad),
                        _buildInfoRowWithColor(
                          'Estado',
                          a.estado == "A" ? 'Activo' : 'Inactivo',
                          HelperFunts.getEstadoColor(a.estado),
                        ),
                        _buildInfoRow('Costo', "${a.costo} \$ "),
                        _buildInfoRow(
                          'Custodio',
                          '${a.custodio?.nombre1} ${a.custodio?.apellido1}',
                        ),
                        _buildInfoRow('Categoría', a.categoria?.category),
                        _buildInfoRow('Departamento', a.departamento?.name),
                        _buildInfoRowWithColor(
                          'Estado Físico',
                          a.estadoUso == 'E' ? 'Excelente' : 'Regular',
                          HelperFunts.getEstadoFisicoColor(a.estadoUso),
                        ),

                        _buildInfoRow('Cantidad', a.cantidad),
                        if (a.dateAdquirido != null)
                          _buildInfoRow(
                            'Fecha Adquirido',
                            '${a.dateAdquirido!.day}/${a.dateAdquirido!.month}/${a.dateAdquirido!.year}',
                          ),
                      ],
                    ),
                  ),
                ),

                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: imagePath == ''
                                ? Image.network(
                                    urlImg,
                                    fit: BoxFit.cover,
                                    height: size.height * 0.3,
                                    width: double.infinity,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: size.height * 0.25,
                                        width: double.infinity,
                                        color: Colors.grey[300],
                                        child: Icon(
                                          Icons.image_not_supported,
                                          size: 48,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  )
                                : Image.file(
                                    File(imagePath),
                                    fit: BoxFit.cover,
                                    height: size.height * 0.3,
                                    width: double.infinity,
                                  ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: FloatingActionButton.small(
                              onPressed: _takePicture,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.9,
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                if (a.isComputer == 1 && a.especificaciones?.isNotEmpty == true)
                  Card(
                    elevation: 4,
                    child: ExpansionTile(
                      title: const Text(
                        'Especificaciones del Equipo',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      leading: const Icon(Icons.computer),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: a.especificaciones!
                                .map((spec) => SpecificationCard(spec: spec))
                                .toList(),
                          ),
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

  Widget _buildInfoRowWithColor(
    String label,
    String? value,
    Color? backgroundColor,
  ) {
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
          Center(
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: backgroundColor != null
                  ? BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(4),
                    )
                  : null,
              child: Text(
                value ?? 'N/A',
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  color: backgroundColor != null ? Colors.white : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
