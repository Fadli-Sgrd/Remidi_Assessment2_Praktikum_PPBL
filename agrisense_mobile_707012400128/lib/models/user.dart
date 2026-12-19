class User {
  final int id;
  final String name;
  final String email;
  final String role;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'petani',
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: int.tryParse('${json['id']}') ?? 0,
    name: '${json['name'] ?? ''}',
    email: '${json['email'] ?? ''}',
    role: '${json['role'] ?? 'petani'}',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
  };
}
