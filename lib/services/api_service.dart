import 'package:dio/dio.dart';
import '../models/task.dart';
import '../models/quote.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );


  Future<List<Task>> fetchInitialTasks({int limit = 10}) async {
    try {
      final response = await _dio.get('/todos', queryParameters: {
        'limit': limit,
      });
      final List<dynamic> todos = response.data['todos'] as List<dynamic>;
      return todos
          .map((e) => Task.fromApiTodo(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(_mapDioError(e));
    }
  }


  Future<Quote> fetchRandomQuote() async {
    try {
      final response = await _dio.get('/quotes/random');
      return Quote.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(_mapDioError(e));
    }
  }

  String _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Kết nối quá thời gian, vui lòng thử lại.';
      case DioExceptionType.connectionError:
        return 'Không có kết nối mạng.';
      default:
        return 'Lỗi tải dữ liệu: ${e.message}';
    }
  }
}
