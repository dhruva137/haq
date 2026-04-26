import 'package:dio/dio.dart';

class ApiClient {
  late final Dio _dio;
  
  ApiClient({required String baseUrl}) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ));
  }
  
  Future<Map<String, dynamic>> submitTextIntake(String text, String language) async {
    final response = await _dio.post("/api/v1/intake/text", data: {"text": text, "language": language});
    return response.data;
  }

  Future<Map<String, dynamic>> extractEvidence(String imageB64, String platformHint) async {
    final response = await _dio.post("/api/v1/evidence/extract", data: {"image_b64": imageB64, "platform_hint": platformHint});
    return response.data;
  }

  Future<Map<String, dynamic>> draftGrievance(String incidentId) async {
    final response = await _dio.post("/api/v1/grievance/draft", queryParameters: {"incident_id": incidentId});
    return response.data;
  }
}
