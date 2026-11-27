// Version comparison helpers shared by the loader and the sync service.

/// Compares `YYYY.MM.DD-N` content versions. Returns <0, 0, >0.
int compareContentVersions(String a, String b) => _compareNums(a, b);

/// Compares dotted app versions like `1.2.0`.
int compareAppVersions(String a, String b) => _compareNums(a, b);

int _compareNums(String a, String b) {
  // tryParse: an absurdly long number must not throw (it sorts as "huge").
  List<int> parts(String v) =>
      RegExp(r'\d+').allMatches(v).map((m) => int.tryParse(m[0]!) ?? 1 << 30).toList();
  final pa = parts(a), pb = parts(b);
  for (var i = 0; i < pa.length || i < pb.length; i++) {
    final x = i < pa.length ? pa[i] : 0, y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}
