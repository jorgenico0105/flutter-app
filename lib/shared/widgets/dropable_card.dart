// lib/widgets/specification_card.dart
import 'package:app_inventario/models/activo_model.dart';
import 'package:flutter/material.dart';

class SpecificationCard extends StatelessWidget {
  final Especificacione spec;

  const SpecificationCard({super.key, required this.spec});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _textOr(spec.name, 'Equipo'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            if (_hasAny([spec.osname, spec.osversion]))
              _buildSpecSection('Sistema Operativo', [
                if (_has(spec.osname)) 'Nombre: ${spec.osname}',
                if (_has(spec.osversion)) 'Versión: ${spec.osversion}',
              ]),

            if (_hasAny([spec.processort, spec.processors]))
              _buildSpecSection('Procesador', [
                if (_has(spec.processort)) 'Tipo: ${spec.processort}',
                if (_has(spec.processors)) 'Cantidad: ${spec.processors}',
              ]),

            if (_has(spec.memory))
              _buildSpecSection('Memoria', ['RAM: ${_formatMb(spec.memory)}']),

            if (_has(spec.ipaddr) || _has(spec.dns))
              _buildSpecSection('Red', [
                if (_has(spec.ipaddr)) 'IP: ${spec.ipaddr}',
                if (_has(spec.dns)) 'DNS: ${spec.dns}',
              ]),

            if (spec.bios != null)
              _buildExpandableSection('BIOS', _buildBiosInfo(spec.bios!)),

            if ((spec.monitors ?? []).isNotEmpty)
              _buildExpandableSection(
                'Monitores',
                spec.monitors!.map(_buildMonitorInfo).toList(),
              ),

            if ((spec.memories ?? []).isNotEmpty)
              _buildExpandableSection(
                'Módulos de Memoria',
                spec.memories!.map(_buildMemoryInfo).toList(),
              ),

            if ((spec.processorsRel ?? []).isNotEmpty)
              _buildExpandableSection(
                'Procesadores',
                spec.processorsRel!.map(_buildProcessorInfo).toList(),
              ),

            if ((spec.storages ?? []).isNotEmpty)
              _buildExpandableSection(
                'Almacenamiento',
                spec.storages!.map(_buildStorageInfo).toList(),
              ),

            if ((spec.inputs ?? []).isNotEmpty)
              _buildExpandableSection(
                'Dispositivos de Entrada',
                spec.inputs!.map(_buildInputInfo).toList(),
              ),
          ],
        ),
      ),
    );
  }

  /* ---------- Secciones pequeñas ---------- */

  Widget _buildSpecSection(String title, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 4),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 2),
              child: Text(item, style: const TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        children: children,
      ),
    );
  }

  /* ---------- Filas de detalle ---------- */

  List<Widget> _buildBiosInfo(Bios bios) {
    return [
      if (_has(bios.sManufacturer))
        _buildKV('Fabricante Sistema', bios.sManufacturer),
      if (_has(bios.sModel)) _buildKV('Modelo Sistema', bios.sModel),
      if (_has(bios.bManufacturer))
        _buildKV('Fabricante BIOS', bios.bManufacturer),
      if (_has(bios.bVersion)) _buildKV('Versión BIOS', bios.bVersion),
      if (_has(bios.bDate)) _buildKV('Fecha BIOS', bios.bDate),
    ];
  }

  Widget _buildMonitorInfo(Monitor m) {
    return _innerCard([
      if (_has(m.manufacturer)) _buildKV('Fabricante', m.manufacturer),
      if (_has(m.caption)) _buildKV('Modelo', m.caption),
      if (_has(m.serial)) _buildKV('Serial', m.serial),
    ]);
  }

  Widget _buildMemoryInfo(Memory m) {
    return _innerCard([
      if (_has(m.caption)) _buildKV('Descripción', m.caption),
      if (_has(m.capacity)) _buildKV('Capacidad', _formatMb(m.capacity)),
      if (_has(m.type)) _buildKV('Tipo', m.type),
      if (_has(m.speed)) _buildKV('Velocidad', m.speed),
    ]);
  }

  Widget _buildProcessorInfo(ProcessorsRel p) {
    return _innerCard([
      if (_has(p.manufacturer)) _buildKV('Fabricante', p.manufacturer),
      if (_has(p.type)) _buildKV('Modelo', p.type),
      if (_has(p.speed)) _buildKV('Velocidad', p.speed),
      if (_has(p.cores)) _buildKV('Núcleos', p.cores.toString()),
    ]);
  }

  Widget _buildStorageInfo(Storage s) {
    return _innerCard([
      if (_has(s.manufacturer)) _buildKV('Fabricante', s.manufacturer),
      if (_has(s.name)) _buildKV('Nombre', s.name),
      if (_has(s.model)) _buildKV('Modelo', s.model),
      if (_has(s.diskSize)) _buildKV('Tamaño', _formatGb(s.diskSize)),
      if (_has(s.type)) _buildKV('Tipo', s.type),
    ]);
  }

  Widget _buildInputInfo(Input i) {
    return _innerCard([
      if (_has(i.type)) _buildKV('Tipo', i.type),
      if (_has(i.manufacturer)) _buildKV('Fabricante', i.manufacturer),
      if (_has(i.caption)) _buildKV('Descripción', i.caption),
    ]);
  }

  Widget _innerCard(List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget _buildKV(String label, dynamic value) {
    final v = _textOr(value, 'N/A');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
            ),
          ),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  bool _has(dynamic v) => _text(v).isNotEmpty;

  bool _hasAny(List<dynamic> values) => values.any(_has);

  String _text(dynamic v) => (v == null) ? '' : v.toString().trim();

  String _textOr(dynamic v, String fallback) {
    final t = _text(v);
    return t.isEmpty ? fallback : t;
  }

  String _formatMb(dynamic mb) {
    final n = int.tryParse(_text(mb)) ?? 0;
    if (n <= 0) return '0 MB';
    if (n >= 1024) {
      final gb = (n / 1024).toStringAsFixed(1);
      return '$gb GB';
    }
    return '$n MB';
  }

  String _formatGb(dynamic mb) {
    final n = int.tryParse(_text(mb)) ?? 0;
    if (n <= 0) return '0 GB';
    final gb = (n / 1024).toStringAsFixed(1);
    return '$gb GB';
  }
}
