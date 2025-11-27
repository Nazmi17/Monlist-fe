// lib/services/folder_service.dart
import '../constants/api_constants.dart';
import '../models/folder.dart';
import '../models/folder_share.dart';
import '../models/folders_response.dart';
import 'api_service.dart';

class FolderService {
  final ApiService _apiService;

  FolderService({required ApiService apiService}) : _apiService = apiService;

  // Create folder
  Future<Folder> createFolder({
    required String name,
    String? description,
  }) async {
    try {
      final body = {'name': name};
      if (description != null) body['description'] = description;

      final response = await _apiService.post(ApiConstants.folders, body: body);

      return Folder.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  // Get own and shared folders
  Future<FoldersResponse> getFolders() async {
    try {
      final response = await _apiService.get(ApiConstants.folders);
      return FoldersResponse.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  // Share folder with user
  Future<FolderShare> shareFolder({
    required int folderId,
    required int userId,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.folderShare(folderId),
        body: {'userId': userId},
      );

      return FolderShare.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  // Remove share
  Future<void> unshareFolder({
    required int folderId,
    required int userId,
  }) async {
    try {
      await _apiService.delete(ApiConstants.folderUnshare(folderId, userId));
    } catch (e) {
      rethrow;
    }
  }
}
