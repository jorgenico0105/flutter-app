import 'package:app_inventario/core/routes/app_router.dart';
import 'package:app_inventario/core/storage/general_preferences.dart';
import 'package:app_inventario/core/storage/user_preferences.dart';
import 'package:app_inventario/modules/activos/cubits/activo_detail/activo_detail_cubit.dart';
import 'package:app_inventario/modules/activos/cubits/activos_list/activos_list_cubit.dart';
import 'package:app_inventario/modules/activos/cubits/activo_update/activo_update_cubit.dart';
import 'package:app_inventario/modules/activos/cubits/categorias/categorias_cubit.dart';
import 'package:app_inventario/modules/auth/cubit/auth_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/delete-cubit/delete_inventario_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_list/inventario_list_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_detail/inventario_detail_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_create/inventario_create_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/activo_inventariar/activo_inventariar_cubit.dart';
import 'package:app_inventario/modules/inventario/cubits/inventario_finalize/inventario_finalize_cubit.dart';
import 'package:app_inventario/modules/scanner/cubit/scanner_cubit.dart';
import 'package:app_inventario/modules/users/cubit/users_cubit.dart';
import 'package:flutter/material.dart';
import 'package:app_inventario/common/themes/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GeneralPreferences.init();
  await UsuarioPreferences.init();
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => ScannerCubit()),
        BlocProvider(create: (_) => InventarioListCubit()),
        BlocProvider(create: (_) => InventarioDetailCubit()),
        BlocProvider(create: (_) => InventarioCreateCubit()),
        BlocProvider(create: (_) => ActivoInventariarCubit()),
        BlocProvider(create: (_) => InventarioFinalizeCubit()),
        BlocProvider(create: (_) => CategoriasCubit()),
        BlocProvider(create: (_) => ActivosListCubit()),
        BlocProvider(create: (context) => ActivoDetailCubit()),
        BlocProvider(create: (context) => DeleteInventarioCubit()),
        BlocProvider(create: (_) => UsersCubit()),
        BlocProvider(
          create: (context) =>
              ActivoUpdateCubit(detailCubit: context.read<ActivoDetailCubit>()),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: appRouter,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es')],
        locale: const Locale('es'),
        theme: AppTheme().getTheme(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
