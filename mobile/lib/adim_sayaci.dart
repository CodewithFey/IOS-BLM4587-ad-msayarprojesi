import 'dart:math';

class AdimSayaci {
  static const double esik = 12;
  static const int enAzSure = 300;

  bool _esiginUstunde = false;
  DateTime? _sonAdim;

  bool adimMi(double x, double y, double z, DateTime zaman) {
    final double buyukluk = sqrt(x * x + y * y + z * z);

    if (buyukluk < esik) {
      _esiginUstunde = false;
      return false;
    }
    if (_esiginUstunde) return false;
    _esiginUstunde = true;

    if (_sonAdim != null &&
        zaman.difference(_sonAdim!).inMilliseconds < enAzSure) {
      return false;
    }
    _sonAdim = zaman;
    return true;
  }
}
