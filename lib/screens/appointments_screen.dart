import 'package:flutter/material.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Appointment> _appointments = [];
  bool _loading = true;
  String? _error;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _loadAppointments();
    }
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // getAll() already returns the bookings in the variant's order.
      final list = await ServiceScope.of(context).store.getAll();
      if (!mounted) return;
      setState(() {
        _appointments = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load appointments.';
        _loading = false;
      });
    }
  }

  Future<void> _deleteAppointment(Appointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete booking'),
        content: Text(
          'Delete the booking with ${appointment.doctorName} '
          'on ${appointment.date} at ${appointment.time}?',
        ),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    // null means the dialog was dismissed by tapping outside it.
    if (confirmed != true || !mounted) return;

    try {
      await ServiceScope.of(context).store.delete(appointment.id!);
      if (!mounted) return;
      await _loadAppointments();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete the booking.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My appointments')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadAppointments,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_appointments.isEmpty) {
      return const Center(
        child: Text('No bookings yet.', key: K.emptyAppointments),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Total: ${_appointments.length}'),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            itemCount: _appointments.length,
            itemBuilder: (context, index) => _buildCard(_appointments[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(Appointment appointment) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      key: K.appointmentCard(appointment.id!),
      child: ListTile(
        title: Text(appointment.patientName, style: textTheme.titleMedium),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dr. ${appointment.doctorName}', style: textTheme.bodyMedium),
            Text('Phone: ${appointment.phone}', style: textTheme.bodyMedium),
            Text('${appointment.date} at ${appointment.time}',
                style: textTheme.bodyMedium),
          ],
        ),
        trailing: IconButton(
          key: K.appointmentDelete(appointment.id!),
          icon: const Icon(Icons.delete, color: Colors.red),
          tooltip: 'Delete',
          onPressed: () => _deleteAppointment(appointment),
        ),
      ),
    );
  }
}
