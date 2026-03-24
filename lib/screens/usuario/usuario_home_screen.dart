import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/solicitud_service.dart';
import '../../models/solicitud_model.dart';
import '../../widgets/solicitud_card.dart';
import '../welcome_screen.dart';
import 'nueva_solicitud_screen.dart';

class UsuarioHomeScreen extends StatefulWidget {
  const UsuarioHomeScreen({super.key});

  @override
  State<UsuarioHomeScreen> createState() => _UsuarioHomeScreenState();
}

class _UsuarioHomeScreenState extends State<UsuarioHomeScreen> {
  final AuthService _authService = AuthService();
  final SolicitudService _solicitudService = SolicitudService();
  List<SolicitudModel> _solicitudes = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadSolicitudes();
  }

  void _loadSolicitudes() async {
    final usuario = _authService.usuarioActual;
    if (usuario != null) {
      final solicitudes = await _solicitudService.getSolicitudesByUser(usuario.id);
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

  @override
  Widget build(BuildContext context) {
    final usuario = _authService.usuarioActual;

    return Scaffold(
      appBar: AppBar(
        title: Text('Hola, ${usuario?.nombre.split(' ').first ?? "Usuario"}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildMisSolicitudes() : _buildNuevaSolicitud(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NuevaSolicitudScreen(),
                  ),
                );
                if (result == true) {
                  _loadSolicitudes();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Nueva solicitud'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Mis solicitudes',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Nueva solicitud',
          ),
        ],
      ),
    );
  }

  Widget _buildMisSolicitudes() {
    if (_solicitudes.isEmpty) {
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
              'No tienes solicitudes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Crea una nueva solicitud de ayuda',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: _solicitudes.length,
      itemBuilder: (context, index) {
        final solicitud = _solicitudes[index];
        return SolicitudCard(
          solicitud: solicitud,
          onTap: () => _showDetalleSolicitud(solicitud),
        );
      },
    );
  }

  Widget _buildNuevaSolicitud() {
    return const NuevaSolicitudScreen();
  }

  void _showDetalleSolicitud(SolicitudModel solicitud) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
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
                _buildDetalleItem('Tipo de problema', solicitud.tipoProblemaTexto),
                _buildDetalleItem('Subtipo', solicitud.subtipo),
                _buildDetalleItem('Área', solicitud.usuarioArea),
                _buildDetalleItem('Cargo', solicitud.usuarioCargo),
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
                if (solicitud.tecnicoAsignadoNombre != null) ...[
                  const SizedBox(height: 16),
                  _buildDetalleItem('Técnico asignado', solicitud.tecnicoAsignadoNombre!),
                ],
                if (solicitud.notasTecnico != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Notas del técnico',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    solicitud.notasTecnico!,
                    style: Theme.of(context).textTheme.bodyMedium,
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
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
    final estado = solicitud.estado;
    Color color;
    switch (estado) {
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
}
