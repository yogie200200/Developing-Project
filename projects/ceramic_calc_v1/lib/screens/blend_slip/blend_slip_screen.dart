import 'package:flutter/material.dart';
import '../../theme/lab_theme.dart';
import '../../utils/calc_helper.dart';
import 'blend_material.dart';

enum BlendMode { totalKering, qtyBasahRef }
enum QtyUnit { gram, kg }

class BlendSlipScreen extends StatefulWidget {
  const BlendSlipScreen({super.key});

  @override
  State<BlendSlipScreen> createState() => _BlendSlipScreenState();
}

class _BlendSlipScreenState extends State<BlendSlipScreen> {
  BlendMode _mode = BlendMode.totalKering;
  QtyUnit _qtyUnit = QtyUnit.gram;

  // Mode A
  final qtyTotalKeringCtrl = TextEditingController(text: '1000');

  // Mode B
  int? _refMaterialIndex; // index material referensi di `materials`
  final qtyBasahRefCtrl = TextEditingController();

  final List<BlendMaterial> materials = [];

  @override
  void initState() {
    super.initState();
    materials.add(BlendMaterial(name: 'Material A', percent: '60'));
    materials.add(BlendMaterial(name: 'Material B', percent: '40'));
    qtyTotalKeringCtrl.addListener(() => setState(() {}));
    qtyBasahRefCtrl.addListener(() => setState(() {}));
    for (final m in materials) {
      _attachMaterialListeners(m);
    }
  }

  void _attachMaterialListeners(BlendMaterial m) {
    m.nameCtrl.addListener(() => setState(() {}));
    m.percentCtrl.addListener(() => setState(() {}));
    m.kdAirCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    qtyTotalKeringCtrl.dispose();
    qtyBasahRefCtrl.dispose();
    for (final m in materials) {
      m.dispose();
    }
    super.dispose();
  }

  void _addMaterial() {
    final newMaterial = BlendMaterial(name: 'Material ${_nextLabel()}');
    _attachMaterialListeners(newMaterial);
    setState(() => materials.add(newMaterial));
  }

  String _nextLabel() {
    // A, B, C, D... berdasarkan jumlah material saat ini
    return String.fromCharCode('A'.codeUnitAt(0) + materials.length);
  }

  void _removeMaterial(int index) {
    if (materials.length <= 1) return; // minimal 1 material harus tetap ada
    setState(() {
      materials[index].dispose();
      materials.removeAt(index);
      // Reset referensi Mode B kalau material yang dihapus adalah referensi,
      // atau index referensi jadi out-of-range setelah remove.
      if (_refMaterialIndex != null && _refMaterialIndex! >= materials.length) {
        _refMaterialIndex = null;
      }
    });
  }

  // ---------- CALCULATION CORE ----------

  /// totalKering didapat dari mode aktif:
  /// - Mode A: langsung dari input user
  /// - Mode B: dihitung balik dari material referensi
  double get totalKering {
    if (_mode == BlendMode.totalKering) {
      final qty = CalcHelper.parse(qtyTotalKeringCtrl.text);
      return _qtyUnit == QtyUnit.kg ? qty * 1000 : qty;
    }
    if (_refMaterialIndex == null || _refMaterialIndex! >= materials.length) {
      return 0;
    }
    final ref = materials[_refMaterialIndex!];
    final qtyBasahRef = CalcHelper.parse(qtyBasahRefCtrl.text);
    final kdAirRef = ref.kdAir;
    final percentRef = ref.percent;
    if (percentRef == 0) return 0;
    final keringRef = qtyBasahRef * (1 - kdAirRef / 100);
    return CalcHelper.safeDivide(keringRef, percentRef / 100);
  }

  double get totalKeringSum =>
      materials.fold(0, (sum, m) => sum + m.qtyKering(totalKering));
  double get totalBasahSum =>
      materials.fold(0, (sum, m) => sum + m.qtyBasah(totalKering));
  double get totalPercentSum =>
      materials.fold(0, (sum, m) => sum + m.percent);

  String _formatKg(double grams, {int decimals = 2}) {
    final kg = grams / 1000;
    return CalcHelper.format(kg, decimals: decimals).replaceAll('.', ',');
  }

  Widget _sectionHeader({
    required IconData icon,
    required Color bg,
    required Color fg,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: fg, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 2),
              Text(subtitle, style: LabTheme.pageSubtitle),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('CERAMICALC Â· LAB', style: LabTheme.sectionEyebrow),
        const SizedBox(height: 6),
        const Text('HITUNG PENCAMPURAN SLIP', style: LabTheme.pageTitle),
        const SizedBox(height: 6),
        const Text(
          'Atur total kering dalam gram atau kg, lalu bagi komposisi material dengan tampilan yang lebih rapi.',
          style: LabTheme.pageSubtitle,
        ),
        const SizedBox(height: 20),
        _buildModeToggle(),
        const SizedBox(height: 20),
        _mode == BlendMode.totalKering ? _buildModeAInput() : _buildModeBInput(),
        const SizedBox(height: 20),
        _buildMaterialListCard(),
        const SizedBox(height: 20),
        _buildSummaryCard(),
      ],
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LabTheme.borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final children = [
            _modeButton(
              title: 'Mode A',
              subtitle: 'Total Kering',
              icon: Icons.layers,
              mode: BlendMode.totalKering,
            ),
            _modeButton(
              title: 'Mode B',
              subtitle: 'Qty Basah Ref',
              icon: Icons.science,
              mode: BlendMode.qtyBasahRef,
            ),
          ];
          if (compact) {
            return Column(
              children: [
                children[0],
                const SizedBox(height: 8),
                children[1],
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: children[0]),
              const SizedBox(width: 8),
              Expanded(child: children[1]),
            ],
          );
        },
      ),
    );
  }

  Widget _modeButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required BlendMode mode,
  }) {
    final isActive = _mode == mode;
    return Material(
      color: isActive ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _mode = mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive ? LabTheme.terracotta.withOpacity(0.35) : Colors.transparent,
            ),
            boxShadow: isActive
                ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)]
                : null,
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: isActive ? LabTheme.terracotta : LabTheme.labelGray),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        color: isActive ? LabTheme.terracotta : LabTheme.labelGray,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isActive ? const Color(0xFF1F2937) : LabTheme.labelGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeAInput() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: LabTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.scale,
            bg: LabTheme.terracottaLight,
            fg: LabTheme.terracotta,
            title: 'Total Kering',
            subtitle: 'Masukkan target total kering blend.',
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 420) {
                return Column(
                  children: [
                    TextField(
                      controller: qtyTotalKeringCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Qty Total Kering'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<QtyUnit>(
                      value: _qtyUnit,
                      decoration: LabTheme.inputDecoration('Satuan'),
                      items: const [
                        DropdownMenuItem(value: QtyUnit.gram, child: Text('Gram')),
                        DropdownMenuItem(value: QtyUnit.kg, child: Text('Kg')),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _qtyUnit = value);
                      },
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: qtyTotalKeringCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Qty Total Kering'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<QtyUnit>(
                      value: _qtyUnit,
                      decoration: LabTheme.inputDecoration('Satuan'),
                      items: const [
                        DropdownMenuItem(value: QtyUnit.gram, child: Text('Gram')),
                        DropdownMenuItem(value: QtyUnit.kg, child: Text('Kg')),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _qtyUnit = value);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            'Konversi aktif: ${_qtyUnit == QtyUnit.kg ? '1 kg = 1000 g' : '1 g = 1 g'}',
            style: const TextStyle(fontSize: 12, color: LabTheme.labelGray),
          ),
        ],
      ),
    );
  }

  Widget _buildModeBInput() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: LabTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: Icons.science,
            bg: const Color(0xFFE9E6FB),
            fg: const Color(0xFF7C6FEB),
            title: 'Referensi Material',
            subtitle: 'Pilih material referensi dan masukkan qty basahnya.',
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            value: _refMaterialIndex,
            decoration: LabTheme.inputDecoration('Material Referensi'),
            items: materials.asMap().entries.map((entry) {
              final i = entry.key;
              final name = entry.value.nameCtrl.text.isEmpty
                  ? 'Material ${i + 1}'
                  : entry.value.nameCtrl.text;
              return DropdownMenuItem(value: i, child: Text(name));
            }).toList(),
            onChanged: (i) => setState(() => _refMaterialIndex = i),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: qtyBasahRefCtrl,
            keyboardType: TextInputType.number,
            decoration: LabTheme.inputDecoration('Qty Basah Material Referensi (gram)'),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialListCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: LabTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 560;
              final actions = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: materials.length > 1
                        ? () => _removeMaterial(materials.length - 1)
                        : null,
                    icon: const Icon(Icons.remove, size: 16),
                    label: const Text('Hapus'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _addMaterial,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Tambah'),
                    style: FilledButton.styleFrom(backgroundColor: LabTheme.terracotta),
                  ),
                ],
              );
              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      icon: Icons.view_list,
                      bg: const Color(0xFFEFF6EE),
                      fg: LabTheme.emerald,
                      title: 'Daftar Material',
                      subtitle: '${materials.length} material aktif',
                    ),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [actions]),
                  ],
                );
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionHeader(
                    icon: Icons.view_list,
                    bg: const Color(0xFFEFF6EE),
                    fg: LabTheme.emerald,
                    title: 'Daftar Material',
                    subtitle: '${materials.length} material aktif',
                  ),
                  actions,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          ...materials.asMap().entries.map((entry) {
            final index = entry.key;
            final material = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildMaterialRow(index, material),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMaterialRow(int index, BlendMaterial material) {
    final qtyKering = material.qtyKering(totalKering);
    final qtyBasah = material.qtyBasah(totalKering);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LabTheme.pageBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LabTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4EC),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'MATERIAL ${(index + 1).toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: LabTheme.terracotta,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              if (materials.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                  onPressed: () => _removeMaterial(index),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 560) {
                return Column(
                  children: [
                    TextField(
                      controller: material.nameCtrl,
                      decoration: LabTheme.inputDecoration('Nama Material'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: material.percentCtrl,
                            keyboardType: TextInputType.number,
                            decoration: LabTheme.inputDecoration('Persentase (%)'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: material.kdAirCtrl,
                            keyboardType: TextInputType.number,
                            decoration: LabTheme.inputDecoration('KD Air (%)'),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: material.nameCtrl,
                      decoration: LabTheme.inputDecoration('Nama Material'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: material.percentCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Persentase (%)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: material.kdAirCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('KD Air (%)'),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 520) {
                return Column(
                  children: [
                    _smallResult('Qty Kering', qtyKering, LabTheme.terracottaLight),
                    const SizedBox(height: 10),
                    _smallResult('Qty Basah', qtyBasah, LabTheme.emeraldLight),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: _smallResult('Qty Kering', qtyKering, LabTheme.terracottaLight)),
                  const SizedBox(width: 10),
                  Expanded(child: _smallResult('Qty Basah', qtyBasah, LabTheme.emeraldLight)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _smallResult(String label, double value, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: const TextStyle(fontSize: 10, color: LabTheme.labelGray, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text('${_formatKg(value)} kg', style: LabTheme.monoResult),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: LabTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ringkasan Blend',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Text('Akumulasi dari seluruh material di atas.', style: LabTheme.pageSubtitle),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 560;
              final boxes = [
                _summaryBox('Total Kering', '${_formatKg(totalKeringSum)} kg',
                    LabTheme.terracottaLight, LabTheme.terracotta),
                _summaryBox('Total Basah', '${_formatKg(totalBasahSum)} kg',
                    LabTheme.emeraldLight, LabTheme.emerald),
                _summaryBox(
                  'Total Persentase',
                  '${CalcHelper.format(totalPercentSum)}%',
                  LabTheme.emeraldLight,
                  LabTheme.emerald,
                ),
              ];
              if (compact) {
                return Column(
                  children: [
                    boxes[0],
                    const SizedBox(height: 10),
                    boxes[1],
                    const SizedBox(height: 10),
                    boxes[2],
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: boxes[0]),
                  const SizedBox(width: 10),
                  Expanded(child: boxes[1]),
                  const SizedBox(width: 10),
                  Expanded(child: boxes[2]),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _summaryBox(String label, String value, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: TextStyle(fontSize: 10, color: fg.withOpacity(0.8), letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(value, style: LabTheme.monoResult.copyWith(color: fg)),
        ],
      ),
    );
  }
}
