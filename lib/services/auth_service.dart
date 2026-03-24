import '../models/user_model.dart';
import '../services/database_service.dart';

class AuthService {
  final DatabaseService _databaseService = DatabaseService();
  UserModel? _usuarioActual;

  UserModel? get usuarioActual => _usuarioActual;

  UserModel _mapToUserModel(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'].toString(),
      email: map['email'],
      password: map['password'],
      nombre: map['nombre'],
      area: map['area'],
      cargo: map['cargo'],
      rol: _getRolFromString(map['rol']),
      especialidad: _getEspecialidadFromString(map['especialidad']),
    );
  }

  UserRole _getRolFromString(String rol) {
    switch (rol) {
      case 'admin':
        return UserRole.admin;
      case 'tecnicoRedes':
        return UserRole.tecnicoRedes;
      case 'tecnicoHardware':
        return UserRole.tecnicoHardware;
      case 'tecnicoSoftware':
        return UserRole.tecnicoSoftware;
      default:
        return UserRole.usuario;
    }
  }

  EspecialidadTecnico _getEspecialidadFromString(String especialidad) {
    switch (especialidad) {
      case 'redes':
        return EspecialidadTecnico.redes;
      case 'hardware':
        return EspecialidadTecnico.hardware;
      case 'software':
        return EspecialidadTecnico.software;
      default:
        return EspecialidadTecnico.none;
    }
  }

  Future<UserModel?> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final usuarioData = await _databaseService.getUsuarioByEmail(email);
    
    if (usuarioData == null || usuarioData['password'] != password) {
      throw Exception('Credenciales incorrectas');
    }
    
    _usuarioActual = _mapToUserModel(usuarioData);
    return _usuarioActual;
  }

  void logout() {
    _usuarioActual = null;
  }

  Future<List<UserModel>> getAllUsers() async {
    final usuariosData = await _databaseService.getUsuarios();
    return usuariosData.map((u) => _mapToUserModel(u)).toList();
  }

  Future<List<UserModel>> getTecnicos() async {
    final usuariosData = await _databaseService.getUsuarios();
    return usuariosData
        .where((u) => u['rol'].toString().startsWith('tecnico'))
        .map((u) => _mapToUserModel(u))
        .toList();
  }

  Future<List<UserModel>> getUsuarios() async {
    final usuariosData = await _databaseService.getUsuarios();
    return usuariosData
        .where((u) => u['rol'] == 'usuario')
        .map((u) => _mapToUserModel(u))
        .toList();
  }

  Future<void> agregarUsuario(UserModel usuario) async {
    await _databaseService.insertUsuario({
      'email': usuario.email,
      'password': usuario.password,
      'nombre': usuario.nombre,
      'area': usuario.area,
      'cargo': usuario.cargo,
      'rol': usuario.rol.name,
      'especialidad': usuario.especialidad.name,
    });
  }

  Future<void> actualizarUsuario(UserModel usuario) async {
    await _databaseService.updateUsuario(int.parse(usuario.id), {
      'email': usuario.email,
      'password': usuario.password,
      'nombre': usuario.nombre,
      'area': usuario.area,
      'cargo': usuario.cargo,
      'rol': usuario.rol.name,
      'especialidad': usuario.especialidad.name,
    });
  }

  Future<void> eliminarUsuario(String usuarioId) async {
    await _databaseService.deleteUsuario(int.parse(usuarioId));
  }

  UserModel? getUsuarioById(String id) {
    return null;
  }
}
