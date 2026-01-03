import '../../../app/services/api_service.dart';
import '../models/module.dart';

class ModuleRemoteDataSource {
  ModuleRemoteDataSource(this._client);

  final ApiService _client;

  /// Fetch all modules. The API returns { data: [...] }
  Future<List<Module>> fetchAllModules() async {
    final response = await _client.get('/api/modules');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => Module.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetch modules for a given skillPathId. The API returns { data: [...] }
  Future<List<Module>> fetchModulesForSkillPath(String skillPathId) async {
    final response = await _client.get('/api/modules?skillPathId=$skillPathId');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => Module.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

