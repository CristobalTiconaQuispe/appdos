enum UserRole { admin, tecnicoRedes, tecnicoHardware, tecnicoSoftware, usuario }

enum EspecialidadTecnico { redes, hardware, software, none }

class UserModel {
  final String id;
  final String email;
  final String password;
  final String nombre;
  final String area;
  final String cargo;
  final UserRole rol;
  final EspecialidadTecnico especialidad;

  UserModel({
    required this.id,
    required this.email,
    required this.password,
    required this.nombre,
    required this.area,
    required this.cargo,
    required this.rol,
    this.especialidad = EspecialidadTecnico.none,
  });

  bool get esTecnico => rol == UserRole.tecnicoRedes || rol == UserRole.tecnicoHardware || rol == UserRole.tecnicoSoftware;
  
  bool get esAdmin => rol == UserRole.admin;

  String get rolTexto {
    switch (rol) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.tecnicoRedes:
        return 'Técnico de Redes';
      case UserRole.tecnicoHardware:
        return 'Técnico de Hardware';
      case UserRole.tecnicoSoftware:
        return 'Técnico de Software';
      case UserRole.usuario:
        return 'Usuario';
    }
  }

  String get especialidadTexto {
    switch (especialidad) {
      case EspecialidadTecnico.redes:
        return 'Redes';
      case EspecialidadTecnico.hardware:
        return 'Hardware';
      case EspecialidadTecnico.software:
        return 'Software';
      case EspecialidadTecnico.none:
        return '';
    }
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? password,
    String? nombre,
    String? area,
    String? cargo,
    UserRole? rol,
    EspecialidadTecnico? especialidad,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      password: password ?? this.password,
      nombre: nombre ?? this.nombre,
      area: area ?? this.area,
      cargo: cargo ?? this.cargo,
      rol: rol ?? this.rol,
      especialidad: especialidad ?? this.especialidad,
    );
  }
}
