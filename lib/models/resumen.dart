class Resumen {
  final double ingresos;
  final double egresos;
  final double balance;

  const Resumen({
    required this.ingresos,
    required this.egresos,
    required this.balance,
  });

  factory Resumen.fromJson(Map<String, dynamic> json) {
    return Resumen(
      ingresos: (json['income'] as num).toDouble(),
      egresos: (json['expenses'] as num).toDouble(),
      balance: (json['balance'] as num).toDouble(),
    );
  }
}
