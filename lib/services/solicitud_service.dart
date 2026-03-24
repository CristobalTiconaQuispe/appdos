import '../models/solicitud_model.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class SolicitudService {
  final DatabaseService _databaseService = DatabaseService();

  SolicitudModel _mapToSolicitudModel(Map<String, dynamic> map) {
    return SolicitudModel(
      id: 'SOL-${map['id']}',
      usuarioId: map['usuario_id'].toString(),
      usuarioNombre: map['usuario_nombre'],
      usuarioArea: map['usuario_area'],
      usuarioCargo: map['usuario_cargo'],
      tipoProblema: _getTipoFromString(map['tipo_problema']),
      subtipo: map['subtipo'],
      descripcion: map['descripcion'],
      estado: _getEstadoFromString(map['estado']),
      fechaCreacion: DateTime.parse(map['fecha_creacion']),
      tecnicoAsignadoId: map['tecnico_asignado_id']?.toString(),
      tecnicoAsignadoNombre: map['tecnico_asignado_nombre'],
      notasTecnico: map['notas_tecnico'],
      fechaResolucion: map['fecha_resolucion'] != null 
          ? DateTime.parse(map['fecha_resolucion']) 
          : null,
      resuelta: map['resuelta'] == 1,
    );
  }

  TipoProblema _getTipoFromString(String tipo) {
    switch (tipo) {
      case 'software':
        return TipoProblema.software;
      case 'redes':
        return TipoProblema.redes;
      case 'hardware':
        return TipoProblema.hardware;
      default:
        return TipoProblema.software;
    }
  }

  EstadoSolicitud _getEstadoFromString(String estado) {
    switch (estado) {
      case 'pendiente':
        return EstadoSolicitud.pendiente;
      case 'enProceso':
        return EstadoSolicitud.enProceso;
      case 'resuelto':
        return EstadoSolicitud.resuelto;
      default:
        return EstadoSolicitud.pendiente;
    }
  }

  String _getStringFromTipo(TipoProblema tipo) {
    switch (tipo) {
      case TipoProblema.software:
        return 'software';
      case TipoProblema.redes:
        return 'redes';
      case TipoProblema.hardware:
        return 'hardware';
    }
  }

  String _getStringFromEstado(EstadoSolicitud estado) {
    switch (estado) {
      case EstadoSolicitud.pendiente:
        return 'pendiente';
      case EstadoSolicitud.enProceso:
        return 'enProceso';
      case EstadoSolicitud.resuelto:
        return 'resuelto';
    }
  }

  Future<List<SolicitudModel>> getAllSolicitudes() async {
    final solicitudesData = await _databaseService.getSolicitudes();
    return solicitudesData.map((s) => _mapToSolicitudModel(s)).toList();
  }

  Future<List<SolicitudModel>> getSolicitudesByUser(String usuarioId) async {
    final solicitudesData = await _databaseService.getSolicitudesByUsuario(int.parse(usuarioId));
    return solicitudesData.map((s) => _mapToSolicitudModel(s)).toList();
  }

  Future<List<SolicitudModel>> getSolicitudesByTipo(TipoProblema tipo) async {
    final tipoString = _getStringFromTipo(tipo);
    final solicitudesData = await _databaseService.getSolicitudesByTipo(tipoString);
    return solicitudesData.map((s) => _mapToSolicitudModel(s)).toList();
  }

  Future<List<SolicitudModel>> getSolicitudesTecnico(EspecialidadTecnico especialidad) async {
    return getSolicitudesByTipo(_getTipoFromEspecialidad(especialidad));
  }

  TipoProblema _getTipoFromEspecialidad(EspecialidadTecnico especialidad) {
    switch (especialidad) {
      case EspecialidadTecnico.redes:
        return TipoProblema.redes;
      case EspecialidadTecnico.hardware:
        return TipoProblema.hardware;
      case EspecialidadTecnico.software:
        return TipoProblema.software;
      default:
        return TipoProblema.software;
    }
  }

  Future<List<SolicitudModel>> getSolicitudesByEstado(EstadoSolicitud estado) async {
    final estadoString = _getStringFromEstado(estado);
    final solicitudesData = await _databaseService.getSolicitudesByEstado(estadoString);
    return solicitudesData.map((s) => _mapToSolicitudModel(s)).toList();
  }

  Future<void> agregarSolicitud(SolicitudModel solicitud) async {
    await _databaseService.insertSolicitud({
      'usuario_id': int.parse(solicitud.usuarioId),
      'usuario_nombre': solicitud.usuarioNombre,
      'usuario_area': solicitud.usuarioArea,
      'usuario_cargo': solicitud.usuarioCargo,
      'tipo_problema': _getStringFromTipo(solicitud.tipoProblema),
      'subtipo': solicitud.subtipo,
      'descripcion': solicitud.descripcion,
      'estado': _getStringFromEstado(solicitud.estado),
      'fecha_creacion': solicitud.fechaCreacion.toIso8601String(),
      'resuelta': solicitud.resuelta ? 1 : 0,
    });
  }

  Future<void> actualizarEstado(
    String solicitudId, 
    EstadoSolicitud nuevoEstado, {
    String? notasTecnico,
    String? tecnicoAsignadoId,
    String? tecnicoAsignadoNombre,
  }) async {
    final id = int.parse(solicitudId.replaceAll('SOL-', ''));
    
    final solicitudes = await _databaseService.getSolicitudes();
    final solicitudActual = solicitudes.firstWhere((s) => s['id'] == id);
    
    if (solicitudActual['resuelta'] == 1) {
      return;
    }

    await _databaseService.updateSolicitud(id, {
      'estado': _getStringFromEstado(nuevoEstado),
      'notas_tecnico': notasTecnico ?? solicitudActual['notas_tecnico'],
      'tecnico_asignado_id': tecnicoAsignadoId ?? solicitudActual['tecnico_asignado_id'],
      'tecnico_asignado_nombre': tecnicoAsignadoNombre ?? solicitudActual['tecnico_asignado_nombre'],
      'resuelta': nuevoEstado == EstadoSolicitud.resuelto ? 1 : 0,
      'fecha_resolucion': nuevoEstado == EstadoSolicitud.resuelto 
          ? DateTime.now().toIso8601String() 
          : null,
    });
  }

  Future<void> asignarTecnico(String solicitudId, String tecnicoId, String tecnicoNombre) async {
    final id = int.parse(solicitudId.replaceAll('SOL-', ''));
    await _databaseService.updateSolicitud(id, {
      'tecnico_asignado_id': int.parse(tecnicoId),
      'tecnico_asignado_nombre': tecnicoNombre,
      'estado': 'enProceso',
    });
  }

  Future<void> eliminarSolicitud(String solicitudId) async {
    final id = int.parse(solicitudId.replaceAll('SOL-', ''));
    await _databaseService.deleteSolicitud(id);
  }

  Future<void> editarSolicitud(SolicitudModel solicitud) async {
    final id = int.parse(solicitud.id.replaceAll('SOL-', ''));
    await _databaseService.updateSolicitud(id, {
      'usuario_nombre': solicitud.usuarioNombre,
      'usuario_area': solicitud.usuarioArea,
      'usuario_cargo': solicitud.usuarioCargo,
      'tipo_problema': _getStringFromTipo(solicitud.tipoProblema),
      'subtipo': solicitud.subtipo,
      'descripcion': solicitud.descripcion,
      'estado': _getStringFromEstado(solicitud.estado),
    });
  }

  Future<Map<String, int>> getEstadisticas() async {
    return await _databaseService.getEstadisticas();
  }

  Future<Map<String, int>> getEstadisticasPorTipo() async {
    final solicitudes = await _databaseService.getSolicitudes();
    return {
      'software': solicitudes.where((s) => s['tipo_problema'] == 'software').length,
      'redes': solicitudes.where((s) => s['tipo_problema'] == 'redes').length,
      'hardware': solicitudes.where((s) => s['tipo_problema'] == 'hardware').length,
    };
  }
}
