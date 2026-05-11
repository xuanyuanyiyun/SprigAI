import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../blocs/dashboard/dashboard_bloc.dart';
import '../../widgets/adaptive_layout.dart';
import '../../widgets/privacy_badge.dart';
import '../../widgets/usage_chart.dart';
import '../../widgets/risk_card.dart';
import '../../widgets/stat_card.dart';
import '../settings/settings_screen.dart';
import 'desktop_children_screen.dart';
import 'desktop_report_screen.dart';

class DesktopMainScreen extends StatefulWidget {
  const DesktopMainScreen({super.key});

  @override
  State<DesktopMainScreen> createState() => _DesktopMainScreenState();
}

class _DesktopMainScreenState extends State<DesktopMainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return DesktopScaffold(
      selectedIndex: _selectedIndex,
      navigationItems: [
        NavigationItem(
          icon: Icons.dashboard_outlined,
          label: '仪表盘',
          onTap: () => setState(() => _selectedIndex = 0),
        ),
        NavigationItem(
          icon: Icons.child_care_outlined,
          label: '孩子管理',
          onTap: () => setState(() => _selectedIndex = 1),
        ),
        NavigationItem(
          icon: Icons.security_outlined,
          label: '安全中心',
          onTap: () => setState(() => _selectedIndex = 2),
        ),
        NavigationItem(
          icon: Icons.bar_chart_outlined,
          label: '数据报告',
          onTap: () => setState(() => _selectedIndex = 3),
        ),
        NavigationItem(
          icon: Icons.settings_outlined,
          label: '系统设置',
          onTap: () => setState(() => _selectedIndex = 4),
        ),
      ],
      body: _buildBody(),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
          onPressed: () {},
          tooltip: '通知',
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.help_outline, color: AppColors.textPrimary),
          onPressed: () {},
          tooltip: '帮助',
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return const DesktopChildrenScreen();
      case 2:
        return _buildSecurityCenter();
      case 3:
        return const DesktopReportScreen();
      case 4:
        return const SettingsScreen();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is DashboardLoaded) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(state),
                const SizedBox(height: 32),
                _buildStatsRow(state),
                const SizedBox(height: 32),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildUsageTrendCard(state),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _buildQuickActionsCard(),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                _buildRecentRisksCard(state),
              ],
            ),
          );
        }

        return const Center(child: Text('欢迎使用护苗AI卫士'));
      },
    );
  }

  Widget _buildHeader(DashboardLoaded state) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    '欢迎回来',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user, color: AppColors.success, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '安全指数 ${state.safeScore}',
                          style: TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '正在守护 ${state.selectedChild.name} 的上网安全',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        const PrivacyBadge(),
      ],
    );
  }

  Widget _buildStatsRow(DashboardLoaded state) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.access_time,
            title: '今日屏幕时间',
            value: state.todayStats?.formattedScreenTime ?? '--',
            subtitle: '较昨日',
            change: '-15%',
            isPositive: true,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildStatCard(
            icon: Icons.block,
            title: '风险拦截',
            value: '${state.blockedCount}',
            subtitle: '本周',
            change: '+3',
            isPositive: false,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildStatCard(
            icon: Icons.devices,
            title: '守护设备',
            value: '${state.connectedDevices}',
            subtitle: '在线',
            change: null,
            isPositive: null,
            color: AppColors.info,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildStatCard(
            icon: Icons.pending_actions,
            title: '待审核',
            value: '${state.pendingReviewCount}',
            subtitle: '风险事件',
            change: null,
            isPositive: null,
            color: AppColors.error,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    String? change,
    bool? isPositive,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              if (change != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPositive == true
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositive == true ? Icons.trending_down : Icons.trending_up,
                        size: 14,
                        color: isPositive == true ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        change,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isPositive == true ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            value,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageTrendCard(DashboardLoaded state) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '本周使用时长趋势',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  _buildLegendItem('学习', AppColors.success),
                  const SizedBox(width: 16),
                  _buildLegendItem('娱乐', AppColors.warning),
                  const SizedBox(width: 16),
                  _buildLegendItem('游戏', AppColors.error),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 280,
            child: UsageChart(data: state.weeklyStats),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '快捷操作',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _buildActionItem(Icons.person_add_outlined, '添加孩子', '新增监护对象'),
          const SizedBox(height: 12),
          _buildActionItem(Icons.device_hub_outlined, '添加设备', '绑定新设备'),
          const SizedBox(height: 12),
          _buildActionItem(Icons.schedule_outlined, '设置时间', '管理使用时段'),
          const SizedBox(height: 12),
          _buildActionItem(Icons.download_outlined, '导出报告', '生成周报/月报'),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.tips_and_updates, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      '今日建议',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '建议与孩子沟通制定周末使用规则，培养自律习惯。',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String title, String subtitle) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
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

  Widget _buildRecentRisksCard(DashboardLoaded state) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '近期风险事件',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('查看全部'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.recentRisks.isEmpty)
            _buildNoRisksState()
          else
            ...state.recentRisks.take(5).map((risk) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RiskCard(riskEvent: risk, onTap: () {}),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildNoRisksState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(Icons.verified_user, color: AppColors.success, size: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              '一切安全',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '本周未检测到风险事件，继续保持！',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityCenter() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '安全中心',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '管理内容过滤、使用时间等安全策略',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: _buildSecurityCard(
                  icon: Icons.content_filter,
                  title: '内容过滤',
                  subtitle: '拦截不良内容',
                  color: AppColors.error,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildSecurityCard(
                  icon: Icons.schedule,
                  title: '时间管理',
                  subtitle: '控制使用时长',
                  color: AppColors.primary,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildSecurityCard(
                  icon: Icons.app_blocking,
                  title: '应用管理',
                  subtitle: '限制应用使用',
                  color: AppColors.warning,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
