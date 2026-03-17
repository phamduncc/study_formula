import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/formula.dart';
import '../providers/app_provider.dart';
import '../widgets/math_widget.dart';

class FormulaDetailScreen extends StatelessWidget {
  final Formula formula;

  const FormulaDetailScreen({super.key, required this.formula});

  Color _subjectColor(String name) {
    if (name.contains('Toán')) return const Color(0xFF3B82F6);
    if (name.contains('Vật')) return const Color(0xFFEF4444);
    if (name.contains('Hóa')) return const Color(0xFF10B981);
    return Colors.indigo;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isBookmarked = provider.isBookmarked(formula.id);
    final colorScheme = Theme.of(context).colorScheme;
    final subjectColor = _subjectColor(formula.subjectName);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: subjectColor,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                ),
                onPressed: () => provider.toggleBookmark(formula),
                tooltip: isBookmarked ? 'Bỏ lưu' : 'Lưu công thức',
              ),
              IconButton(
                icon: const Icon(Icons.copy, color: Colors.white),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: formula.formula));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã sao chép công thức!')),
                  );
                },
                tooltip: 'Sao chép LaTeX',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                formula.title,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [subjectColor, subjectColor.withValues(alpha: 0.7)],
                  ),
                ),
                child: const Center(
                  child: Opacity(
                    opacity: 0.15,
                    child: Icon(Icons.functions, size: 120, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tags
                  Wrap(
                    spacing: 8,
                    children: [
                      if (formula.subjectName.isNotEmpty)
                        _Tag(
                          label: formula.subjectName,
                          color: subjectColor,
                        ),
                      if (formula.topicName.isNotEmpty)
                        _Tag(
                          label: formula.topicName,
                          color: colorScheme.secondary,
                        ),
                      if (formula.grade > 0)
                        _Tag(
                          label: 'Lớp ${formula.grade}',
                          color: Colors.orange,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Formula box
                  _SectionCard(
                    title: 'Công thức',
                    icon: Icons.functions,
                    color: subjectColor,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 24, horizontal: 16),
                      decoration: BoxDecoration(
                        color: subjectColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: subjectColor.withValues(alpha: 0.3), width: 1),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: MathWidget(
                          latex: formula.formula,
                          fontSize: 22,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  if (formula.description.isNotEmpty)
                    _SectionCard(
                      title: 'Giải thích',
                      icon: Icons.info_outline,
                      color: Colors.blue,
                      child: Text(
                        formula.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                            ),
                      ),
                    ),
                  if (formula.description.isNotEmpty) const SizedBox(height: 16),

                  // Variables
                  if (formula.variables.isNotEmpty)
                    _SectionCard(
                      title: 'Các đại lượng',
                      icon: Icons.table_chart_outlined,
                      color: Colors.purple,
                      child: Column(
                        children: formula.variables
                            .map((v) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        margin: const EdgeInsets.only(
                                            top: 7, right: 10),
                                        decoration: const BoxDecoration(
                                          color: Colors.purple,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          v,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  if (formula.variables.isNotEmpty) const SizedBox(height: 16),

                  // Example
                  if (formula.example.isNotEmpty)
                    _SectionCard(
                      title: 'Ví dụ',
                      icon: Icons.lightbulb_outline,
                      color: Colors.amber,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: Colors.amber.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          formula.example,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontFamily: 'monospace',
                                    height: 1.6,
                                  ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
              ],
            ),
          ),
          Divider(
              height: 1,
              color: Theme.of(context).colorScheme.outlineVariant),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}
