import '../models/post_model.dart';
import 'api_service.dart';

class CommunityService {
  final ApiService _apiService = ApiService();

  Future<List<PostModel>> fetchPosts({int skip = 0, int limit = 50}) async {
    try {
      final response = await _apiService.get(
        '/community/posts',
        query: {'skip': skip, 'limit': limit},
      );
      
      if (response != null && response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => PostModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch posts: $e');
    }
  }

  Future<PostModel> createPost(String content, String authorName, {String? cropType}) async {
    try {
      final response = await _apiService.post(
        '/community/posts',
        data: {
          'content': content,
          'author_name': authorName,
          'crop_type': cropType,
        },
      );
      
      if (response != null && (response.statusCode == 200 || response.statusCode == 201)) {
        return PostModel.fromJson(response.data);
      }
      throw Exception('Failed to create post');
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  Future<PostModel> addComment(String postId, String content, String authorName) async {
    try {
      final response = await _apiService.post(
        '/community/posts/$postId/comments',
        data: {
          'content': content,
          'author_name': authorName,
        },
      );
      
      if (response != null && response.statusCode == 200) {
        return PostModel.fromJson(response.data);
      }
      throw Exception('Failed to add comment');
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  Future<bool> toggleLike(String postId) async {
    try {
      final response = await _apiService.post('/community/posts/$postId/like');
      if (response != null && response.statusCode == 200) {
        return response.data['liked'] ?? false;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to toggle like: $e');
    }
  }
}
