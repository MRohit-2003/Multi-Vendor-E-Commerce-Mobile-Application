import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ProductApiService {
  static String get baseUrl {
    final rawUrl = dotenv.env['BASE_URL']?.trim();
    if (rawUrl == null || rawUrl.isEmpty) {
      throw Exception('BASE_URL not found in .env file');
    }
    final withoutTrailingSlash = rawUrl.replaceAll(RegExp(r'/+$'), '');
    if (withoutTrailingSlash.endsWith('/api')) {
      return withoutTrailingSlash.substring(0, withoutTrailingSlash.length - 4);
    }
    return withoutTrailingSlash;
  }

  // Get All Products
  static Future<Map<String, dynamic>> getAllProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/products'));
      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        return {
          'success': true,
          'data': decodedResponse['data'],
          'message': decodedResponse['message'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ??
              'Failed to fetch products',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get Single Product by ID
  static Future<Map<String, dynamic>> getProductById(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/products/$id'));
      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        return {
          'success': true,
          'data': decodedResponse['data'],
          'message': decodedResponse['message'],
        };
      } else {
        return {
          'success': false,
          'message':
              jsonDecode(response.body)['message'] ?? 'Failed to fetch product',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get New Arrivals
  static Future<Map<String, dynamic>> getNewArrivals() async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/api/products/new-arrivals'));
      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        return {
          'success': true,
          'data': decodedResponse['data'],
          'message': decodedResponse['message'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ??
              'Failed to fetch new arrivals',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get Top Rated Products
  static Future<Map<String, dynamic>> getTopRatedProducts() async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/api/products/top-rated'));
      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        return {
          'success': true,
          'data': decodedResponse['data'],
          'message': decodedResponse['message'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ??
              'Failed to fetch top rated products',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get Related Products
  static Future<Map<String, dynamic>> getRelatedProducts(String id) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/api/products/$id/related'));
      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        return {
          'success': true,
          'data': decodedResponse['data'],
          'message': decodedResponse['message'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ??
              'Failed to fetch related products',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Get Product Variants
  static Future<Map<String, dynamic>> getProductVariants(String id) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/api/products/$id/variants'));
      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        return {
          'success': true,
          'data': decodedResponse['data'],
          'message': decodedResponse['message'],
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ??
              'Failed to fetch product variants',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Search Products with filters
  static Future<Map<String, dynamic>> searchProducts(
      Map<String, dynamic> queryParams) async {
    try {
      final Map<String, dynamic> flatParams = {};
      queryParams.forEach((key, value) {
        if (value is List) {
          flatParams[key] = value.map((v) => v.toString()).toList();
        } else {
          flatParams[key] = value.toString();
        }
      });

      // Point to the dedicated search endpoint which properly handles
      // comma-separated categoryId, brandId, color, size, material filters
      var uri = Uri.parse('$baseUrl/api/products/search')
          .replace(queryParameters: flatParams);
      
      print('=== EXECUTING SEARCH & FILTER ===');
      print('URL: $uri');
      
      var response = await http.get(uri);
      
      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body);
        
        // /api/products/search returns { success, data: [...], message }
        // where data is directly the products array (not nested)
        dynamic results;
        if (decodedResponse is List) {
          results = decodedResponse;
        } else if (decodedResponse is Map) {
          final inner = decodedResponse['data'];
          if (inner is List) {
            results = inner;
          } else if (inner is Map) {
            // getAllProducts wraps as { products: [], total: N }
            results = inner['products'] ?? inner['results'] ?? inner;
          } else {
            results = decodedResponse['products'] ?? decodedResponse['results'] ?? [];
          }
        }

        return {
          'success': true,
          'data': results,
          'message': decodedResponse is Map ? decodedResponse['message'] : null,
        };
      } else {
        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ??
              'Failed to search products',
        };
      }
    } catch (e) {
      print('=== SEARCH API CRASH ===');
      print(e);
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}