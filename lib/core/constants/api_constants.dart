class ApiConstants {
  // Base URL - ubah sesuai environment
  static const String baseUrl = 'http://localhost:3000/api';

  // Auth endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';

  // User endpoints
  static String user(int id) => '/users/$id';

  // Task endpoints
  static const String tasks = '/tasks';
  static String task(int id) => '/tasks/$id';

  // Folder endpoints
  static const String folders = '/folders';
  static String folder(int id) => '/folders/$id';
  static String folderTasks(int id) => '/folders/$id/tasks';
  static String folderShare(int id) => '/folders/$id/share';
  static String folderUnshare(int folderId, int userId) =>
      '/folders/$folderId/share/$userId';
  static const String searchUsers = '/folders/search-users';

  // Headers
  static const String contentType = 'application/json';
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer';
}
