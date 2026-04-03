class BloodRequest {
  final String? id; // 🔥 ADD THIS
  final String patientName;
  final String bloodGroup;
  final String numberOfBag;
  final String requiredDate;
  final String hospital;
  final String urgency;
  final String email;
  final String phone;
  final String createdBy;
  final DateTime? createdAt;

  BloodRequest({
    this.id,
    required this.patientName,
    required this.bloodGroup,
    required this.numberOfBag,
    required this.requiredDate,
    required this.hospital,
    required this.urgency,
    required this.email,
    required this.phone,
    required this.createdBy,
    this.createdAt,
  });

  /// Firestore → Model
  factory BloodRequest.fromMap(Map<String, dynamic> map, String id) {
    return BloodRequest(
      id: id, // 🔥 ADD
      patientName: map['patientName'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      numberOfBag: map['numberOfBag'] ?? '',
      requiredDate: map['requiredDate'] ?? '',
      hospital: map['hospital'] ?? '',
      urgency: map['urgency'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  /// Model → Firestore
  Map<String, dynamic> toMap() {
    return {
      'patientName': patientName,
      'bloodGroup': bloodGroup,
      'numberOfBag': numberOfBag,
      'requiredDate': requiredDate,
      'hospital': hospital,
      'urgency': urgency,
      'email': email,
      'phone': phone,
      'createdBy': createdBy,
      'createdAt': createdAt,
    };
  }
}