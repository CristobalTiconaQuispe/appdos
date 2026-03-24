import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/solicitud_service.dart';
import '../../models/solicitud_model.dart';
import '../../widgets/custom_input.dart';
import '../../widgets/custom_dropdown.dart';
import '../../widgets/custom_button.dart';

class NuevaSolicitudScreen extends StatefulWidget {
  const NuevaSolicitudScreen({super.key});

  @override
  State<NuevaSolicitudScreen> createState() => _NuevaSolicitudScreenState();
}

class _NuevaSolicitudScreenState extends State<NuevaSolicitudScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  
  TipoProblema? _tipoProblema;
  String? _subtipo;
  String? _area;
  String? _cargo;
  bool _isLoading = false;

  final AuthService _authService = AuthService();
  final SolicitudService _solicitudService = SolicitudService();

  final List<String> _areas = [
    'Contabilidad',
    'Recursos Humanos',
    'Ventas',
    'Marketing',
    'TI',
    'Legal',
    'Operaciones',
    'Atención al Cliente',
  ];

  final List<String> _cargos = [
    'Gerente',
    'Subgerente',
    'Jefe de Área',
    'Analista',
    'Asistente',
    'Contador',
    'Técnico',
    'Secretario',
    'Otro',
  ];

  @override
  void initState() {
    super.initState();
    final usuario = _authService.usuarioActual;
    if (usuario != null) {
      _area = usuario.area;
      _cargo = usuario.cargo;
    }
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    super.dispose();
  }

  List<String> get _subtipos {
    switch (_tipoProblema) {
      case TipoProblema.software:
        return ['Windows', 'macOS', 'Linux', 'Aplicaciones', 'Antivirus', 'Office', 'Otro'];
      case TipoProblema.redes:
        return ['WiFi', 'Cableado', 'VPN', 'Correo', 'Servidor', 'Otro'];
      case TipoProblema.hardware:
        return ['Impresora', 'Computadora', 'Teclado', 'Mouse', 'Pantalla', 'Otro'];
      default:
        return [];
    }
  }

  Future<void> _enviarSolicitud() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tipoProblema == null || _subtipo == null || _area == null || _cargo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    final usuario = _authService.usuarioActual!;
    final solicitud = SolicitudModel(
      id: 'SOL-${DateTime.now().millisecondsSinceEpoch}',
      usuarioId: usuario.id,
      usuarioNombre: usuario.nombre,
      usuarioArea: usuario.area,
      usuarioCargo: usuario.cargo,
      tipoProblema: _tipoProblema!,
      subtipo: _subtipo!,
      descripcion: _descripcionController.text,
      estado: EstadoSolicitud.pendiente,
      fechaCreacion: DateTime.now(),
    );

    _solicitudService.agregarSolicitud(solicitud);

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud enviada exitosamente'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Solicitud'),
        automaticallyImplyLeading: _esNavigacionPrincipal(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildTipoProblema(),
              const SizedBox(height: 16),
              if (_tipoProblema != null) ...[
                CustomDropdown<String>(
                  label: 'Subtipo',
                  hint: 'Selecciona el subtipo',
                  prefixIcon: Icons.category_outlined,
                  value: _subtipo,
                  items: _subtipos.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (value) {
                    setState(() {
                      _subtipo = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
              ],
              CustomDropdown<String>(
                label: 'Área',
                hint: 'Selecciona tu área',
                prefixIcon: Icons.business_outlined,
                value: _area,
                items: _areas.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (value) {
                  setState(() {
                    _area = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              CustomDropdown<String>(
                label: 'Cargo',
                hint: 'Selecciona tu cargo',
                prefixIcon: Icons.work_outline,
                value: _cargo,
                items: _cargos.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (value) {
                  setState(() {
                    _cargo = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              CustomInput(
                controller: _descripcionController,
                label: 'Descripción del problema',
                hint: 'Describe detalladamente el problema que presentas',
                prefixIcon: Icons.description_outlined,
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor describe el problema';
                  }
                  if (value.length < 10) {
                    return 'La descripción debe tener al menos 10 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Enviar solicitud',
                  icon: Icons.send,
                  isLoading: _isLoading,
                  onPressed: _enviarSolicitud,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _esNavigacionPrincipal() {
    return false;
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.add_circle_outline,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nueva Solicitud de Soporte',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Completa el formulario para recibir asistencia técnica',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipoProblema() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tipo de problema',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTipoButton(
                TipoProblema.software,
                Icons.computer,
                'Software',
                AppTheme.softwareColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTipoButton(
                TipoProblema.redes,
                Icons.wifi,
                'Redes',
                AppTheme.redesColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTipoButton(
                TipoProblema.hardware,
                Icons.devices,
                'Hardware',
                AppTheme.hardwareColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTipoButton(TipoProblema tipo, IconData icon, String label, Color color) {
    final isSelected = _tipoProblema == tipo;

    return GestureDetector(
      onTap: () {
        setState(() {
          _tipoProblema = tipo;
          _subtipo = null;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppTheme.dividerColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? color : AppTheme.textSecondary,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
