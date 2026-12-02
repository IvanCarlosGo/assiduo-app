import 'escola.dart';

class AppUser {
  const AppUser({
    this.id = 0,
    required this.name,
    required this.role,
    required this.email,
    required this.escola,
    this.phone,
  });

  /// A partir do objeto `utilizador` da API (`POST /api/login`, `GET /api/eu`).
  factory AppUser.fromJson(Map<String, dynamic> json, {required String baseUrl}) =>
      AppUser(
        id: json['id'] as int,
        name: json['nome'] as String,
        role: (json['perfil_nome'] ?? json['perfil']) as String,
        email: json['email'] as String,
        escola: Escola.fromJson(
          json['escola'] as Map<String, dynamic>,
          baseUrl: baseUrl,
        ),
      );

  final int id;
  final String name;
  final String role;
  final String email;
  final Escola escola;

  /// A API não tem telefone; só os dados de demonstração o preenchem.
  final String? phone;

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
