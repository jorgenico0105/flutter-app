import 'package:app_inventario/models/post_invt_model.dart';
import 'package:app_inventario/modules/activos/pages/activo_detail_screen.dart';
import 'package:app_inventario/modules/inventario/pages/inventario_detail_screen.dart';
import 'package:app_inventario/modules/inventario/pages/lista_inventarios.dart';
import 'package:app_inventario/modules/inventario/pages/toma_inv_screen.dart';
import 'package:app_inventario/modules/scanner/scanner_screen.dart';
import 'package:app_inventario/shared/widgets/camera_page.dart';
import 'package:camera/camera.dart';
import 'package:go_router/go_router.dart';
import 'package:app_inventario/modules/auth/pages/login_screen.dart';
import 'package:app_inventario/modules/auth/pages/sesion_caducada_screen.dart';
import 'package:app_inventario/modules/home/pages/home_screen.dart';

import 'package:app_inventario/core/storage/general_preferences.dart';
import 'package:app_inventario/core/utils/jwt_utils.dart';

final appRouter = GoRouter(
  initialLocation: '/login',

  redirect: (context, state) {
    final gp = GeneralPreferences.getGeneralPreferences();
    final bool logged = gp.isLogged;
    final bool expired = JwtUtils().verificarTokenIsExpired();

    final loc = state.fullPath;
    final isLogin = loc == '/login';
    final isExpired = loc == '/expired';

    if (!logged && !isLogin) return '/login';

    if (logged && expired && !isExpired) return '/expired';

    if (logged && !expired && isLogin) return '/home';

    return null;
  },

  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/expired', builder: (_, __) => const SesionCaducadaScreen()),
    GoRoute(path: '/scanner', builder: (_, __) => const ScannerScreen()),
    GoRoute(
      path: '/camara',
      builder: (context, state) {
        final camera = state.extra as CameraDescription;
        return CamaraPage(camera: camera);
      },
    ),
    GoRoute(
      path: '/activo/:id',
      builder: (context, state) {
        final idStr = state.pathParameters['id']?.trim() ?? '';
        return ActivoDetailScreen(id: idStr);
      },
    ),
    GoRoute(
      path: '/inventario/:id',
      builder: (context, state) {
        final idStr = state.pathParameters['id']?.trim() ?? '';
        return InventarioDetailScreen(id: idStr);
      },
    ),
    GoRoute(
      path: '/nuevo',
      builder: (context, state) {
        final inventario = state.extra as PostInvResponse;
        return TomaInvScreen(inventario: inventario);
      },
    ),
    GoRoute(
      path: '/continuar-inventario',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final inventario = extra['inventario'] as PostInvResponse;
        final inventariadosIds = extra['inventariadosIds'] as Set<String>;
        return TomaInvScreen(
          inventario: inventario,
          inventariadosIds: inventariadosIds,
        );
      },
    ),
    GoRoute(
      path: '/inventarios',
      builder: (_, __) => const ListaInventariosScreen(),
    ),
  ],
);
