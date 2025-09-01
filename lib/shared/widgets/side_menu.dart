import 'package:app_inventario/models/auth_models.dart';
import 'package:app_inventario/modules/activos/cubits/cubits.dart';
import 'package:app_inventario/modules/auth/cubit/auth_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_list/inventario_list_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_create/inventario_create_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/activo_inventariar/activo_inventariar_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_finalize/inventario_finalize_cubit.dart';
import 'package:app_inventario/modules/scanner/cubit/scanner_cubit.dart';
import 'package:app_inventario/modules/users/cubit/users_cubit.dart';
import 'package:app_inventario/shared/helpers/dialog_helper.dart';
import 'package:app_inventario/common/themes/app_theme.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SideMenu extends StatelessWidget {
  final Usuario usuario;
  const SideMenu({super.key, required this.usuario});
  @override
  Widget build(BuildContext context) {
    // final Perfil generalPreferences = UsuarioPreferences.getPerfil();
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.init) {
          context.go('/login');
        }
      },
      child: Drawer(
        child: Material(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24.0, 60, 24, 0),
            child: Column(
              children: [
                headerWidget(),
                const Divider(),
                Expanded(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      DrawerItem(
                        name: 'Inventarios',
                        icon: Icons.inventory_outlined,
                        onPressed: () => onItemPressed(context, index: 2),
                      ),
                      const SizedBox(height: 15),
                      // DrawerItem(
                      //   name: 'Reportes',
                      //   icon: Icons.inventory_2_outlined,
                      //   onPressed: () => onItemPressed(context, index: 3),
                      // ),
                      // const SizedBox(height: 15),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                DrawerItem(
                  name: 'Cerrar sesión',
                  icon: Icons.logout,
                  onPressed: () async {
                    final confirm = await DialogHelper.confirmDialogoCustom(
                      context,
                      const Text('¿Está seguro de cerrar sesión?'),
                      title: 'Confirmación',
                      dismissible: true,
                      confirmText: 'SI',
                      cancelText: 'Cancelar',
                    );
                    if (!confirm) return;

                    if (context.mounted) {
                      context.read<InventarioListCubit>().reset();
                      context.read<InventarioCreateCubit>().reset();
                      context.read<ActivoInventariarCubit>().reset();
                      context.read<InventarioFinalizeCubit>().reset();
                      context.read<ScannerCubit>().resetAll();
                      context.read<UsersCubit>().resetAll();
                      context.read<ActivosListCubit>().reset();
                      context.read<CategoriasCubit>().reset();
                      context.read<AuthCubit>().logout();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> onItemPressed(BuildContext context, {required int index}) async {
    switch (index) {
      case 2:
        context.push('/inventarios');
        break;
      // case 3:
      //   context.push('/reportes');
      //   break;
    }
  }

  Widget headerWidget() {
    return Row(
      children: [
        const Icon(Icons.account_circle_rounded, size: 50, color: colorSeed),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${usuario.codigo} - ${usuario.nombreUsuario}',
                style: const TextStyle(fontSize: 20, color: Colors.black),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ],
    );
  }
}

class DrawerItem extends StatelessWidget {
  const DrawerItem({
    super.key,
    required this.name,
    required this.icon,
    required this.onPressed,
  });

  final String name;
  final IconData icon;
  final Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.black),
            const SizedBox(width: 40),
            Text(
              name,
              style: const TextStyle(fontSize: 20, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}
