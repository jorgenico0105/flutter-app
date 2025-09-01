import 'package:app_inventario/core/utils/jwt_utils.dart';
import 'package:flutter/material.dart';
import 'package:app_inventario/common/configs/enviroments/enviroments.dart';

class AgencyDropdown extends StatefulWidget {
  final void Function(Agencia? agencia)? onChanged;

  final double? width;

  final String? initialAgenciaId;

  const AgencyDropdown({
    super.key,
    this.onChanged,
    this.width,
    this.initialAgenciaId,
  });

  @override
  State<AgencyDropdown> createState() => _AgencyDropdownState();
}

class _AgencyDropdownState extends State<AgencyDropdown> {
  String? _selectedAgenciaId;
  String? _lastEmpresa;

  @override
  void initState() {
    super.initState();
    _selectedAgenciaId = widget.initialAgenciaId;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final empresa = JwtUtils().getPayloadToken()["empresa"];

    if (empresa != _lastEmpresa) {
      _lastEmpresa = empresa;
      _selectedAgenciaId = null;
    }

    final List<Agencia> agenciasBase = (empresa == "COILE")
        ? Environment.coile
        : Environment.gr;

    final List<Agencia> agencias = _dedupAgencias(agenciasBase);

    final bool hasValue =
        _selectedAgenciaId != null &&
        agencias.any((a) => a.id == _selectedAgenciaId);

    return Container(
      width: widget.width ?? size.width * 0.9,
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
      child: DropdownButton<String>(
        isExpanded: true,
        menuMaxHeight: size.height * 0.4,
        icon: const Icon(Icons.keyboard_arrow_down),
        underline: const SizedBox.shrink(),
        hint: const Text("Agencias"),
        style: const TextStyle(
          fontWeight: FontWeight.w400,
          color: Colors.black,
          fontSize: 14,
        ),
        value: hasValue ? _selectedAgenciaId : null,
        items: agencias
            .map(
              (a) =>
                  DropdownMenuItem<String>(value: a.id, child: Text(a.nombre)),
            )
            .toList(),
        onChanged: (String? id) {
          setState(() => _selectedAgenciaId = id);
          if (widget.onChanged != null) {
            final Agencia? selected = (id == null)
                ? null
                : agencias.firstWhere((a) => a.id == id);
            widget.onChanged!(selected);
          }
        },
      ),
    );
  }

  Agencia? get selectedAgencia {
    final empresa = _lastEmpresa;
    final base = (empresa == "COILE") ? Environment.coile : Environment.gr;
    final agencias = _dedupAgencias(base);
    final id = _selectedAgenciaId;
    if (id == null) return null;
    final idx = agencias.indexWhere((a) => a.id == id);
    return (idx == -1) ? null : agencias[idx];
  }

  void setAgencia(Agencia? agencia) {
    setState(() => _selectedAgenciaId = agencia?.id);
  }

  void setAgenciaById(String? id) {
    setState(() => _selectedAgenciaId = id);
  }

  List<Agencia> _dedupAgencias(List<Agencia> list) {
    final seen = <String>{};
    final out = <Agencia>[];
    for (final a in list) {
      if (seen.add(a.id)) out.add(a);
    }
    return out;
  }
}
