import 'package:flutter/material.dart';

import '../../app/services/api_service.dart';
import '../skill_paths/datasources/module_remote_data_source.dart';
import '../skill_paths/datasources/resource_remote_data_source.dart';
import '../skill_paths/models/module.dart';
import '../skill_paths/models/resource.dart';

class AdminCourseDetailView extends StatefulWidget {
  const AdminCourseDetailView({super.key});

  @override
  State<AdminCourseDetailView> createState() => _AdminCourseDetailViewState();
}

class _AdminCourseDetailViewState extends State<AdminCourseDetailView> {
  late ModuleRemoteDataSource _moduleDataSource;
  late ResourceRemoteDataSource _resourceDataSource;
  Future<List<Module>>? _modulesFuture;
  String _skillPathId = '';
  String _skillPathName = 'Course';

  @override
  void initState() {
    super.initState();
    _moduleDataSource = ModuleRemoteDataSource(ApiService());
    _resourceDataSource = ResourceRemoteDataSource(ApiService());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final newSkillPathId = args?['skillPathId'] as String? ?? '';
    final newSkillPathName = args?['skillPathName'] as String? ?? 'Course';
    
    if (newSkillPathId != _skillPathId || _modulesFuture == null) {
      _skillPathId = newSkillPathId;
      _skillPathName = newSkillPathName;
      _loadModules();
    }
  }

  void _loadModules() {
    setState(() {
      _modulesFuture = _moduleDataSource.fetchModulesForSkillPath(_skillPathId);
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
        title: Text(
          _skillPathName,
          style: const TextStyle(
            color: darkGray,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateModuleDialog(context),
        backgroundColor: primaryGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadModules();
          await _modulesFuture;
        },
        child: FutureBuilder<List<Module>>(
          future: _modulesFuture,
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
                      'Error loading modules',
                      style: TextStyle(color: lightGray, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loadModules,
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

            final modules = snapshot.data ?? [];

            if (modules.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.book_outlined, size: 64, color: lightGray),
                    const SizedBox(height: 16),
                    Text(
                      'No modules yet',
                      style: TextStyle(color: lightGray, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the + button to create a module',
                      style: TextStyle(color: lightGray, fontSize: 14),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: modules.length,
              itemBuilder: (context, index) {
                final module = modules[index];
                return _buildModuleCard(module, primaryGreen, darkGray, lightGray);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildModuleCard(Module module, Color primaryGreen, Color darkGray, Color lightGray) {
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
      child: ExpansionTile(
        title: Text(
          module.title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: darkGray,
          ),
        ),
        subtitle: module.description != null && module.description!.isNotEmpty
            ? Text(
                module.description!,
                style: TextStyle(fontSize: 14, color: lightGray),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        leading: Icon(Icons.book, color: primaryGreen),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () => _showEditModuleDialog(context, module),
              color: Colors.blue,
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20),
              onPressed: () => _showDeleteModuleDialog(context, module),
              color: Colors.red,
            ),
            IconButton(
              icon: const Icon(Icons.add, size: 20),
              onPressed: () => _showCreateResourceDialog(context, module),
              color: primaryGreen,
            ),
          ],
        ),
        children: [
          FutureBuilder<List<Resource>>(
            future: _resourceDataSource.fetchResourcesForModule(module.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final resources = snapshot.data ?? [];

              if (resources.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'No resources yet. Tap + to add one.',
                    style: TextStyle(color: lightGray),
                  ),
                );
              }

              return Column(
                children: resources.map((resource) {
                  return _buildResourceItem(resource, primaryGreen, darkGray, lightGray);
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResourceItem(Resource resource, Color primaryGreen, Color darkGray, Color lightGray) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            resource.resourceType == 'video' ? Icons.video_library : Icons.article,
            size: 20,
            color: primaryGreen,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: darkGray,
                  ),
                ),
                if (resource.url.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    resource.url,
                    style: TextStyle(fontSize: 12, color: lightGray),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, size: 18),
            onPressed: () => _showEditResourceDialog(context, resource),
            color: Colors.blue,
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 18),
            onPressed: () => _showDeleteResourceDialog(context, resource),
            color: Colors.red,
          ),
        ],
      ),
    );
  }

  void _showCreateModuleDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final displayOrderController = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Module'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Module Title'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              TextField(
                controller: displayOrderController,
                decoration: const InputDecoration(labelText: 'Display Order'),
                keyboardType: TextInputType.number,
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
                await _moduleDataSource.createModule({
                  'skillPathId': _skillPathId,
                  'title': titleController.text,
                  'description': descriptionController.text,
                  'displayOrder': int.tryParse(displayOrderController.text) ?? 1,
                });
                Navigator.pop(context);
                _loadModules();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Module created successfully')),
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

  void _showEditModuleDialog(BuildContext context, Module module) {
    final titleController = TextEditingController(text: module.title);
    final descriptionController = TextEditingController(text: module.description ?? '');
    final displayOrderController = TextEditingController(text: module.displayOrder.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Module'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Module Title'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              TextField(
                controller: displayOrderController,
                decoration: const InputDecoration(labelText: 'Display Order'),
                keyboardType: TextInputType.number,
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
                await _moduleDataSource.updateModule(module.id, {
                  'title': titleController.text,
                  'description': descriptionController.text,
                  'displayOrder': int.tryParse(displayOrderController.text) ?? module.displayOrder,
                });
                Navigator.pop(context);
                _loadModules();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Module updated successfully')),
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

  void _showDeleteModuleDialog(BuildContext context, Module module) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Module'),
        content: Text('Are you sure you want to delete "${module.title}"? This will also delete all resources in this module.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _moduleDataSource.deleteModule(module.id);
                Navigator.pop(context);
                _loadModules();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Module deleted successfully')),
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

  void _showCreateResourceDialog(BuildContext context, Module module) {
    final titleController = TextEditingController();
    final urlController = TextEditingController();
    final descriptionController = TextEditingController();
    final displayOrderController = TextEditingController(text: '1');
    final estimatedMinutesController = TextEditingController();
    String selectedType = 'documentation';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create Resource'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Resource Title'),
                ),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Resource Type'),
                  items: ['documentation', 'video'].map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedType = value ?? 'documentation';
                    });
                  },
                ),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(labelText: 'URL'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                TextField(
                  controller: displayOrderController,
                  decoration: const InputDecoration(labelText: 'Display Order'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: estimatedMinutesController,
                  decoration: const InputDecoration(labelText: 'Estimated Minutes'),
                  keyboardType: TextInputType.number,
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
                  final resourceData = <String, dynamic>{
                    'moduleId': module.id,
                    'title': titleController.text,
                    'resourceType': selectedType,
                    'url': urlController.text,
                    'description': descriptionController.text,
                    'displayOrder': int.tryParse(displayOrderController.text) ?? 1,
                  };
                  if (estimatedMinutesController.text.isNotEmpty) {
                    final minutes = int.tryParse(estimatedMinutesController.text);
                    if (minutes != null) {
                      resourceData['estimatedMinutes'] = minutes;
                    }
                  }
                  await _resourceDataSource.createResource(resourceData);
                  Navigator.pop(context);
                  _loadModules(); // Reload to show new resource
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Resource created successfully')),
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
      ),
    );
  }

  void _showEditResourceDialog(BuildContext context, Resource resource) {
    final titleController = TextEditingController(text: resource.title);
    final urlController = TextEditingController(text: resource.url);
    final descriptionController = TextEditingController(text: resource.description ?? '');
    final displayOrderController = TextEditingController(text: resource.displayOrder.toString());
    final estimatedMinutesController = TextEditingController(
      text: resource.estimatedMinutes?.toString() ?? '',
    );
    String selectedType = resource.resourceType;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Resource'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Resource Title'),
                ),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Resource Type'),
                  items: ['documentation', 'video'].map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedType = value ?? 'documentation';
                    });
                  },
                ),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(labelText: 'URL'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                TextField(
                  controller: displayOrderController,
                  decoration: const InputDecoration(labelText: 'Display Order'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: estimatedMinutesController,
                  decoration: const InputDecoration(labelText: 'Estimated Minutes'),
                  keyboardType: TextInputType.number,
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
                  final resourceData = <String, dynamic>{
                    'title': titleController.text,
                    'resourceType': selectedType,
                    'url': urlController.text,
                    'description': descriptionController.text,
                    'displayOrder': int.tryParse(displayOrderController.text) ?? resource.displayOrder,
                  };
                  if (estimatedMinutesController.text.isNotEmpty) {
                    final minutes = int.tryParse(estimatedMinutesController.text);
                    if (minutes != null) {
                      resourceData['estimatedMinutes'] = minutes;
                    }
                  }
                  await _resourceDataSource.updateResource(resource.id, resourceData);
                  Navigator.pop(context);
                  _loadModules(); // Reload to show updated resource
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Resource updated successfully')),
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
      ),
    );
  }

  void _showDeleteResourceDialog(BuildContext context, Resource resource) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Resource'),
        content: Text('Are you sure you want to delete "${resource.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _resourceDataSource.deleteResource(resource.id);
                Navigator.pop(context);
                _loadModules(); // Reload to remove deleted resource
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Resource deleted successfully')),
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

