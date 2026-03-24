import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/solicitud_model.dart';

class SolicitudCard extends StatelessWidget {
  final SolicitudModel solicitud;
  final VoidCallback? onTap;
  final bool showUsuario;
  final bool showTecnico;

  const SolicitudCard({
    super.key,
    required this.solicitud,
    this.onTap,
    this.showUsuario = true,
    this.showTecnico = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTipoProblema(),
                  _buildEstado(),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                solicitud.descripcion,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    _formatFecha(solicitud.fechaCreacion),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Icon(Icons.tag, size: 14, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    solicitud.id,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (showUsuario) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.person, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${solicitud.usuarioNombre} - ${solicitud.usuarioArea}',
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              if (showTecnico && solicitud.tecnicoAsignadoNombre != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.build, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Técnico: ${solicitud.tecnicoAsignadoNombre}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipoProblema() {
    IconData icon;
    Color color;

    switch (solicitud.tipoProblema) {
      case TipoProblema.software:
        icon = Icons.computer;
        color = AppTheme.softwareColor;
        break;
      case TipoProblema.redes:
        icon = Icons.wifi;
        color = AppTheme.redesColor;
        break;
      case TipoProblema.hardware:
        icon = Icons.devices;
        color = AppTheme.hardwareColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            solicitud.tipoProblemaTexto,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstado() {
    Color color;
    IconData icon;

    switch (solicitud.estado) {
      case EstadoSolicitud.pendiente:
        color = AppTheme.warningColor;
        icon = Icons.hourglass_empty;
        break;
      case EstadoSolicitud.enProceso:
        color = AppTheme.primaryColor;
        icon = Icons.autorenew;
        break;
      case EstadoSolicitud.resuelto:
        color = AppTheme.successColor;
        icon = Icons.check_circle;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            solicitud.estadoTexto,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatFecha(DateTime fecha) {
    final now = DateTime.now();
    final diferencia = now.difference(fecha);

    if (diferencia.inDays == 0) {
      if (diferencia.inHours == 0) {
        return 'Hace ${diferencia.inMinutes} min';
      }
      return 'Hace ${diferencia.inHours} horas';
    } else if (diferencia.inDays == 1) {
      return 'Ayer';
    } else if (diferencia.inDays < 7) {
      return 'Hace ${diferencia.inDays} días';
    } else {
      return '${fecha.day}/${fecha.month}/${fecha.year}';
    }
  }
}
