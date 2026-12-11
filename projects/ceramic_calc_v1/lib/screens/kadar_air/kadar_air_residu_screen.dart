import 'package:flutter/material.dart';
import '../../theme/lab_theme.dart';
import '../../utils/calc_helper.dart';

class KadarAirResiduScreen extends StatefulWidget {
  const KadarAirResiduScreen({super.key});

  @override
  State<KadarAirResiduScreen> createState() => _KadarAirResiduScreenState();
}

class _KadarAirResiduScreenState extends State<KadarAirResiduScreen> {
  // --- Kadar Air ---
  final cawanKosongCtrl = TextEditingController();
  final cawanKeringCtrl = TextEditingController();
  final qtySampleKDCtrl = TextEditingController();

  // --- Residu ---
  final kertasKosongCtrl = TextEditingController();
  final kertasKeringCtrl = TextEditingController();
  final qtySampleResiduCtrl = TextEditingController();
  final kdAirResiduCtrl = TextEditingController();

  List<TextEditingController> get _allControllers => [
    cawanKosongCtrl, cawanKeringCtrl, qtySampleKDCtrl,
    kertasKosongCtrl, kertasKeringCtrl, qtySampleResiduCtrl, kdAirResiduCtrl,
  ];

  @override
  void initState() {
    super.initState();
    for (final c in _allControllers) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in _allControllers) {
      c.dispose();
    }
    super.dispose();
  }

  // ---------- KADAR AIR ----------
  double get cawanKosong => CalcHelper.parse(cawanKosongCtrl.text);
  double get cawanKering => CalcHelper.parse(cawanKeringCtrl.text);
  double get qtySampleKD => CalcHelper.parse(qtySampleKDCtrl.text);

  double get cawanTotal => cawanKosong + qtySampleKD;
  double get airMenguap => cawanTotal - cawanKering;
  double get kdAir => CalcHelper.safeDivide(airMenguap, qtySampleKD) * 100;

  // ---------- RESIDU ----------
  double get kertasKosong => CalcHelper.parse(kertasKosongCtrl.text);
  double get kertasKering => CalcHelper.parse(kertasKeringCtrl.text);
  double get qtySampleResidu => CalcHelper.parse(qtySampleResiduCtrl.text);
  double get kdAirResidu => CalcHelper.parse(kdAirResiduCtrl.text);

  double get sampleKering => qtySampleResidu * (1 - kdAirResidu / 100);
  double get beratResidu => kertasKering - kertasKosong;
  double get residuPercent =>
      CalcHelper.safeDivide(beratResidu, sampleKering) * 100;

  void _ambilDariKadarAir() {
    setState(() {
      kdAirResiduCtrl.text = kdAir.toStringAsFixed(2);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('CERAMICALC · LAB', style: LabTheme.sectionEyebrow),
        const SizedBox(height: 6),
        const Text('Kadar Air & Residu', style: LabTheme.pageTitle),
        const SizedBox(height: 6),
        const Text(
          'Pengukuran kelembapan dan kandungan residu sample untuk standarisasi kualitas bahan baku keramik.',
          style: LabTheme.pageSubtitle,
        ),
        const SizedBox(height: 20),
        _buildKadarAirCard(),
        const SizedBox(height: 20),
        _buildResiduCard(),
      ],
    );
  }

  Widget _buildKadarAirCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: LabTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(Icons.water_drop, LabTheme.terracottaLight,
              LabTheme.terracotta, 'Kadar Air', 'Persentase air menguap pada sample.'),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 520;
              final inputWidth = isCompact
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 24) / 3;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: inputWidth,
                    child: TextField(
                      controller: cawanKosongCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Cawan Kosong (gram)'),
                    ),
                  ),
                  SizedBox(
                    width: inputWidth,
                    child: TextField(
                      controller: cawanKeringCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Cawan Kering (gram)'),
                    ),
                  ),
                  SizedBox(
                    width: inputWidth,
                    child: TextField(
                      controller: qtySampleKDCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Qty Sample KD (gram)'),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _resultRow('Cawan Total', '${CalcHelper.format(cawanTotal)} g'),
          const SizedBox(height: 10),
          _resultRow('Air Menguap', '${CalcHelper.format(airMenguap)} g'),
          const SizedBox(height: 10),
          _resultHighlightRow('KD AIR', '${CalcHelper.format(kdAir)}%'),
        ],
      ),
    );
  }

  Widget _buildResiduCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: LabTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(Icons.science, const Color(0xFFE9E6FB), const Color(0xFF7C6FEB),
              'Residu', 'Persentase residu terhadap sample kering.'),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 520;
              final inputWidth = isCompact
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 24) / 3;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: inputWidth,
                    child: TextField(
                      controller: kertasKosongCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Kertas Kosong (gram)'),
                    ),
                  ),
                  SizedBox(
                    width: inputWidth,
                    child: TextField(
                      controller: kertasKeringCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Kertas Kering (gram)'),
                    ),
                  ),
                  SizedBox(
                    width: inputWidth,
                    child: TextField(
                      controller: qtySampleResiduCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('Qty Sample Residu (gram)'),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 520;
              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: kdAirResiduCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('KD Air (%)'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _ambilDariKadarAir,
                      icon: const Icon(Icons.download, size: 16),
                      label: const Text('Ambil dari Kadar Air'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      ),
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: kdAirResiduCtrl,
                      keyboardType: TextInputType.number,
                      decoration: LabTheme.inputDecoration('KD Air (%)'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _ambilDariKadarAir,
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('Ambil dari Kadar Air'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _resultRow('Sample Kering', '${CalcHelper.format(sampleKering)} g'),
          const SizedBox(height: 10),
          _resultRow('Berat Residu', '${CalcHelper.format(beratResidu)} g'),
          const SizedBox(height: 10),
          _resultHighlightRow('RESIDU', '${CalcHelper.format(residuPercent)}%'),
        ],
      ),
    );
  }

  Widget _cardHeader(IconData icon, Color bg, Color fg, String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.center,
          child: Icon(icon, color: fg, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(subtitle, style: LabTheme.pageSubtitle),
            ],
          ),
        ),
      ],
    );
  }

  Widget _resultRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: LabTheme.pageBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Text(value, style: LabTheme.monoResult.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _resultHighlightRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: LabTheme.resultHighlight(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: LabTheme.emerald,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Text(value,
              style: LabTheme.monoResult.copyWith(color: LabTheme.emerald)),
        ],
      ),
    );
  }
}
