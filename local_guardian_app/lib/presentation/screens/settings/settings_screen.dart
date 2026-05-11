import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/settings/settings_bloc.dart';
import '../../../core/constants/app_constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('设置'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SettingsLoaded) {
            return SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('通知设置'),
                  _buildSettingsCard([
                    _buildSwitchTile(
                      icon: Icons.notifications_outlined,
                      title: '风险通知',
                      subtitle: '有风险事件时发送通知',
                      value: state.notificationsEnabled,
                      onChanged: (value) {
                        context.read<SettingsBloc>().add(UpdateNotifications(value));
                      },
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _buildSectionTitle('隐私设置'),
                  _buildSettingsCard([
                    _buildSwitchTile(
                      icon: Icons.lock_outline,
                      title: '隐私优先模式',
                      subtitle: '所有数据本地处理，不上传云端',
                      value: state.privacyMode,
                      onChanged: (value) {
                        context.read<SettingsBloc>().add(UpdatePrivacyMode(value));
                      },
                    ),
                    const Divider(height: 1),
                    _buildSwitchTile(
                      icon: Icons.sync,
                      title: '自动同步',
                      subtitle: '在Wi-Fi环境下自动同步数据',
                      value: state.autoSync,
                      onChanged: (value) {
                        context.read<SettingsBloc>().add(UpdateAutoSync(value));
                      },
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _buildSectionTitle('外观设置'),
                  _buildSettingsCard([
                    _buildSwitchTile(
                      icon: Icons.dark_mode_outlined,
                      title: '深色模式',
                      subtitle: '使用深色主题',
                      value: state.darkMode,
                      onChanged: (value) {
                        context.read<SettingsBloc>().add(UpdateDarkMode(value));
                      },
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _buildSectionTitle('数据管理'),
                  _buildSettingsCard([
                    _buildActionTile(
                      icon: Icons.family_restroom_outlined,
                      title: '管理孩子信息',
                      onTap: () => Navigator.pushNamed(context, '/manage-children'),
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.delete_outline,
                      title: '清除所有数据',
                      subtitle: '删除所有本地存储的数据',
                      titleColor: AppColors.error,
                      onTap: () => _showClearDataDialog(context),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _buildSectionTitle('关于'),
                  _buildSettingsCard([
                    _buildInfoTile(
                      icon: Icons.info_outline,
                      title: '版本',
                      value: '1.0.0',
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.description_outlined,
                      title: '用户协议',
                      onTap: () {},
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.privacy_tip_outlined,
                      title: '隐私政策',
                      onTap: () {},
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.help_outline,
                      title: '帮助与反馈',
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 32),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            color: AppColors.primary,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '护苗AI卫士',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '守护孩子健康上网',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.cardShadow,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (titleColor ?? AppColors.primary).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: titleColor ?? AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除所有数据'),
        content: const Text(
          '确定要清除所有本地存储的数据吗？此操作不可撤销。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<SettingsBloc>().add(const ClearAllData());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('数据已清除')),
              );
            },
            child: const Text('确定', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
