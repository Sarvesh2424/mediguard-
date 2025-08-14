import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // Replace with your backend host URL
  static const String baseUrl = 'http://192.168.1.3:8080';

  static Future<Map<String, dynamic>> checkInteractions({
    required List<Map<String, dynamic>> drugs,
    required Map<String, dynamic> patientProfile,
  }) async {
    print('Checking interactions for drugs: $drugs with profile: $patientProfile');
    final url = Uri.parse('$baseUrl/check-interactions/');
    final body = jsonEncode({
      'drugs': drugs,
      'patient': patientProfile,
    });

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch drug interactions');
    }
  }

  static Future<List<Map<String, dynamic>>> processImage(File imageFile) async {
    final uri = Uri.parse('$baseUrl/upload-prescription/');
    var request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
    var response = await request.send();

    if (response.statusCode == 200) {
      var respStr = await response.stream.bytesToString();
      var jsonResp = jsonDecode(respStr);
      print('Prescription image processed successfully: $jsonResp');
      return List<Map<String, dynamic>>.from(jsonResp['extracted_text'] ?? []);
    } else {
      throw Exception('Failed to process prescription image');
    }
  }

  /// Upload audio file → backend STT → returns medications
  static Future<List<Map<String, dynamic>>> processAudio(File audioFile) async {
    final uri = Uri.parse('$baseUrl/upload-audio/');
    var request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', audioFile.path));
    var response = await request.send();

    if (response.statusCode == 200) {
      var respStr = await response.stream.bytesToString();
      var jsonResp = jsonDecode(respStr);
      return List<Map<String, dynamic>>.from(jsonResp['extracted_medications'] ?? []);
    } else {
      throw Exception('Failed to process audio file');
    }
  }
  // Add other APIs as needed (e.g., extract drug info, suggest alternatives)
}
