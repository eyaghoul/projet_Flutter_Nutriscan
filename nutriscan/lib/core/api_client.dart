// ignore_for_file: use_null_aware_elements
import 'dart:typed_data';

import 'package:dio/dio.dart';

// ApiClient is the single point of communication between frontend and backend
// All HTTP requests to the backend server go through this class
// This ensures consistent error handling, request formatting, and response parsing
class ApiClient {
  // Initialize Dio HTTP client with base configuration
  // baseUrl: Backend server address (http://localhost:8000)
  // connectTimeout: Maximum time to wait for connection (10 seconds)
  // validateStatus: Accept responses with status < 500 (don't throw on 4xx errors)
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: "http://localhost:8000",
      connectTimeout: const Duration(seconds: 10),
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  // Send image to backend for analysis
  // Converts image bytes to FormData (multipart/form-data format)
  // Backend will extract text with OCR, analyze with NER, calculate risk score
  Future<Map<String, dynamic>> scanImage(Uint8List imageBytes, {int? userId}) async {
    FormData formData = FormData.fromMap({
      "file": MultipartFile.fromBytes(imageBytes, filename: "scan.png"),
      if (userId != null) "user_id": userId,
    });
    final response = await dio.post("/scan", data: formData);
    return response.data ?? {};
  }

  // Retrieve scan history for a user
  // Returns list of all previous scans with their analysis results
  Future<Map<String, dynamic>> getHistory({int? userId}) async {
    final params = userId != null ? {"user_id": userId} : null;
    final response = await dio.get("/history", queryParameters: params);
    return {"data": response.data ?? []};
  }

  // Get user profile information
  // Returns user details: name, email, bio, profile picture, health score
  Future<Map<String, dynamic>> getProfile(int userId) async {
    final response = await dio.get("/api/users/profile", queryParameters: {"user_id": userId});
    return response.data ?? {};
  }

  // Get user health statistics
  // Returns: total scans, healthy scans count, health score percentage, scan streak
  Future<Map<String, dynamic>> getStatistics(int userId) async {
    final response = await dio.get("/api/statistics", queryParameters: {"user_id": userId});
    return response.data ?? {};
  }

  // Get paginated list of user scans
  // Supports pagination with page number and page size
  // Returns scans sorted by most recent first
  Future<Map<String, dynamic>> getScans(int userId, {int page = 1, int pageSize = 20}) async {
    final response = await dio.get("/api/scans", queryParameters: {"user_id": userId, "page": page, "page_size": pageSize});
    return response.data ?? {};
  }

  // Mark a health tip as helpful
  // Increments the helpful count for the tip in the database
  Future<void> markTipHelpful(int tipId) async {
    await dio.post("/api/health-tips/$tipId/helpful");
  }

  // Authenticate user with email and password
  // Returns user_id, name, and email if credentials are valid
  // Returns error message if authentication fails
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await dio.post("/login", data: {"email": email, "password": password});
      return response.data ?? {};
    } catch (e) {
      // ignore: avoid_print
      print("Login error: $e");
      return {"error": e.toString()};
    }
  }

  // Create new user account
  // Sends name, email, and password to backend
  // Backend validates email uniqueness and creates user in database
  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await dio.post("/register", data: {"name": name, "email": email, "password": password});
      // ignore: avoid_print
      print("Register response: $response");
      return true;
    } catch (e) {
      // ignore: avoid_print
      print("Register error: $e");
      return false;
    }
  }
}