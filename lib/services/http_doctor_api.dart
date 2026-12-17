import 'dart:convert';
import 'package:http/http.dart' as http;
import '../contract/services.dart';
import '../models/doctor.dart';

class HttpDoctorApi implements DoctorApi {
  static const _url = 'https://api.npoint.io/d5efefdc4ac87721263d' ;
  final http.Client _client;

  HttpDoctorApi({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final response = await _client.get(Uri.parse(_url));

    if (response.statusCode != 200) {
      throw Exception('Failed to load doctors (HTTP ${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => Doctor.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}