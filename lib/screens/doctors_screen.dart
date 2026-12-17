import 'package:flutter/material.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/doctor.dart';
import 'appointments_screen.dart';
import 'booking_screen.dart';
import 'login_screen.dart';

class DoctorsScreen extends StatefulWidget{
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen>{
  List<Doctor> _doctors = [];
  bool _loading = true;
  String? _error;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _loadDoctors();
    }
  }

  Future<void> _loadDoctors() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ServiceScope.of(context).api;
      final list = await api.fetchDoctors();
      if (!mounted) return;
      setState(() {
        _doctors = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load doctors. Please check your connection.';
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    await ServiceScope.of(context).auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context){
    final email = ServiceScope.of(context).auth.currentEmail ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctors'),
        actions: [
          IconButton(
            key:K.openAppointments,
            icon: const Icon(Icons.calendar_today),
            tooltip: 'My appointments',
            onPressed: (){
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_)=> const AppointmentsScreen()),
              );
            },
          ),
          IconButton(
            key:K.logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed:_logout,
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $email',
              key: K.greeting,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12,),
            Expanded(
              child: _loading ? const Center(child: CircularProgressIndicator(key: K.doctorsLoading)) 
              : _error !=null ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      key: K.doctorsError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _loadDoctors,
                                child: const Text('Retry'),
                          ),
                  ],
                ),
              ): ListView.builder(
                          itemCount: _doctors.length,
                          itemBuilder: (context, index) {
                            final doctor = _doctors[index];
                            return Card(
                              child: ListTile(
                                key: K.doctorCard(doctor.id),
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFF00897B),
                                  child: Icon(Icons.person, color: Colors.white),
                                ),
                                title: Text(
                                  doctor.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.city,
                                      style:
                                          Theme.of(context).textTheme.bodyMedium,
                                    ),
                                    Text(
                                      doctor.phone,
                                      style:
                                          Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => BookingScreen(
                                        doctorId: doctor.id,
                                        doctorName: doctor.name,
                                        city: doctor.city,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),

              )
          ],
        ),
      )
    );
  }


}
