enum TipoProblema { software, redes, hardware }

enum EstadoSolicitud { pendiente, enProceso, resuelto }

class SolicitudModel {
  final String id;
  final String usuarioId;
  final String usuarioNombre;
  final String usuarioArea;
  final String usuarioCargo;
  final TipoProblema tipoProblema;
  final String subtipo;
  final String descripcion;
  final EstadoSolicitud estado;
  final DateTime fechaCreacion;
  String? tecnicoAsignadoId;
  String? tecnicoAsignadoNombre;
  String? notasTecnico;
  DateTime? fechaResolucion;
  bool resuelta;

  SolicitudModel({
    required this.id,
    required this.usuarioId,
    required this.usuarioNombre,
    required this.usuarioArea,
    required this.usuarioCargo,
    required this.tipoProblema,
    required this.subtipo,
    required this.descripcion,
    required this.estado,
    required this.fechaCreacion,
    this.tecnicoAsignadoId,
    this.tecnicoAsignadoNombre,
    this.notasTecnico,
    this.fechaResolucion,
    this.resuelta = false,
  });

  String get tipoProblemaTexto {
    switch (tipoProblema) {
      case TipoProblema.software:
        return 'Software';
      case TipoProblema.redes:
        return 'Redes';
      case TipoProblema.hardware:
        return 'Hardware';
    }
  }

  String get estadoTexto {
    switch (estado) {
      case EstadoSolicitud.pendiente:
        return 'Pendiente';
      case EstadoSolicitud.enProceso:
        return 'En Proceso';
      case EstadoSolicitud.resuelto:
        return 'Resuelto';
    }
  }

  String get subtipoSoftware {
    return 'Windows, macOS, Linux, Aplicaciones, Antivirus, Office';
  }

  String get subtipoRedes {
    return 'WiFi, Cableado, VPN, Correo, Servidor';
  }

  String get subtipoHardware {
    return 'Impresora, Computadora, Teclado, Mouse, Pantalla';
  }

  SolicitudModel copyWith({
    String? id,
    String? usuarioId,
    String? usuarioNombre,
    String? usuarioArea,
    String? usuarioCargo,
    TipoProblema? tipoProblema,
    String? subtipo,
    String? descripcion,
    EstadoSolicitud? estado,
    DateTime? fechaCreacion,
    String? tecnicoAsignadoId,
    String? tecnicoAsignadoNombre,
    String? notasTecnico,
    DateTime? fechaResolucion,
    bool? resuelta,
  }) {
    return SolicitudModel(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      usuarioNombre: usuarioNombre ?? this.usuarioNombre,
      usuarioArea: usuarioArea ?? this.usuarioArea,
      usuarioCargo: usuarioCargo ?? this.usuarioCargo,
      tipoProblema: tipoProblema ?? this.tipoProblema,
      subtipo: subtipo ?? this.subtipo,
      descripcion: descripcion ?? this.descripcion,
      estado: estado ?? this.estado,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      tecnicoAsignadoId: tecnicoAsignadoId ?? this.tecnicoAsignadoId,
      tecnicoAsignadoNombre: tecnicoAsignadoNombre ?? this.tecnicoAsignadoNombre,
      notasTecnico: notasTecnico ?? this.notasTecnico,
      fechaResolucion: fechaResolucion ?? this.fechaResolucion,
      resuelta: resuelta ?? this.resuelta,
    );
  }
}
