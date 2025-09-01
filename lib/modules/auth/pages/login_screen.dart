import 'package:app_inventario/models/auth_models.dart';
import 'package:app_inventario/shared/widgets/custom_fill_button.dart';
import 'package:app_inventario/shared/widgets/custom_text_form_field.dart';
import 'package:app_inventario/shared/widgets/geometrical_background.dart';
import 'package:app_inventario/core/storage/general_preferences.dart';
import 'package:app_inventario/modules/auth/cubit/auth_cubit.dart';
import 'package:app_inventario/core/utils/toast_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scaffoldBackgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        body: GeometricalBackground(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 80),
                const Icon(
                  Icons.inventory_outlined,
                  color: Colors.white,
                  size: 100,
                ),
                const SizedBox(height: 80),
                Container(
                  height: size.height - 260,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(100),
                    ),
                  ),
                  child: const _LoginForm(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  final List<Cuenta> cuentas = [
    Cuenta(id: '1', nombre: 'COILE'),
    Cuenta(id: '2', nombre: 'GR'),
  ];

  Cuenta? _empresaSeleccionada;
  bool _passwordVisible = false;

  AuthCubit get cubit => context.read<AuthCubit>();

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().init();
  }

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _onSubmit(AuthState state) {
    FocusScope.of(context).unfocus();

    if (state.status == AuthStatus.loading) return;

    if (!_formKey.currentState!.validate()) return;

    if (_empresaSeleccionada == null) {
      CustomToast.showToast(
        context: context,
        texto: "Seleccione empresa",
        tipo: TiposAlertas.error,
      );
      return;
    }

    cubit.login();
  }

  @override
  Widget build(BuildContext context) {
    final textStyles = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;
    final colors = Theme.of(context).colorScheme;

    final border = OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.transparent),
      borderRadius: BorderRadius.circular(40),
    );

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) async {
        if (state.status == AuthStatus.success) {
          //if (state.loginResponse?.user.rolUsuario.isNotEmpty == true) {
          //await UsuarioPreferences.setPerfil(state.loginResponse!.user.rolUsuario[0]);
          //}
          final gp = GeneralPreferences.getGeneralPreferences().copyWith(
            isLogged: true,
            accessToken: state.loginResponse?.accessToken ?? '',
          );
          await GeneralPreferences.setGeneralPreferences(gp);

          if (context.mounted) context.go('/home');
        } else if (state.status == AuthStatus.error) {
          CustomToast.showToast(
            context: context,
            texto: state.message,
            tipo: TiposAlertas.error,
          );
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Text('Iniciar Sesión', style: textStyles.titleMedium),
                  const SizedBox(height: 20),
                  // Empresa
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(15),
                        bottomLeft: Radius.circular(15),
                        bottomRight: Radius.circular(15),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(6),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: DropdownButton<Cuenta>(
                      hint: const Text('Empresa'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black38,
                        fontSize: 18,
                      ),
                      items: cuentas
                          .map(
                            (opt) => DropdownMenuItem<Cuenta>(
                              value: opt,
                              child: Text(opt.nombre),
                            ),
                          )
                          .toList(),
                      value: _empresaSeleccionada,
                      onChanged: (opt) {
                        setState(() => _empresaSeleccionada = opt);
                        cubit.setCredentials(empresa: opt?.nombre ?? '');
                      },
                      icon: const Icon(Icons.keyboard_arrow_down),
                      elevation: 16,
                      isExpanded: true,
                      menuMaxHeight: size.height * 0.4,
                      focusColor: Colors.red,
                      underline: const SizedBox.shrink(),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Focus(
                    onFocusChange: (hasFocus) {
                      if (!hasFocus) {
                        _userController.text = _userController.text.padLeft(
                          6,
                          '0',
                        );
                        cubit.setCredentials(codigo: _userController.text);
                        setState(() {});
                      }
                    },
                    child: CustomTextFormField(
                      controller: _userController,
                      label: 'Código',
                      keyboardType: TextInputType.text,
                      onChanged: (value) => cubit.setCredentials(codigo: value),
                      validator: (val) => (val == null || val.isEmpty)
                          ? 'Campo requerido'
                          : null,
                      decoration: InputDecoration(
                        floatingLabelStyle: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                        enabledBorder: border,
                        focusedBorder: border,
                        label: const Text('Código'),
                        errorBorder: border.copyWith(
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        focusedErrorBorder: border.copyWith(
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        isDense: true,
                        focusColor: colors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomTextFormField(
                    controller: _passController,
                    label: 'Contraseña',
                    obscureText: !_passwordVisible,
                    onChanged: (value) => cubit.setCredentials(clave: value),
                    validator: (val) =>
                        (val == null || val.isEmpty) ? 'Campo requerido' : null,
                    decoration: InputDecoration(
                      floatingLabelStyle: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                      enabledBorder: border,
                      focusedBorder: border,
                      errorBorder: border.copyWith(
                        borderSide: const BorderSide(color: Colors.transparent),
                      ),
                      focusedErrorBorder: border.copyWith(
                        borderSide: const BorderSide(color: Colors.transparent),
                      ),
                      label: const Text("Contraseña"),
                      isDense: true,
                      focusColor: colors.primary,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: colors.primary,
                        ),
                        onPressed: () => setState(
                          () => _passwordVisible = !_passwordVisible,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: CustomFilledButton(
                      text: 'Ingresar',
                      buttonColor: Colors.green,
                      isLoading: state.status == AuthStatus.loading,
                      onPressed: () => _onSubmit(state),
                    ),
                  ),

                  const Spacer(flex: 2),

                  const Spacer(flex: 1),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
