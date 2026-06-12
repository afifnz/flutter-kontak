class ContactModel {
  final int? id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String gender;

  ContactModel({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.gender,
  });

  // Mengubah Map dari database menjadi Objek Model
  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      email: map['email'],
      address: map['address'],
      gender: map['gender'],
    );
  }
}
