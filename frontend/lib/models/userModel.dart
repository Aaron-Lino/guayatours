class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? profileImage;
  final List<String> tourHistory;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.profileImage,
    required this.tourHistory,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  /// Crea una instancia de [UserModel] a partir de un mapa JSON.
  ///
  /// Los campos esperados en el JSON son:
  /// - 'id': Identificador único del usuario.
  /// - 'name': Nombre del usuario.
  /// - 'email': Correo electrónico del usuario.
  /// - 'phone': Teléfono del usuario.
  /// - 'profileImage': URL de la imagen de perfil (opcional).
  /// - 'tourHistory': Lista de identificadores de tours realizados.
  /// - 'createdAt': Fecha de creación en formato ISO8601 (opcional).
  /// - 'updatedAt': Fecha de última actualización en formato ISO8601 (opcional).
  /// - 'isActive': Estado de actividad del usuario (por defecto: true).
  ///
  /// Devuelve una nueva instancia de [UserModel] con los datos proporcionados.
  /// Convierte la instancia de [UserModel] en un mapa JSON.
  ///
  /// Los campos incluidos en el mapa son:
  /// - 'id': Identificador único del usuario.
  /// - 'name': Nombre del usuario.
  /// - 'email': Correo electrónico del usuario.
  /// - 'phone': Teléfono del usuario.
  /// - 'profileImage': URL de la imagen de perfil.
  /// - 'tourHistory': Lista de identificadores de tours realizados.
  /// - 'createdAt': Fecha de creación en formato ISO8601.
  /// - 'updatedAt': Fecha de última actualización en formato ISO8601.
  /// - 'isActive': Estado de actividad del usuario.
  ///
  /// Útil para enviar la información del usuario a una API o almacenarla localmente.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      profileImage: json['profileImage'] as String?,
      tourHistory: List<String>.from(json['tourHistory'] ?? []),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'tourHistory': tourHistory,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isActive': isActive,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    List<String>? tourHistory,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      tourHistory: tourHistory ?? this.tourHistory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  String get firstName => name.split(' ').first;
  String get lastName => name.split(' ').length > 1 ? name.split(' ').last : '';
  bool get hasProfileImage => profileImage != null && profileImage!.isNotEmpty;
  bool get hasTourHistory => tourHistory.isNotEmpty;
  int get totalTours => tourHistory.length;

  @override
  String toString() {
    return 'UserModel{id: $id, name: $name, email: $email}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
