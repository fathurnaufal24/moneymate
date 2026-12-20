/// Model pengaturan anggaran pengeluaran bulanan mahasiswa.
class BudgetModel {
  final String userId;
  final String monthKey; // Format YYYY-MM
  final double monthlyLimit;
  final int warningThresholdPercent;
  final DateTime updatedAt;

  const BudgetModel({
    required this.userId,
    required this.monthKey,
    required this.monthlyLimit,
    this.warningThresholdPercent = 80,
    required this.updatedAt,
  });

  static const double defaultMonthlyLimit = 1500000;

  BudgetModel copyWith({
    String? userId,
    String? monthKey,
    double? monthlyLimit,
    int? warningThresholdPercent,
    DateTime? updatedAt,
  }) {
    return BudgetModel(
      userId: userId ?? this.userId,
      monthKey: monthKey ?? this.monthKey,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      warningThresholdPercent:
          warningThresholdPercent ?? this.warningThresholdPercent,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'month_key': monthKey,
      'monthly_limit': monthlyLimit,
      'warning_threshold_percent': warningThresholdPercent,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      userId: json['user_id']?.toString() ?? '',
      monthKey: json['month_key']?.toString() ?? '',
      monthlyLimit:
          double.tryParse(json['monthly_limit']?.toString() ?? '') ??
              defaultMonthlyLimit,
      warningThresholdPercent: int.tryParse(
            json['warning_threshold_percent']?.toString() ?? '',
          ) ??
          80,
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
