import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/solicitud_service.dart';
import '../../models/solicitud_model.dart';
import '../../models/user_model.dart';
import '../../widgets/solicitud_card.dart';
import '../../widgets/stat_card.dart';
import '../welcome_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final SolicitudService _solicitudService = SolicitudService();
  late TabController _tabController;
  List<SolicitudModel> _solicitudes = [];
  List<UserModel> _usuarios = [];
  Map<String, int> _estadisticas = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadData() async {
    final solicitudes = await _solicitudService.getAllSolicitudes();
    final usuarios = await _authService.getAllUsers();
    final estadisticas = await _solicitudService.getEstadisticas();
    setState(() {
      _solicitudes = solicitudes;
      _usuarios = usuarios;
      _estadisticas = estadisticas;
    });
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
        title: Text('Admin - ${usuario?.nombre.split(' ').first ?? "Usuario"}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
            Tab(icon: Icon(Icons.list_alt), text: 'Solicitudes'),
            Tab(icon: Icon(Icons.people), text: 'Usuarios'),
            Tab(icon: Icon(Icons.admin_panel_settings), text: 'Gestión'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDashboard(),
          _buildSolicitudes(),
          _buildUsuarios(),
          _buildGestion(),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resumen General',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: isMobile ? 2 : 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: isMobile ? 1.0 : 1.2,
                children: [
                  StatCard(
                    title: 'Total',
                    value: _estadisticas['total'].toString(),
                    icon: Icons.assignment,
                    color: AppTheme.primaryColor,
                  ),
                  StatCard(
                    title: 'Pendientes',
                    value: _estadisticas['pendiente'].toString(),
                    icon: Icons.hourglass_empty,
                    color: AppTheme.warningColor,
                  ),
                  StatCard(
                    title: 'En Proceso',
                    value: _estadisticas['enProceso'].toString(),
                    icon: Icons.autorenew,
                    color: AppTheme.accentColor,
                  ),
                  StatCard(
                    title: 'Resueltas',
                    value: _estadisticas['resuelto'].toString(),
                    icon: Icons.check_circle,
                    color: AppTheme.successColor,
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildReportes(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReportes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reportes',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildReporteItem(
                  'Reporte de solicitudes por área',
                  Icons.bar_chart,
                  () => _showReportDialog('Reporte por Área'),
                ),
                const Divider(),
                _buildReporteItem(
                  'Reporte de tiempo de resolución',
                  Icons.timer,
                  () => _showReportDialog('Reporte de Tiempos'),
                ),
                const Divider(),
                _buildReporteItem(
                  'Reporte de problemas frecuentes',
                  Icons.pie_chart,
                  () => _showReportDialog('Problemas Frecuentes'),
                ),
                const Divider(),
                _buildReporteItem(
                  'Exportar a PDF',
                  Icons.picture_as_pdf,
                  () => _showReportDialog('Exportar PDF'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReporteItem(String titulo, IconData icono, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icono, color: AppTheme.primaryColor),
      ),
      title: Text(titulo),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showReportDialog(String titulo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.construction,
              size: 60,
              color: AppTheme.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Esta función está en desarrollo',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSolicitudes() {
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
              'No hay solicitudes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8),
      itemCount: _solicitudes.length,
      itemBuilder: (context, index) {
        final solicitud = _solicitudes[index];
        return SolicitudCard(
          solicitud: solicitud,
          showUsuario: true,
          showTecnico: true,
          onTap: () => _showDetalleSolicitud(solicitud),
        );
      },
    );
  }

  Widget _buildUsuarios() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _usuarios.length,
      itemBuilder: (context, index) {
        final usuario = _usuarios[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getColorForRole(usuario.rol),
              child: Text(
                usuario.nombre[0],
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(usuario.nombre),
            subtitle: Text('${usuario.rolTexto} - ${usuario.area}'),
            trailing: _buildBadgeRole(usuario.rol),
          ),
        );
      },
    );
  }

  Color _getColorForRole(UserRole rol) {
    if (rol == UserRole.admin) return AppTheme.primaryColor;
    if (rol == UserRole.tecnicoRedes || rol == UserRole.tecnicoHardware || rol == UserRole.tecnicoSoftware) return AppTheme.accentColor;
    return AppTheme.successColor;
  }

  Widget _buildBadgeRole(UserRole rol) {
    Color color = _getColorForRole(rol);
    String texto;
    
    switch (rol) {
      case UserRole.admin:
        texto = 'Admin';
        break;
      case UserRole.tecnicoRedes:
        texto = 'Técnico Redes';
        break;
      case UserRole.tecnicoHardware:
        texto = 'Técnico Hardware';
        break;
      case UserRole.tecnicoSoftware:
        texto = 'Técnico Software';
        break;
      case UserRole.usuario:
        texto = 'Usuario';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showDetalleSolicitud(SolicitudModel solicitud) {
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
          return StatefulBuilder(
            builder: (context, setModalState) {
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
                    if (solicitud.tecnicoAsignadoNombre != null) ...[
                      const SizedBox(height: 16),
                      _buildDetalleItem('Técnico', solicitud.tecnicoAsignadoNombre!),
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
                              child: _buildEstadoButtonAdmin(
                                solicitud,
                                EstadoSolicitud.pendiente,
                                Icons.hourglass_empty,
                                'Pendiente',
                                AppTheme.warningColor,
                                setModalState,
                              ),
                            ),
                          if (solicitud.estado != EstadoSolicitud.enProceso) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildEstadoButtonAdmin(
                                solicitud,
                                EstadoSolicitud.enProceso,
                                Icons.autorenew,
                                'En proceso',
                                AppTheme.primaryColor,
                                setModalState,
                              ),
                            ),
                          ],
                          if (solicitud.estado != EstadoSolicitud.resuelto) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildEstadoButtonAdmin(
                                solicitud,
                                EstadoSolicitud.resuelto,
                                Icons.check_circle,
                                'Resuelto',
                                AppTheme.successColor,
                                setModalState,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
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
            width: 100,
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

  Widget _buildEstadoButtonAdmin(SolicitudModel solicitud, EstadoSolicitud estado, IconData icon, String label, Color color, void Function(void Function()) setModalState) {
    return ElevatedButton.icon(
      onPressed: () {
        final notasController = TextEditingController();
        showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text('Cambiar a $label'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('¿Cambiar estado a "$label"?'),
                const SizedBox(height: 16),
                TextField(
                  controller: notasController,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                    hintText: 'Agregar una nota...',
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  _solicitudService.actualizarEstado(
                    solicitud.id,
                    estado,
                    notasTecnico: notasController.text.isNotEmpty ? notasController.text : null,
                  );
                  Navigator.pop(dialogContext);
                  _loadData();
                  setModalState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(estado == EstadoSolicitud.resuelto 
                          ? 'Solicitud resuelta y sellada' 
                          : 'Estado actualizado a "$label"'),
                      backgroundColor: estado == EstadoSolicitud.resuelto 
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
      },
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  Widget _buildGestion() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gestión del Sistema',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          _buildGestionCard(
            'Crear Nuevo Usuario',
            'Agregar un nuevo usuario al sistema',
            Icons.person_add,
            AppTheme.primaryColor,
            () => _showCrearUsuarioDialog(),
          ),
          const SizedBox(height: 12),
          _buildGestionCard(
            'Crear Nuevo Técnico',
            'Agregar un técnico (Redes, Hardware o Software)',
            Icons.engineering,
            AppTheme.accentColor,
            () => _showCrearTecnicoDialog(),
          ),
          const SizedBox(height: 12),
          _buildGestionCard(
            'Ver Técnicos',
            'Ver lista de técnicos disponibles',
            Icons.people_alt,
            AppTheme.successColor,
            () => _showVerTecnicosDialog(),
          ),
          const SizedBox(height: 32),
          Text(
            'Gestión de Solicitudes',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _buildGestionCard(
            'Editar Solicitud',
            'Modificar una solicitud existente',
            Icons.edit_note,
            AppTheme.warningColor,
            () => _showEditarSolicitudDialog(),
          ),
          const SizedBox(height: 12),
          _buildGestionCard(
            'Eliminar Solicitud',
            'Eliminar una solicitud del sistema',
            Icons.delete_forever,
            AppTheme.errorColor,
            () => _showEliminarSolicitudDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildGestionCard(String titulo, String subtitle, IconData icono, Color color, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icono, color: color),
        ),
        title: Text(titulo),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _showCrearUsuarioDialog() {
    final nombreController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String areaSeleccionada = 'Contabilidad';
    String cargoSeleccionado = 'Analista';

    final areas = ['Contabilidad', 'Recursos Humanos', 'Ventas', 'Marketing', 'TI', 'Legal', 'Operaciones', 'Atención al Cliente'];
    final cargos = ['Gerente', 'Subgerente', 'Jefe de Área', 'Analista', 'Asistente', 'Contador', 'Técnico', 'Secretario', 'Otro'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Crear Nuevo Usuario'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre completo'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: areaSeleccionada,
                  items: areas.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (value) => setDialogState(() => areaSeleccionada = value!),
                  decoration: const InputDecoration(labelText: 'Área'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: cargoSeleccionado,
                  items: cargos.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (value) => setDialogState(() => cargoSeleccionado = value!),
                  decoration: const InputDecoration(labelText: 'Cargo'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nombreController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor complete todos los campos')),
                  );
                  return;
                }
                
                final nuevoUsuario = UserModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  email: emailController.text,
                  password: passwordController.text,
                  nombre: nombreController.text,
                  area: areaSeleccionada,
                  cargo: cargoSeleccionado,
                  rol: UserRole.usuario,
                );
                
                _authService.agregarUsuario(nuevoUsuario);
                _loadData();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Usuario creado exitosamente'), backgroundColor: AppTheme.successColor),
                );
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCrearTecnicoDialog() {
    final nombreController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    EspecialidadTecnico especialidadSeleccionada = EspecialidadTecnico.redes;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Crear Nuevo Técnico'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre completo'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<EspecialidadTecnico>(
                  value: especialidadSeleccionada,
                  items: [
                    const DropdownMenuItem(value: EspecialidadTecnico.redes, child: Text('Redes')),
                    const DropdownMenuItem(value: EspecialidadTecnico.hardware, child: Text('Hardware')),
                    const DropdownMenuItem(value: EspecialidadTecnico.software, child: Text('Software')),
                  ],
                  onChanged: (value) => setDialogState(() => especialidadSeleccionada = value!),
                  decoration: const InputDecoration(labelText: 'Especialidad'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nombreController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor complete todos los campos')),
                  );
                  return;
                }
                
                UserRole rol;
                switch (especialidadSeleccionada) {
                  case EspecialidadTecnico.redes:
                    rol = UserRole.tecnicoRedes;
                    break;
                  case EspecialidadTecnico.hardware:
                    rol = UserRole.tecnicoHardware;
                    break;
                  case EspecialidadTecnico.software:
                    rol = UserRole.tecnicoSoftware;
                    break;
                  default:
                    rol = UserRole.tecnicoSoftware;
                }
                
                final nuevoTecnico = UserModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  email: emailController.text,
                  password: passwordController.text,
                  nombre: nombreController.text,
                  area: 'TI',
                  cargo: 'Técnico de ${especialidadSeleccionada.name}',
                  rol: rol,
                  especialidad: especialidadSeleccionada,
                );
                
                _authService.agregarUsuario(nuevoTecnico);
                _loadData();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Técnico creado exitosamente'), backgroundColor: AppTheme.successColor),
                );
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );
  }

  void _showVerTecnicosDialog() async {
    final tecnicos = await _authService.getTecnicos();
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lista de Técnicos'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: tecnicos.length,
            itemBuilder: (context, index) {
              final tecnico = tecnicos[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.accentColor,
                  child: Text(tecnico.nombre[0], style: const TextStyle(color: Colors.white)),
                ),
                title: Text(tecnico.nombre),
                subtitle: Text('${tecnico.especialidadTexto} - ${tecnico.area}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Eliminar Técnico'),
                        content: Text('¿Eliminar a ${tecnico.nombre}?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancelar'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
                            onPressed: () {
                              _authService.eliminarUsuario(tecnico.id);
                              _loadData();
                              Navigator.pop(ctx);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Técnico eliminado'), backgroundColor: AppTheme.successColor),
                              );
                            },
                            child: const Text('Eliminar'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showEditarSolicitudDialog() {
    if (_solicitudes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay solicitudes para editar')),
      );
      return;
    }

    SolicitudModel? solicitudSeleccionada = _solicitudes.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Editar Solicitud'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<SolicitudModel>(
                  value: solicitudSeleccionada,
                  items: _solicitudes.map((s) => DropdownMenuItem(
                    value: s,
                    child: Text('${s.id} - ${s.tipoProblemaTexto}'),
                  )).toList(),
                  onChanged: (value) => setDialogState(() => solicitudSeleccionada = value),
                  decoration: const InputDecoration(labelText: 'Seleccionar Solicitud'),
                ),
                const SizedBox(height: 16),
                if (solicitudSeleccionada != null) ...[
                  Text('Usuario: ${solicitudSeleccionada!.usuarioNombre}'),
                  Text('Área: ${solicitudSeleccionada!.usuarioArea}'),
                  Text('Cargo: ${solicitudSeleccionada!.usuarioCargo}'),
                  Text('Tipo: ${solicitudSeleccionada!.tipoProblemaTexto}'),
                  Text('Descripción: ${solicitudSeleccionada!.descripcion}'),
                  Text('Estado: ${solicitudSeleccionada!.estadoTexto}'),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            if (solicitudSeleccionada != null)
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showCambiarEstadoAdmin(solicitudSeleccionada!);
                },
                child: const Text('Cambiar Estado'),
              ),
          ],
        ),
      ),
    );
  }

  void _showCambiarEstadoAdmin(SolicitudModel solicitud) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar Estado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Pendiente'),
              onTap: () => _actualizarEstadoAdmin(solicitud, EstadoSolicitud.pendiente),
            ),
            ListTile(
              title: const Text('En Proceso'),
              onTap: () => _actualizarEstadoAdmin(solicitud, EstadoSolicitud.enProceso),
            ),
            ListTile(
              title: const Text('Resuelto'),
              onTap: () => _actualizarEstadoAdmin(solicitud, EstadoSolicitud.resuelto),
            ),
          ],
        ),
      ),
    );
  }

  void _actualizarEstadoAdmin(SolicitudModel solicitud, EstadoSolicitud nuevoEstado) {
    _solicitudService.actualizarEstado(solicitud.id, nuevoEstado);
    _loadData();
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Estado actualizado'), backgroundColor: AppTheme.successColor),
    );
  }

  void _showEliminarSolicitudDialog() {
    if (_solicitudes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay solicitudes para eliminar')),
      );
      return;
    }

    SolicitudModel? solicitudSeleccionada = _solicitudes.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Eliminar Solicitud'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<SolicitudModel>(
                  value: solicitudSeleccionada,
                  items: _solicitudes.map((s) => DropdownMenuItem(
                    value: s,
                    child: Text('${s.id} - ${s.tipoProblemaTexto}'),
                  )).toList(),
                  onChanged: (value) => setDialogState(() => solicitudSeleccionada = value),
                  decoration: const InputDecoration(labelText: 'Seleccionar Solicitud'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
              onPressed: () {
                _solicitudService.eliminarSolicitud(solicitudSeleccionada!.id);
                _loadData();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Solicitud eliminada'), backgroundColor: AppTheme.successColor),
                );
              },
              child: const Text('Eliminar'),
            ),
          ],
        ),
      ),
    );
  }
}
