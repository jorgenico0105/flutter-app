import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/core/storage/user_preferences.dart';
import 'package:app_inventario/core/utils/file_downloander.dart';
import 'package:app_inventario/core/utils/toast_utils.dart';
import 'package:app_inventario/modules/auth/cubit/auth_cubit.dart';
import 'package:app_inventario/modules/activos/cubits/activos_list/activos_list_cubit.dart';
import 'package:app_inventario/modules/activos/cubits/categorias/categorias_cubit.dart';
import 'package:app_inventario/shared/widgets/side_menu.dart';
import 'package:app_inventario/shared/widgets/agency_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:app_inventario/common/themes/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _usuario = UsuarioPreferences.getUsuario();
  String? _agenciaId;
  
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _refresh() async => _load();
  
  Future<void> _downloadQrs() async {
    if (_agenciaId == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => const _BlockingLoader(),
    );

    try {
      final url = '${Environment.baseApiUrl}inventario/generateQr/$_agenciaId';
      final resp = await downloadZipAuto(
        url: url,
        fileName: 'qrs_$_agenciaId.zip',
      );

      if (!mounted) return;
      final msg = resp.status
          ? 'ZIP guardado: ${resp.data['path']}'
          : 'Error: ${resp.message}';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }

  _getActivosAgencias(String id) {
    context.read<ActivosListCubit>().resetExceptSelection();
    context.read<ActivosListCubit>().getAllActivos(id);
  }

  void _load() {
    final categoriasState = context.read<CategoriasCubit>().state;
    if (categoriasState.status != CategoriasStatus.loading &&
        categoriasState.categorias.isEmpty) {
      context.read<CategoriasCubit>().getCategorias();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) async {
        if (state.status == AuthStatus.init) {
          context.go('/login');
        }
      },
      child: Scaffold(
        drawer: SideMenu(usuario: _usuario),
        backgroundColor: Colors.white,
        appBar: AppBar(title: const Text("Inicio")),
        body: MultiBlocListener(
          listeners: [
            BlocListener<ActivosListCubit, ActivosListState>(
              listenWhen: (prev, curr) => 
                  prev.status != curr.status && curr.status == ActivosListStatus.failure,
              listener: (context, state) {
                CustomToast.showToast(
                  context: context,
                  texto: state.error ?? 'Error cargando activos',
                  tipo: TiposAlertas.error,
                );
              },
            ),
            BlocListener<CategoriasCubit, CategoriasState>(
              listenWhen: (prev, curr) => 
                  prev.status != curr.status && curr.status == CategoriasStatus.failure,
              listener: (context, state) {
                CustomToast.showToast(
                  context: context,
                  texto: state.error ?? 'Error cargando categorías',
                  tipo: TiposAlertas.error,
                );
              },
            ),
          ],
          child: BlocBuilder<CategoriasCubit, CategoriasState>(
            buildWhen: (p, c) => p.status != c.status || p.categorias != c.categorias,
            builder: (context, categoriasState) {
              if (categoriasState.status == CategoriasStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (categoriasState.status == CategoriasStatus.failure) {
                return const Center(child: Text('Error obetniedno la data'));
              }
              
              return BlocBuilder<ActivosListCubit, ActivosListState>(
                buildWhen: (p, c) => p.status != c.status || p.activos != c.activos,
                builder: (context, activosState) {
                  final activos = activosState.activos;
                  final cat = categoriasState.categorias;
                  
                  // Update counts when activos change
                  if (activosState.selectedAgencia != null && activosState.status == ActivosListStatus.success) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      context.read<CategoriasCubit>().updateActivosCounts(
                        activosState.selectedAgencia!,
                        activos,
                      );
                    });
                  }

                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          AgencyDropdown(
                            onChanged: (agencia) {
                              setState(() {
                                _agenciaId = agencia!.id;
                              });
                              context.read<CategoriasCubit>().updateActivosCounts(agencia!.id, []);
                              _getActivosAgencias(agencia.id);
                            },
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: GridView.builder(
                              padding: const EdgeInsets.all(5),
                              itemCount: cat.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 3 / 2,
                              ),
                              itemBuilder: (context, index) {
                                final categoria = cat[index];
                                return Card(
                                  elevation: 4,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  color: _getCategoryColor(index),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            categoria.category ?? 'Sin nombre',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        BlocBuilder<CategoriasCubit, CategoriasState>(
                                          buildWhen: (p, c) => p.activosCounts != c.activosCounts,
                                          builder: (context, state) {
                                            final count = categoria.id != null 
                                                ? state.activosCounts[categoria.id!] ?? 0
                                                : 0;
                                            return Text(
                                              count.toString(),
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            );
                                          },
                                        ),
                                        const Text(
                                          'Activos',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: activos.isEmpty ? null : _downloadQrs,
                            icon: const Icon(Icons.download),
                            label: const Text("QRS"),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            try {
              if (!mounted) return;
              final id = await context.push<String>('/scanner');
              if (id == null || id.isEmpty) return;
              if (!mounted) return;
              context.push('/activo/$id');
            } catch (e) {
              debugPrint('Scanner error: $e');
            }
          },
          backgroundColor: colorSeed,
          child: const Icon(Icons.qr_code_scanner),
        ),
      ),
    );
  }

  Color _getCategoryColor(int index) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
      Colors.amber,
      Colors.cyan,
    ];
    return colors[index % colors.length];
  }
}

class _BlockingLoader extends StatelessWidget {
  const _BlockingLoader();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}