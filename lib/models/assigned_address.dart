class AssignedAddress {
  final String id;
  final String addressLine;
  final String applicantName;
  final String assignedToStaffEmail;
  final String assignedToStaffId;
  final String assignedToStaffName;
  final String caseId;
  final String city;
  final String clientName;
  final String landmark;
  final String phone;
  final String pincode;
  final String priority;
  final String state;
  final String status;
  final String verificationType;
  final DateTime? assignedAt;
  final DateTime? createdAt;
  final DateTime? closedAt;

  AssignedAddress({
    required this.id,
    required this.addressLine,
    required this.applicantName,
    required this.assignedToStaffEmail,
    required this.assignedToStaffId,
    required this.assignedToStaffName,
    required this.caseId,
    required this.city,
    required this.clientName,
    required this.landmark,
    required this.phone,
    required this.pincode,
    required this.priority,
    required this.state,
    required this.status,
    required this.verificationType,
    this.assignedAt,
    this.createdAt,
    this.closedAt,
  });

  factory AssignedAddress.fromMap(String id, Map<String, dynamic> map) {
    return AssignedAddress(
      id: id,
      addressLine: _asString(map['addressLine']),
      applicantName: _asString(map['applicantName']),
      assignedToStaffEmail: _asString(map['assignedToStaffEmail']),
      assignedToStaffId: _asString(map['assignedToStaffId']),
      assignedToStaffName: _asString(map['assignedToStaffName']),
      caseId: _asString(map['caseId']),
      city: _asString(map['city']),
      clientName: _asString(map['clientName']),
      landmark: _asString(map['landmark']),
      phone: _asString(map['phone']),
      pincode: _asString(map['pincode']),
      priority: _asString(map['priority']),
      state: _asString(map['state']),
      status: _asString(map['status']),
      verificationType: _asString(map['verificationType']),
      assignedAt: _asDate(map['assignedAt']),
      createdAt: _asDate(map['createdAt']),
      closedAt: _asDate(map['closed_at']) ?? _asDate(map['closedAt']),
    );
  }

  String get fullAddress {
    final parts = <String>[
      if (addressLine.isNotEmpty) addressLine,
      if (landmark.isNotEmpty) landmark,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
    ];
    var text = parts.join(', ');
    if (pincode.isNotEmpty) {
      text = text.isEmpty ? pincode : '$text - $pincode';
    }
    return text;
  }

  bool get isClosed {
    if (closedAt != null) return true;
    final value = status.toLowerCase().trim();
    return value == 'closed' ||
        value == 'completed' ||
        value == 'done' ||
        value == 'cancelled' ||
        value == 'canceled';
  }

  bool get isOpen => !isClosed;

  /// Admin tag: 'BV' / 'Business Check' / 'Business Visit' => business flow.
  /// Everything else (RV, Residence Check, empty) => residence flow.
  bool get isBusinessVisit {
    final v = verificationType.toLowerCase().trim();
    return v == 'bv' || v.contains('business');
  }

  /// NEW = assigned within the last 24 hours. Anything older is OLD.
  /// Returns null when the server sent no assignment/creation date.
  bool? get isNewCase {
    final at = assignedAt ?? createdAt;
    if (at == null) return null;
    return DateTime.now().difference(at) < const Duration(hours: 24);
  }
}

String _asString(dynamic value) => value?.toString() ?? '';

DateTime? _asDate(dynamic value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return null;
}
