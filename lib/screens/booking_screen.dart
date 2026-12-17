import 'package:flutter/material.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../utils/validators.dart';
import 'appointments_screen.dart';

class BookingScreen extends StatefulWidget{
  final int doctorId;
  final String doctorName;
  final String city;

  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>{
final _formKey = GlobalKey<FormState>();
final _patientNameController = TextEditingController();
final _phoneController= TextEditingController();
final _dateController= TextEditingController();
final _timeController= TextEditingController();
bool _saving = false;

@override
  void dispose() {
    _patientNameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dateController.text) ?? today,
      firstDate: today,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (picked == null || !mounted) return;

    // Saved as yyyy-MM-dd so the database sorts dates correctly.
    final month = picked.month.toString().padLeft(2, '0');
    final day = picked.day.toString().padLeft(2, '0');
    _dateController.text = '${picked.year}-$month-$day';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null || !mounted) return;

    // Saved as 24-hour HH:mm so the database sorts times correctly.
    final hour = picked.hour.toString().padLeft(2, '0');
    final minute = picked.minute.toString().padLeft(2, '0');
    _timeController.text = '$hour:$minute';
  }

  Future <void> _confirmBooking() async{
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try{
      final scope= ServiceScope.of(context);
      final appointment= Appointment(
      doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        patientName: _patientNameController.text.trim(),
        phone: _phoneController.text.trim(),
        date: _dateController.text.trim(),
        time: _timeController.text.trim(),
        userEmail: scope.auth.currentEmail ?? '',
      );

      await scope.store.insert(appointment);
      if(!mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking saved'),),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_)=> const AppointmentsScreen() ),
      );
    }finally{
      if(mounted){
        setState(()=> _saving=false);
      }
    }
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: const Color(0xFFE0F2F1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dr. ${widget.doctorName}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.city,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: K.patientName,
                controller: _patientNameController,
                validator: validatePatientName,
                decoration: const InputDecoration(
                  labelText: 'Patient name *',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.phone,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: validatePhone,
                decoration: const InputDecoration(
                  labelText: 'Phone *',
                  hintText: '11 digits, starts 010',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.date,
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                validator: validateDate,
                decoration: const InputDecoration(
                  labelText: 'Date *',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.time,
                controller: _timeController,
                readOnly: true,
                onTap: _pickTime,
                validator: validateTime,
                decoration: const InputDecoration(
                  labelText: 'Time *',
                  suffixIcon: Icon(Icons.access_time),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                key: K.confirm,
                onPressed: _saving ? null : _confirmBooking,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Confirm booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}