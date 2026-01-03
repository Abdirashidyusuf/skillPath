import '../../../app/services/api_service.dart';
import '../models/skill_path.dart';

class SkillPathRemoteDataSource {
  SkillPathRemoteDataSource(this._client);

  final ApiService _client;

  Future<List<SkillPath>> fetchSkillPaths() async {
    final response = await _client.get('/api/skill-paths');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => SkillPath.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

