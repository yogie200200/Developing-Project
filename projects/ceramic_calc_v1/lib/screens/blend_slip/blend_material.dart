import 'package:flutter/material.dart';
import '../../utils/calc_helper.dart';

class BlendMaterial {
  final TextEditingController nameCtrl;
  final TextEditingController percentCtrl;
  final TextEditingController kdAirCtrl;

  BlendMaterial({String name = '', String percent = '', String kdAir = '0'})
      : nameCtrl = TextEditingController(text: name),
        percentCtrl = TextEditingController(text: percent),
        kdAirCtrl = TextEditingController(text: kdAir);

  double get percent => CalcHelper.parse(percentCtrl.text);
  double get kdAir => CalcHelper.parse(kdAirCtrl.text);

  /// Qty Kering dihitung dari total kering blend (dikirim dari parent).
  double qtyKering(double totalKering) => totalKering * (percent / 100);

  /// Qty Basah = Qty Kering / (1 - KD Air/100), guard kalau KD Air = 100%.
  double qtyBasah(double totalKering) {
    final kering = qtyKering(totalKering);
    final divisor = 1 - (kdAir / 100);
    return CalcHelper.safeDivide(kering, divisor);
  }

  void dispose() {
    nameCtrl.dispose();
    percentCtrl.dispose();
    kdAirCtrl.dispose();
  }
}