class CustomerStatus {
  const CustomerStatus({
    required this.status,
    required this.noshowCount,
    required this.warnAt,
    required this.suspendAt,
  });

  final String status;
  final int noshowCount;
  final int warnAt;
  final int suspendAt;

  bool get isWarned => status == 'warned';
  bool get isSuspended => status == 'suspended';

  factory CustomerStatus.fromJson(Map<String, dynamic> json) {
    return CustomerStatus(
      status: json['status'] as String? ?? 'active',
      noshowCount: (json['noshow_count'] as num?)?.toInt() ?? 0,
      warnAt: (json['warn_at'] as num?)?.toInt() ?? 0,
      suspendAt: (json['suspend_at'] as num?)?.toInt() ?? 0,
    );
  }
}

abstract class CustomerStatusRepository {
  Future<CustomerStatus> load();
}
