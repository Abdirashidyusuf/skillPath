import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../app/services/api_service.dart';
import '../skill_paths/datasources/skill_path_remote_data_source.dart';
import '../skill_paths/models/skill_path.dart';

class CoursesView extends StatefulWidget {
  const CoursesView({super.key});

  @override
  State<CoursesView> createState() => _CoursesViewState();
}

class _CoursesViewState extends State<CoursesView> {
  late SkillPathRemoteDataSource _dataSource;
  Future<List<SkillPath>>? _coursesFuture;

  @override
  void initState() {
    super.initState();
    _dataSource = SkillPathRemoteDataSource(ApiService());
    _loadCourses();
  }

  void _loadCourses() {
    setState(() {
      _coursesFuture = _dataSource.fetchSkillPaths();
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);
    const lightGray = Color(0xFF9CA3AF);
    const backgroundColor = Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Courses',
          style: TextStyle(
            color: darkGray,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateCourseDialog(context),
        backgroundColor: primaryGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadCourses();
          await _coursesFuture;
        },
        child: FutureBuilder<List<SkillPath>>(
          future: _coursesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading courses',
                      style: TextStyle(color: lightGray, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loadCourses,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final courses = snapshot.data ?? [];

            if (courses.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.school_outlined, size: 64, color: lightGray),
                    const SizedBox(height: 16),
                    Text(
                      'No courses available',
                      style: TextStyle(color: lightGray, fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: courses.length,
              itemBuilder: (context, index) {
                final course = courses[index];
                return _buildCourseCard(course, primaryGreen, darkGray, lightGray);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCourseCard(
    SkillPath course,
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.adminCourseDetail,
              arguments: {
                'skillPathId': course.id,
                'skillPathName': course.name,
              },
            );
          },
          onLongPress: () {
            _showCourseOptions(context, course, primaryGreen);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Course Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCourseIcon(course.iconName),
                    color: primaryGreen,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                // Course Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: darkGray,
                        ),
                      ),
                      if (course.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          course.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: lightGray,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: course.isActive
                        ? primaryGreen.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    course.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: course.isActive ? primaryGreen : lightGray,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Arrow Icon
                Icon(Icons.chevron_right, color: lightGray),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCourseIcon(String? iconName) {
    if (iconName == null) return Icons.school;
    
    final lowerName = iconName.toLowerCase();
    if (lowerName == 'frontend' || lowerName == 'web') {
      return Icons.code;
    } else if (lowerName == 'backend') {
      return Icons.storage;
    } else if (lowerName == 'mobile') {
      return Icons.smartphone;
    } else if (lowerName == 'design') {
      return Icons.palette;
    } else if (lowerName == 'multimedia') {
      return Icons.video_library;
    } else {
      return Icons.school;
    }
  }

  void _showCourseOptions(BuildContext context, SkillPath course, Color primaryGreen) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Edit Course'),
              onTap: () {
                Navigator.pop(context);
                _showEditCourseDialog(context, course);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Course'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteCourseDialog(context, course);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateCourseDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final slugController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Course'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Course Name'),
              ),
              TextField(
                controller: slugController,
                decoration: const InputDecoration(labelText: 'Slug (URL-friendly)'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _dataSource.createSkillPath({
                  'name': nameController.text,
                  'slug': slugController.text,
                  'description': descriptionController.text,
                  'isActive': true,
                });
                Navigator.pop(context);
                _loadCourses();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Course created successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditCourseDialog(BuildContext context, SkillPath course) {
    final nameController = TextEditingController(text: course.name);
    final descriptionController = TextEditingController(text: course.description ?? '');
    final slugController = TextEditingController(text: course.slug);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Course'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Course Name'),
              ),
              TextField(
                controller: slugController,
                decoration: const InputDecoration(labelText: 'Slug'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _dataSource.updateSkillPath(course.id, {
                  'name': nameController.text,
                  'slug': slugController.text,
                  'description': descriptionController.text,
                  'isActive': course.isActive,
                });
                Navigator.pop(context);
                _loadCourses();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Course updated successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showDeleteCourseDialog(BuildContext context, SkillPath course) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Course'),
        content: Text('Are you sure you want to delete "${course.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _dataSource.deleteSkillPath(course.id);
                Navigator.pop(context);
                _loadCourses();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Course deleted successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

