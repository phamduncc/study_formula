import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/formula_data.dart';
import '../providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt'),
      ),
      body: ListView(
        children: [
          // ── Giao diện ──────────────────────────────────
          const _SectionHeader(label: 'Giao diện'),
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            iconColor: const Color(0xFF7C3AED),
            title: 'Chế độ tối',
            subtitle: provider.isDarkMode ? 'Đang bật' : 'Đang tắt',
            trailing: Switch(
              value: provider.isDarkMode,
              onChanged: (_) => provider.toggleDarkMode(),
            ),
          ),
          _SettingsTile(
            icon: Icons.format_size_outlined,
            iconColor: const Color(0xFF2563EB),
            title: 'Cỡ chữ công thức',
            subtitle: _fontSizeLabel(provider.formulaFontSize),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showFontSizePicker(context, provider),
          ),

          // ── Dữ liệu ────────────────────────────────────
          const _SectionHeader(label: 'Dữ liệu'),
          _SettingsTile(
            icon: Icons.delete_outline,
            iconColor: Colors.red,
            title: 'Xóa tất cả bookmark',
            subtitle: 'Xóa toàn bộ công thức đã lưu',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _confirmClearBookmarks(context, provider),
          ),

          // ── Thông tin ───────────────────────────────────
          const _SectionHeader(label: 'Thông tin'),
          _SettingsTile(
            icon: Icons.functions_outlined,
            iconColor: const Color(0xFF059669),
            title: 'Tổng số công thức',
            subtitle: '${kFormulas.length} công thức',
          ),
          _SettingsTile(
            icon: Icons.category_outlined,
            iconColor: const Color(0xFF0891B2),
            title: 'Chủ đề',
            subtitle: '${kTopics.length} chủ đề · ${kSubjects.length} môn học',
          ),
          const _SettingsTile(
            icon: Icons.school_outlined,
            iconColor: Color(0xFF7C3AED),
            title: 'Lớp học',
            subtitle: 'Lớp 6 đến lớp 12',
          ),
          const _SettingsTile(
            icon: Icons.info_outline,
            iconColor: Color(0xFF4F46E5),
            title: 'Phiên bản',
            subtitle: '1.0.0',
          ),

          // ── Về ứng dụng ─────────────────────────────────
          const _SectionHeader(label: 'Về ứng dụng'),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primaryContainer,
                    colorScheme.secondaryContainer,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Center(
                      child: Text('📐', style: TextStyle(fontSize: 36)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Study Formula',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Công Thức Toán – Lý – Hóa',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.7),
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ứng dụng tra cứu công thức nhanh cho học sinh lớp 6–12 và sinh viên ôn thi đại học.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.65),
                          height: 1.5,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _fontSizeLabel(double size) {
    if (size <= 14) return 'Nhỏ';
    if (size <= 18) return 'Vừa';
    if (size <= 22) return 'Lớn';
    return 'Rất lớn';
  }

  void _showFontSizePicker(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FontSizePicker(provider: provider),
    );
  }

  void _confirmClearBookmarks(BuildContext context, AppProvider provider) {
    if (provider.bookmarkedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có bookmark nào để xóa.')),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 32),
        title: const Text('Xóa tất cả bookmark?'),
        content: Text(
          'Sẽ xóa ${provider.bookmarkedIds.length} công thức đã lưu. Hành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.clearAllBookmarks();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Đã xóa tất cả bookmark!')),
                );
              }
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FontSizePicker extends StatelessWidget {
  final AppProvider provider;
  const _FontSizePicker({required this.provider});

  @override
  Widget build(BuildContext context) {
    final options = [
      (14.0, 'Nhỏ', 'Hiển thị nhỏ gọn'),
      (18.0, 'Vừa', 'Kích thước mặc định'),
      (22.0, 'Lớn', 'Dễ đọc hơn'),
      (26.0, 'Rất lớn', 'Cỡ chữ tối đa'),
    ];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cỡ chữ công thức',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...options.map((opt) {
            final (size, label, desc) = opt;
            final selected = provider.formulaFontSize == size;
            return ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: selected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              title: Text(label,
                  style: TextStyle(
                      fontWeight: selected
                          ? FontWeight.bold
                          : FontWeight.normal)),
              subtitle: Text(desc),
              trailing: selected
                  ? Icon(Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary)
                  : null,
              onTap: () {
                provider.setFormulaFontSize(size);
                Navigator.pop(context);
              },
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
