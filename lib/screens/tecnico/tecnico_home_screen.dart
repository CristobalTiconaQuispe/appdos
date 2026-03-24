import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/solicitud_service.dart';
import '../../models/solicitud_model.dart';
import '../../models/user_model.dart';
import '../../widgets/solicitud_card.dart';
import '../welcome_screen.dart';

class TecnicoHomeScreen extends StatefulWidget {
  const TecnicoHomeScreen({super.key});

  @override
  State<TecnicoHomeScreen> createState() => _TecnicoHomeScreenState();
}

class _TecnicoHomeScreenState extends State<TecnicoHomeScreen> {
  final AuthService _authService = AuthService();
  final SolicitudService _solicitudService = SolicitudService();
  List<SolicitudModel> _solicitudes = [];
  EstadoSolicitud? _filtroEstado;

  @override
  void initState() {
    super.initState();
    _loadSolicitudes();
  }

  void _loadSolicitudes() async {
    final usuario = _authService.usuarioActual;
    if (usuario != null && usuario.esTecnico) {
      List<SolicitudModel> solicitudes;
      if (_filtroEstado != null) {
        final porTipo = await _solicitudService.getSolicitudesTecnico(usuario.especialidad);
        solicitudes = porTipo.where((s) => s.estado == _filtroEstado).toList();
      } else {
        solicitudes = await _solicitudService.getSolicitudesTecnico(usuario.especialidad);
      }
      setState(() {
        _solicitudes = solicitudes;
      });
    }
  }

  void _logout() {
    _authService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  void _cambiarEstado(SolicitudModel solicitud, EstadoSolicitud nuevoEstado) {
    if (solicitud.resuelta) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esta solicitud ya está resuelta y no se puede modificar'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final notasController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar estado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Cambiar estado a "${_getEstadoTexto(nuevoEstado)}"?'),
            if (nuevoEstado == EstadoSolicitud.resuelto || nuevoEstado == EstadoSolicitud.enProceso) ...[
              const SizedBox(height: 16),
              TextField(
                controller: notasController,
                decoration: const InputDecoration(
                  labelText: 'Notas (opcional)',
                  hintText: 'Agrega una nota...',
                ),
                maxLines: 3,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final usuario = _authService.usuarioActual;
              _solicitudService.actualizarEstado(
                solicitud.id,
                nuevoEstado,
                notasTecnico: notasController.text.isNotEmpty ? notasController.text : null,
                tecnicoAsignadoId: usuario?.id,
                tecnicoAsignadoNombre: usuario?.nombre,
              );
              Navigator.pop(context);
              _loadSolicitudes();
              
              String mensaje = nuevoEstado == EstadoSolicitud.resuelto 
                  ? 'Solicitud resuelta y sellada. Datos guardados automáticamente.' 
                  : 'Estado actualizado a "${_getEstadoTexto(nuevoEstado)}"';
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(mensaje),
                  backgroundColor: nuevoEstado == EstadoSolicitud.resuelto 
                      ? AppTheme.successColor 
                      : AppTheme.primaryColor,
                ),
              );
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  String _getEstadoTexto(EstadoSolicitud estado) {
    switch (estado) {
      case EstadoSolicitud.pendiente:
        return 'Pendiente';
      case EstadoSolicitud.enProceso:
        return 'En Proceso';
      case EstadoSolicitud.resuelto:
        return 'Resuelto';
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = _authService.usuarioActual;
    final titulo = usuario?.especialidadTexto ?? 'Técnico';

    return Scaffold(
      appBar: AppBar(
        title: Text('Técnico de $titulo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFiltros(),
          Expanded(
            child: _solicitudes.isEmpty
                ? _buildEmptyState()
                : _buildListaSolicitudes(),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltros() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(null, 'Todas'),
            const SizedBox(width: 8),
            _buildFilterChip(EstadoSolicitud.pendiente, 'Pendientes'),
            const SizedBox(width: 8),
            _buildFilterChip(EstadoSolicitud.enProceso, 'En Proceso'),
            const SizedBox(width: 8),
            _buildFilterChip(EstadoSolicitud.resuelto, 'Resueltas'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(EstadoSolicitud? estado, String label) {
    final isSelected = _filtroEstado == estado;
    Color chipColor = AppTheme.primaryColor;
    
    if (estado == EstadoSolicitud.pendiente) {
      chipColor = AppTheme.warningColor;
    } else if (estado == EstadoSolicitud.enProceso) {
      chipColor = AppTheme.primaryColor;
    } else if (estado == EstadoSolicitud.resuelto) {
      chipColor = AppTheme.successColor;
    }

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filtroEstado = selected ? estado : null;
        });
        _loadSolicitudes();
      },
      selectedColor: chipColor.withValues(alpha: 0.2),
      checkmarkColor: chipColor,
      labelStyle: TextStyle(
        color: isSelected ? chipColor : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 80,
            color: AppTheme.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No hay solicitudes',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No hay solicitudes con este filtro',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildListaSolicitudes() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      itemCount: _solicitudes.length,
      itemBuilder: (context, index) {
        final solicitud = _solicitudes[index];
        return Column(
          children: [
            SolicitudCard(
              solicitud: solicitud,
              showUsuario: true,
              showTecnico: true,
              onTap: () => _showDetalleYAcciones(solicitud),
            ),
          ],
        );
      },
    );
  }

  void _showDetalleYAcciones(SolicitudModel solicitud) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Solicitud ${solicitud.id}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    _buildEstadoBadge(solicitud),
                  ],
                ),
                const SizedBox(height: 24),
                _buildDetalleItem('Usuario', solicitud.usuarioNombre),
                _buildDetalleItem('Área', solicitud.usuarioArea),
                _buildDetalleItem('Cargo', solicitud.usuarioCargo),
                _buildDetalleItem('Tipo', solicitud.tipoProblemaTexto),
                _buildDetalleItem('Subtipo', solicitud.subtipo),
                const SizedBox(height: 16),
                Text(
                  'Descripción',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  solicitud.descripcion,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (solicitud.notasTecnico != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Notas anteriores',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    solicitud.notasTecnico!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (!solicitud.resuelta) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Cambiar estado:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (solicitud.estado != EstadoSolicitud.pendiente)
                        Expanded(
                          child: _buildEstadoButton(
                            solicitud,
                            EstadoSolicitud.pendiente,
                            Icons.hourglass_empty,
                            'Pendiente',
                            AppTheme.warningColor,
                          ),
                        ),
                      if (solicitud.estado != EstadoSolicitud.enProceso) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildEstadoButton(
                            solicitud,
                            EstadoSolicitud.enProceso,
                            Icons.autorenew,
                            'En proceso',
                            AppTheme.primaryColor,
                          ),
                        ),
                      ],
                      if (solicitud.estado != EstadoSolicitud.resuelto) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildEstadoButton(
                            solicitud,
                            EstadoSolicitud.resuelto,
                            Icons.check_circle,
                            'Resuelto',
                            AppTheme.successColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock, color: AppTheme.successColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Esta solicitud está resuelta y sellada. No se puede modificar.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.successColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetalleItem(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstadoBadge(SolicitudModel solicitud) {
    Color color;
    if (solicitud.resuelta) {
      color = AppTheme.successColor;
    } else {
      switch (solicitud.estado) {
        case EstadoSolicitud.pendiente:
          color = AppTheme.warningColor;
          break;
        case EstadoSolicitud.enProceso:
          color = AppTheme.primaryColor;
          break;
        case EstadoSolicitud.resuelto:
          color = AppTheme.successColor;
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        solicitud.estadoTexto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildEstadoButton(SolicitudModel solicitud, EstadoSolicitud estado, IconData icon, String label, Color color) {
    return ElevatedButton.icon(
      onPressed: () => _cambiarEstado(solicitud, estado),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }
}
