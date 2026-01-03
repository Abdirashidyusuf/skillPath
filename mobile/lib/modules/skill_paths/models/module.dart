import 'skill_path.dart';

/// Module model returned by the API
class Module {
  const Module({
    required this.id,
    required this.title,
    this.description,
    this.displayOrder,
    this.skillPathId,
    this.skillPath,
  });

  final String id;
  final String title;
  final String? description;
  final int? displayOrder;
  final String? skillPathId; // Skill path ID from embedded skillPathId object
  final SkillPath? skillPath; // Full skill path object from embedded skillPathId

  factory Module.fromJson(Map<String, dynamic> json) {
    // Handle embedded skillPathId object
    String? skillPathId;
    SkillPath? skillPath;
    
    if (json['skillPathId'] != null) {
      final skillPathIdObj = json['skillPathId'] as Map<String, dynamic>;
      skillPathId = skillPathIdObj['_id']?.toString();
      skillPath = SkillPath.fromJson(skillPathIdObj);
    }

    return Module(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      displayOrder: json['displayOrder'] as int?,
      skillPathId: skillPathId,
      skillPath: skillPath,
    );
  }
}

