import 'package:flutter/material.dart';
import '../../theme/lab_theme.dart';
import '../../utils/calc_helper.dart';

class ShrinkageScreen extends StatefulWidget {
  const ShrinkageScreen({super.key});

  @override
  State<ShrinkageScreen> createState() => _ShrinkageScreenState();
}

class _ShrinkageScreenState extends State<ShrinkageScreen> {
  final formerBasahCtrl = TextEditingController();
  final formerKeringCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    formerBasahCtrl.addListener(() => setState(() {}));
    formerKeringCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    formerBasahCtrl.dispose();
    formerKeringCtrl.dispose();
    super.dispose();
  }

  double get formerBasah => CalcHelper.parse(formerBasahCtrl.text);
  double get formerKering => CalcHelper.parse(formerKeringCtrl.text);
  double get beratHilang => formerBasah - formerKering;
  double get shrinkage => CalcHelper.safeDivide(beratHilang, formerBasah) * 100;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('CERAMICALC · LAB', style: LabTheme.sectionEyebrow),
        const SizedBox(height: 6),
        const Text('Susut Former', style: LabTheme.pageTitle),
        const SizedBox(height: 6),
        const Text(
          'Susut former dari kondisi basah ke kering setelah proses pengeringan.',
          style: LabTheme.pageSubtitle,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: LabTheme.cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: LabTheme.terracottaLight,
                        borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: const Icon(Icons.layers, color: LabTheme.terracotta, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Input Berat Former',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Masukkan berat former pada kedua kondisi.',
                            style: LabTheme.pageSubtitle),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 520) {
                    return Column(
                      children: [
                        TextField(
                          controller: formerBasahCtrl,
                          keyboardType: TextInputType.number,
                          decoration: LabTheme.inputDecoration('Former Basah (gram)'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: formerKeringCtrl,
                          keyboardType: TextInputType.number,
                          decoration: LabTheme.inputDecoration('Former Kering (gram)'),
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: formerBasahCtrl,
                          keyboardType: TextInputType.number,
                          decoration: LabTheme.inputDecoration('Former Basah (gram)'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: formerKeringCtrl,
                          keyboardType: TextInputType.number,
                          decoration: LabTheme.inputDecoration('Former Kering (gram)'),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: LabTheme.pageBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Berat Hilang',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('${CalcHelper.format(beratHilang)} g', style: LabTheme.monoResult),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: LabTheme.resultHighlight(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text('% SUSUT FORMER',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: LabTheme.emerald, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Text('${CalcHelper.format(shrinkage)}%',
                        style: LabTheme.monoResult.copyWith(color: LabTheme.emerald)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LabTheme.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('RUMUS',
                  style: TextStyle(
                      fontSize: 11, color: LabTheme.labelGray, letterSpacing: 1)),
              SizedBox(height: 10),
              Text(
                'SUSUT (%) = (Former Basah - Former Kering) / Former Basah × 100',
                style: TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
              SizedBox(height: 6),
              Text(
                'Berat Hilang = Former Basah - Former Kering',
                style: TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
