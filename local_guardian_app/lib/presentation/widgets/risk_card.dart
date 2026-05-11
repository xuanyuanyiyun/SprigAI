import 'package:flutter/material.dart';
import '../../data/models/risk_event.dart';

class RiskCard extends StatelessWidget {
  final RiskEvent riskEvent;
  final VoidCallback? onTap;

  const RiskCard({
    super.key,
    required this.riskEvent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _getBackgroundColor(),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _getBorderColor()),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getIconBackgroundColor(),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getCategoryIcon(),
                color: _getIconColor(),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getLevelBadgeColor(),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getLevelText(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _getCategoryText(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _getTextColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    riskEvent.domain,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(riskEvent.timestamp),
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Icon(_getActionIcon(), color: _getActionColor(), size: 20),
                const SizedBox(height: 4),
                Text(
                  _getActionText(),
                  style: TextStyle(fontSize: 10, color: _getActionColor()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (riskEvent.level) {
      case RiskLevel.critical:
      case RiskLevel.high:
        return const Color(0xFFFFEBEE);
      case RiskLevel.medium:
        return const Color(0xFFFFF8E1);
      case RiskLevel.low:
        return const Color(0xFFE3F2FD);
    }
  }

  Color _getBorderColor() {
    switch (riskEvent.level) {
      case RiskLevel.critical:
        return Colors.red.shade300;
      case RiskLevel.high:
        return Colors.orange.shade300;
      case RiskLevel.medium:
        return Colors.amber.shade300;
      case RiskLevel.low:
        return Colors.blue.shade200;
    }
  }

  Color _getTextColor() {
    switch (riskEvent.level) {
      case RiskLevel.critical:
      case RiskLevel.high:
        return Colors.red.shade900;
      case RiskLevel.medium:
        return Colors.amber.shade900;
      case RiskLevel.low:
        return Colors.blue.shade900;
    }
  }

  Color _getIconBackgroundColor() {
    switch (riskEvent.level) {
      case RiskLevel.critical:
      case RiskLevel.high:
        return Colors.red.shade100;
      case RiskLevel.medium:
        return Colors.amber.shade100;
      case RiskLevel.low:
        return Colors.blue.shade100;
    }
  }

  Color _getIconColor() {
    switch (riskEvent.level) {
      case RiskLevel.critical:
      case RiskLevel.high:
        return Colors.red;
      case RiskLevel.medium:
        return Colors.amber;
      case RiskLevel.low:
        return Colors.blue;
    }
  }

  Color _getLevelBadgeColor() {
    switch (riskEvent.level) {
      case RiskLevel.critical:
        return Colors.red;
      case RiskLevel.high:
        return Colors.orange;
      case RiskLevel.medium:
        return Colors.amber.shade700;
      case RiskLevel.low:
        return Colors.blue;
    }
  }

  IconData _getCategoryIcon() {
    switch (riskEvent.category) {
      case RiskCategory.pornographic:
        return Icons.no_adult_content;
      case RiskCategory.violent:
        return Icons.warning_amber;
      case RiskCategory.gambling:
        return Icons.casino;
      case RiskCategory.cyberbullying:
        return Icons.bubble_chart;
      case RiskCategory.scam:
        return Icons.phishing;
      case RiskCategory.deepfake:
        return Icons.face;
      case RiskCategory.inappropriate:
        return Icons.flag;
      case RiskCategory.other:
        return Icons.help_outline;
    }
  }

  String _getCategoryText() {
    switch (riskEvent.category) {
      case RiskCategory.pornographic:
        return '色情内容';
      case RiskCategory.violent:
        return '暴力内容';
      case RiskCategory.gambling:
        return '赌博内容';
      case RiskCategory.cyberbullying:
        return '网络欺凌';
      case RiskCategory.scam:
        return '诈骗信息';
      case RiskCategory.deepfake:
        return '深度伪造';
      case RiskCategory.inappropriate:
        return '不良内容';
      case RiskCategory.other:
        return '其他风险';
    }
  }

  String _getLevelText() {
    switch (riskEvent.level) {
      case RiskLevel.critical:
        return '严重';
      case RiskLevel.high:
        return '高危';
      case RiskLevel.medium:
        return '中等';
      case RiskLevel.low:
        return '低危';
    }
  }

  IconData _getActionIcon() {
    switch (riskEvent.action) {
      case EventAction.blocked:
        return Icons.block;
      case EventAction.warned:
        return Icons.warning;
      case EventAction.notifiedParent:
        return Icons.notifications;
      case EventAction.allowed:
        return Icons.check_circle;
      case EventAction.pendingReview:
        return Icons.rate_review;
    }
  }

  Color _getActionColor() {
    switch (riskEvent.action) {
      case EventAction.blocked:
        return Colors.red;
      case EventAction.warned:
        return Colors.amber;
      case EventAction.notifiedParent:
        return Colors.blue;
      case EventAction.allowed:
        return Colors.green;
      case EventAction.pendingReview:
        return Colors.purple;
    }
  }

  String _getActionText() {
    switch (riskEvent.action) {
      case EventAction.blocked:
        return '已拦截';
      case EventAction.warned:
        return '已警告';
      case EventAction.notifiedParent:
        return '已通知';
      case EventAction.allowed:
        return '已允许';
      case EventAction.pendingReview:
        return '待审核';
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}分钟前';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}小时前';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    } else {
      return '${time.month}/${time.day}';
    }
  }
}
