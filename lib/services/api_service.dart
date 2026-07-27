// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'local_storage_service.dart';

// class ApiService {
//   final String baseUrl = 'https://api.majorra.com/api/v1/';
//   final LocalStorageService _localStorageService = LocalStorageService();
  
//   // Headers with auth token
//   Future<Map<String, String>> _getHeaders() async {
//     final token = await _localStorageService.getToken();
    
//     return {
//       'Content-Type': 'application/json',
//       'Accept': 'application/json',
//       if (token != null) 'Authorization': 'Bearer $token',
//     };
//   }

//   // GET request
//   Future<dynamic> get(String endpoint) async {
//     final headers = await _getHeaders();
//     final response = await http.get(
//       Uri.parse('$baseUrl$endpoint'),
//       headers: headers,
//     );
    
//     return _processResponse(response);
//   }

//   // POST request
//   Future<dynamic> post(String endpoint, dynamic data) async {
//     final headers = await _getHeaders();
//     final response = await http.post(
//       Uri.parse('$baseUrl$endpoint'),
//       headers: headers,
//       body: json.encode(data),
//     );
    
//     return _processResponse(response);
//   }

//   // PUT request
//   Future<dynamic> put(String endpoint, dynamic data) async {
//     final headers = await _getHeaders();
//     final response = await http.put(
//       Uri.parse('$baseUrl$endpoint'),
//       headers: headers,
//       body: json.encode(data),
//     );
    
//     return _processResponse(response);
//   }

//   // DELETE request
//   Future<dynamic> delete(String endpoint) async {
//     final headers = await _getHeaders();
//     final response = await http.delete(
//       Uri.parse('$baseUrl$endpoint'),
//       headers: headers,
//     );
    
//     return _processResponse(response);
//   }

//   // Process the response
//   dynamic _processResponse(http.Response response) {
//     switch (response.statusCode) {
//       case 200:
//       case 201:
//         // Success
//         final responseJson = json.decode(response.body);
//         return responseJson;
        
//       case 400:
//         // Bad request
//         throw Exception('Bad request: ${response.body}');
        
//       case 401:
//         // Unauthorized
//         throw Exception('Unauthorized. Please login again.');
        
//       case 403:
//         // Forbidden
//         throw Exception('Access denied.');
        
//       case 404:
//         // Not found
//         throw Exception('Resource not found.');
        
//       case 500:
//       default:
//         // Server error
//         throw Exception('Server error: ${response.statusCode}');
//     }
//   }
// }