import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/solicitud_model.dart';

class DatabaseService {
  static Database? _database;
  static const String _dbPath = 'C:\\Users\\CRISTOBAL\\dbtecnico.db';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    return await openDatabase(
      _dbPath,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        nombre TEXT NOT NULL,
        area TEXT NOT NULL,
        cargo TEXT NOT NULL,
        rol TEXT NOT NULL,
        especialidad TEXT DEFAULT 'none'
      )
    ''');

    await db.execute('''
      CREATE TABLE solicitudes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        usuario_id INTEGER NOT NULL,
        usuario_nombre TEXT NOT NULL,
        usuario_area TEXT NOT NULL,
        usuario_cargo TEXT NOT NULL,
        tipo_problema TEXT NOT NULL,
        subtipo TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        estado TEXT NOT NULL,
        fecha_creacion TEXT NOT NULL,
        tecnico_asignado_id INTEGER,
        tecnico_asignado_nombre TEXT,
        notas_tecnico TEXT,
        fecha_resolucion TEXT,
        resuelta INTEGER DEFAULT 0
      )
    ''');

    await _insertarDatosIniciales(db);
  }

  Future<void> _insertarDatosIniciales(Database db) async {
    final usuarios = [
      {
        'email': 'admin@empresa.com',
        'password': 'admin123',
        'nombre': 'Carlos Administrador',
        'area': 'TI',
        'cargo': 'Gerente de Sistemas',
        'rol': 'admin',
        'especialidad': 'none'
      },
      {
        'email': 'redes@empresa.com',
        'password': 'redes123',
        'nombre': 'Juan Pérez',
        'area': 'TI',
        'cargo': 'Técnico de Redes',
        'rol': 'tecnicoRedes',
        'especialidad': 'redes'
      },
      {
        'email': 'hardware@empresa.com',
        'password': 'hardware123',
        'nombre': 'Pedro Gómez',
        'area': 'TI',
        'cargo': 'Técnico de Hardware',
        'rol': 'tecnicoHardware',
        'especialidad': 'hardware'
      },
      {
        'email': 'software@empresa.com',
        'password': 'software123',
        'nombre': 'Ana López',
        'area': 'TI',
        'cargo': 'Técnico de Software',
        'rol': 'tecnicoSoftware',
        'especialidad': 'software'
      },
      {
        'email': 'usuario@empresa.com',
        'password': 'usuario123',
        'nombre': 'María García',
        'area': 'Contabilidad',
        'cargo': 'Contador',
        'rol': 'usuario',
        'especialidad': 'none'
      },
      {
        'email': 'luis@empresa.com',
        'password': 'luis123',
        'nombre': 'Luis Martínez',
        'area': 'Recursos Humanos',
        'cargo': 'Asistente',
        'rol': 'usuario',
        'especialidad': 'none'
      },
    ];

    for (var usuario in usuarios) {
      await db.insert('usuarios', usuario);
    }

    final ahora = DateTime.now().toIso8601String();
    final solicitudes = [
      {
        'usuario_id': 5,
        'usuario_nombre': 'María García',
        'usuario_area': 'Contabilidad',
        'usuario_cargo': 'Contador',
        'tipo_problema': 'software',
        'subtipo': 'Windows',
        'descripcion': 'Mi computadora no enciende correctamente, aparece una pantalla azul al iniciar.',
        'estado': 'pendiente',
        'fecha_creacion': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        'resuelta': 0,
      },
      {
        'usuario_id': 6,
        'usuario_nombre': 'Luis Martínez',
        'usuario_area': 'Recursos Humanos',
        'usuario_cargo': 'Asistente',
        'tipo_problema': 'redes',
        'subtipo': 'WiFi',
        'descripcion': 'No puedo conectar mi laptop a la red WiFi de la oficina.',
        'estado': 'enProceso',
        'fecha_creacion': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'tecnico_asignado_id': 2,
        'tecnico_asignado_nombre': 'Juan Pérez',
        'resuelta': 0,
      },
      {
        'usuario_id': 5,
        'usuario_nombre': 'María García',
        'usuario_area': 'Contabilidad',
        'usuario_cargo': 'Contador',
        'tipo_problema': 'hardware',
        'subtipo': 'Impresora',
        'descripcion': 'La impresora del área no está funcionando, no responde.',
        'estado': 'resuelto',
        'fecha_creacion': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
        'tecnico_asignado_id': 3,
        'tecnico_asignado_nombre': 'Pedro Gómez',
        'notas_tecnico': 'Se reemplazó el toner y se limpió el rodillo de alimentación.',
        'fecha_resolucion': DateTime.now().subtract(const Duration(days: 4)).toIso8601String(),
        'resuelta': 1,
      },
    ];

    for (var solicitud in solicitudes) {
      await db.insert('solicitudes', solicitud);
    }
  }

  // Métodos para Usuarios
  Future<List<Map<String, dynamic>>> getUsuarios() async {
    final db = await database;
    return await db.query('usuarios');
  }

  Future<Map<String, dynamic>?> getUsuarioByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> insertUsuario(Map<String, dynamic> usuario) async {
    final db = await database;
    return await db.insert('usuarios', usuario);
  }

  Future<int> updateUsuario(int id, Map<String, dynamic> usuario) async {
    final db = await database;
    return await db.update(
      'usuarios',
      usuario,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteUsuario(int id) async {
    final db = await database;
    return await db.delete(
      'usuarios',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Métodos para Solicitudes
  Future<List<Map<String, dynamic>>> getSolicitudes() async {
    final db = await database;
    return await db.query('solicitudes', orderBy: 'fecha_creacion DESC');
  }

  Future<List<Map<String, dynamic>>> getSolicitudesByUsuario(int usuarioId) async {
    final db = await database;
    return await db.query(
      'solicitudes',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'fecha_creacion DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getSolicitudesByTipo(String tipoProblema) async {
    final db = await database;
    return await db.query(
      'solicitudes',
      where: 'tipo_problema = ?',
      whereArgs: [tipoProblema],
      orderBy: 'fecha_creacion DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getSolicitudesByEstado(String estado) async {
    final db = await database;
    return await db.query(
      'solicitudes',
      where: 'estado = ?',
      whereArgs: [estado],
      orderBy: 'fecha_creacion DESC',
    );
  }

  Future<int> insertSolicitud(Map<String, dynamic> solicitud) async {
    final db = await database;
    return await db.insert('solicitudes', solicitud);
  }

  Future<int> updateSolicitud(int id, Map<String, dynamic> solicitud) async {
    final db = await database;
    return await db.update(
      'solicitudes',
      solicitud,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteSolicitud(int id) async {
    final db = await database;
    return await db.delete(
      'solicitudes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, int>> getEstadisticas() async {
    final db = await database;
    final total = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM solicitudes'));
    final pendiente = Sqflite.firstIntValue(await db.rawQuery("SELECT COUNT(*) FROM solicitudes WHERE estado = 'pendiente'"));
    final enProceso = Sqflite.firstIntValue(await db.rawQuery("SELECT COUNT(*) FROM solicitudes WHERE estado = 'enProceso'"));
    final resuelto = Sqflite.firstIntValue(await db.rawQuery("SELECT COUNT(*) FROM solicitudes WHERE estado = 'resuelto'"));

    return {
      'total': total ?? 0,
      'pendiente': pendiente ?? 0,
      'enProceso': enProceso ?? 0,
      'resuelto': resuelto ?? 0,
    };
  }
}
