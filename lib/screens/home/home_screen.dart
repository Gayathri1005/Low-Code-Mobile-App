import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/builder_provider.dart';
import '../../models/project_model.dart';
import '../../services/project_persistence_service.dart';
import '../../widgets/floating_ai_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final auth = context.read<AuthProvider>();
    final userEmail = auth.user?.email; // ✨ Use email instead of userId
    if (userEmail != null) {
      final builder = context.read<BuilderProvider>();
      await builder.loadAllProjects(userEmail); // ✨ Pass email
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final builder = context.watch<BuilderProvider>();
    final projects = builder.allProjects;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text('⚡', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'AppForge',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          GestureDetector(
            onTap: () => _showProfileMenu(context, auth),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  (user?.displayName ?? user?.email ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: const FloatingAiButton(),
      body: (builder.allProjects.isEmpty && builder.isLoading)
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
              ),
            )
          : CustomScrollView(
            slivers: [
              // Welcome Banner
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back, ${user?.displayName?.split(' ').first ?? 'Builder'}! 👋',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${projects.length} project${projects.length != 1 ? 's' : ''} in your workspace',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppTheme.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => context.go('/templates'),
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text(
                                'New App',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Text('🚀', style: TextStyle(fontSize: 64)),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.2),
              ),

              // Stats Row
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _StatCard(
                        'Projects',
                        '${projects.length}',
                        Icons.folder_outlined,
                        AppTheme.primary,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        'Published',
                        '${projects.where((p) => p.status == 'published').length}',
                        Icons.rocket_launch_outlined,
                        AppTheme.secondary,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        'Drafts',
                        '${projects.where((p) => p.status == 'draft').length}',
                        Icons.edit_outlined,
                        AppTheme.accent,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // Section header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Projects',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.go('/templates'),
                        icon: const Icon(
                          Icons.add,
                          size: 16,
                          color: AppTheme.primary,
                        ),
                        label: const Text(
                          'New',
                          style: TextStyle(color: AppTheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Projects
              if (projects.isEmpty)
                SliverToBoxAdapter(
                  child: _EmptyState(
                    onCreateTap: () => context.go('/templates'),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) =>
                        _ProjectCard(
                              project: projects[i],
                              userId: user!.uid,
                              onOpen: () => context.go(
                                '/builder/${projects[i].id}',
                              ),
                            )
                            .animate()
                            .fadeIn(delay: Duration(milliseconds: i * 60))
                            .slideX(begin: 0.15),
                    childCount: projects.length,
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
    );
  }

  void _showProfileMenu(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.darkBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 32,
              backgroundColor: AppTheme.primary,
              child: Text(
                (auth.user?.displayName ?? auth.user?.email ?? 'U')[0]
                    .toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              auth.user?.displayName ?? 'Builder',
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              auth.user?.email ?? '',
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.accent),
              title: const Text(
                'Sign Out',
                style: TextStyle(color: AppTheme.accent),
              ),
              onTap: () async {
                Navigator.pop(context);
                await auth.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}

class _ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final String userId;
  final VoidCallback onOpen;
  const _ProjectCard({
    required this.project,
    required this.userId,
    required this.onOpen,
  });

  String get _emoji {
    switch (project.templateId) {
      case 'ecommerce':
        return '🛒';
      case 'school':
        return '🏫';
      case 'food':
        return '🍔';
      case 'crm':
        return '💼';
      case 'fitness':
        return '💪';
      case 'blog':
        return '📰';
      default:
        return '✨';
    }
  }

  @override
  Widget build(BuildContext context) {
    Color color;
    try {
      color = Color(
        int.parse(project.theme.primaryColor.replaceAll('#', '0xFF')),
      );
    } catch (_) {
      color = AppTheme.primary;
    }

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.darkBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(_emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (project.status == 'published'
                                      ? AppTheme.primary
                                      : AppTheme.textMuted)
                                  .withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          project.status == 'published'
                              ? '🟢 Published'
                              : '✏️ Draft',
                          style: TextStyle(
                            color: project.status == 'published'
                                ? AppTheme.primary
                                : AppTheme.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${project.screens.length} screens',
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Files: ${_filePreview(project.files)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: project.files.isEmpty
                          ? AppTheme.textMuted
                          : AppTheme.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Last updated ${_formatUpdatedAt(project.updatedAt)}',
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _showFileTree(context, project),
                        child: const Text('View Files'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              color: AppTheme.darkCard,
              icon: const Icon(Icons.more_vert, color: AppTheme.textMuted),
              onSelected: (v) async {
                if (v == 'open') onOpen();
                if (v == 'delete') {
                  // ✨ Delete from local Hive storage using email
                  final persistence = ProjectPersistenceService();
                  await persistence.init();
                  await persistence.deleteProject(project.id, project.userEmail);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'open',
                  child: Text(
                    'Open Builder',
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    'Delete',
                    style: TextStyle(color: AppTheme.accent),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _filePreview(List<String> files) {
    if (files.isEmpty) return 'No files';
    final preview = files.take(3).join(', ');
    return files.length > 3 ? '$preview...' : preview;
  }

  String _formatUpdatedAt(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dateTime.month}/${dateTime.day}';
  }

  void _showFileTree(BuildContext context, ProjectModel project) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FileTreeModal(project: project),
    );
  }
}

class _FileTreeModal extends StatelessWidget {
  final ProjectModel project;
  const _FileTreeModal({required this.project});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        margin: const EdgeInsets.only(top: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppTheme.darkBorder,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '📁 ${project.name}',
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            if (project.files.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No files generated yet',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 14,
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 400),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: project.files.length,
                  itemBuilder: (ctx, i) => _FileTreeItem(
                    file: project.files[i],
                    depth: 0,
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class _FileTreeItem extends StatefulWidget {
  final String file;
  final int depth;
  const _FileTreeItem({
    required this.file,
    required this.depth,
  });

  @override
  State<_FileTreeItem> createState() => _FileTreeItemState();
}

class _FileTreeItemState extends State<_FileTreeItem> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isDir = !widget.file.contains('.');
    final indent = widget.depth * 16.0;
    final icon = isDir
        ? Icons.folder_outlined
        : Icons.insert_drive_file_outlined;
    final iconColor = isDir ? Color(0xFF4A90E2) : AppTheme.textMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: indent),
          child: Row(
            children: [
              if (isDir)
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Icon(
                    _expanded ? Icons.expand_more : Icons.chevron_right,
                    size: 18,
                    color: AppTheme.primary,
                  ),
                )
              else
                const SizedBox(width: 18),
              const SizedBox(width: 8),
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.file.split('/').last,
                  style: TextStyle(
                    color: isDir ? AppTheme.primary : AppTheme.textMuted,
                    fontSize: 13,
                    fontWeight: isDir ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

// Extend _ProjectCard with helper methods
class _ProjectCardHelpers {
  static String filePreviewText(List<String> files) {
    if (files.isEmpty) return 'No files generated yet';
    final preview = files.take(2).join('\n');
    final suffix = files.length > 2 ? '\n+${files.length - 2} more...' : '';
    return '$preview$suffix';
  }

  static void showFilesModal(BuildContext context, ProjectModel project) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FileTreeModal(project: project),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreateTap;
  const _EmptyState({required this.onCreateTap});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🛸', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'No projects yet',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create your first app with a template\nor start from scratch!',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onCreateTap,
            icon: const Icon(Icons.add),
            label: const Text('Create Your First App'),
          ),
        ],
      ).animate().fadeIn().scale(),
    ),
  );
}
