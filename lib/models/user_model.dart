class UserModel {
  const UserModel({
    required this.id,
    required this.employeeId,
    required this.nama,
    this.jabatan,
    required this.role,
  });

  final int id;
  final String employeeId;
  final String nama;
  final String? jabatan;
  final String role;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      employeeId: json['employee_id'] as String,
      nama: json['nama'] as String,
      jabatan: json['jabatan'] as String?,
      role: (json['role'] as String?) ?? 'karyawan',
    );
  }
}
