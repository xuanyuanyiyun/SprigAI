import 'dart:async';
import 'dart:math';
import '../models/risk_event.dart';

enum RiskClassification {
  safe,
  lowRisk,
  mediumRisk,
  highRisk,
  blocked,
}

class ContentAnalysisResult {
  final RiskClassification classification;
  final double confidence;
  final List<RiskCategory> detectedCategories;
  final String? explanation;
  final DateTime timestamp;

  ContentAnalysisResult({
    required this.classification,
    required this.confidence,
    required this.detectedCategories,
    this.explanation,
    required this.timestamp,
  });
}

class LocalAIService {
  bool _isInitialized = false;
  ModelStatus _modelStatus = ModelStatus.notLoaded;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    _modelStatus = ModelStatus.ready;
    _isInitialized = true;
  }

  Future<ContentAnalysisResult> analyzeText(String text) async {
    if (!_isInitialized) await initialize();

    await Future.delayed(const Duration(milliseconds: 100));
    
    final lowerText = text.toLowerCase();
    final categories = <RiskCategory>[];
    double maxRisk = 0.0;

    final riskyPatterns = {
      RiskCategory.pornographic: ['adult', 'porn', 'xxx', 'nude', '18+'],
      RiskCategory.violent: ['violence', 'kill', 'blood', 'gore'],
      RiskCategory.gambling: ['casino', 'bet', 'poker', 'lottery'],
      RiskCategory.scam: ['prize', 'winner', 'urgent', 'account suspended'],
    };

    for (final entry in riskyPatterns.entries) {
      for (final pattern in entry.value) {
        if (lowerText.contains(pattern)) {
          categories.add(entry.key);
          maxRisk = max(maxRisk, 0.7 + Random().nextDouble() * 0.3);
          break;
        }
      }
    }

    if (categories.isEmpty) {
      return ContentAnalysisResult(
        classification: RiskClassification.safe,
        confidence: 0.95,
        detectedCategories: [],
        explanation: '内容安全',
        timestamp: DateTime.now(),
      );
    }

    return ContentAnalysisResult(
      classification: _riskToClassification(maxRisk),
      confidence: maxRisk,
      detectedCategories: categories,
      explanation: '检测到风险内容',
      timestamp: DateTime.now(),
    );
  }

  Future<ContentAnalysisResult> analyzeUrl(String url, String? pageContent) async {
    if (!_isInitialized) await initialize();

    final uri = Uri.tryParse(url);
    if (uri == null) {
      return ContentAnalysisResult(
        classification: RiskClassification.safe,
        confidence: 0.5,
        detectedCategories: [],
        timestamp: DateTime.now(),
      );
    }

    final domain = uri.host.toLowerCase();
    
    final blockedDomains = [
      'example-adult.com',
      'gambling-site.net',
    ];

    if (blockedDomains.any((d) => domain.contains(d))) {
      return ContentAnalysisResult(
        classification: RiskClassification.blocked,
        confidence: 0.98,
        detectedCategories: [RiskCategory.other],
        explanation: '已知风险域名',
        timestamp: DateTime.now(),
      );
    }

    if (pageContent != null && pageContent.isNotEmpty) {
      return analyzeText(pageContent);
    }

    return ContentAnalysisResult(
      classification: RiskClassification.safe,
      confidence: 0.6,
      detectedCategories: [],
      explanation: 'URL基础检查通过',
      timestamp: DateTime.now(),
    );
  }

  Future<ContentAnalysisResult> analyzeApp(String appName, String? appDescription) async {
    if (!_isInitialized) await initialize();

    await Future.delayed(const Duration(milliseconds: 50));

    final riskyApps = {
      RiskCategory.gambling: ['扑克', '麻将', '彩票', '赌场', '德州'],
      RiskCategory.pornographic: ['成人', '美女', '写真', '午夜'],
    };

    for (final entry in riskyApps.entries) {
      for (final keyword in entry.value) {
        if (appName.contains(keyword) || 
            (appDescription?.contains(keyword) ?? false)) {
          return ContentAnalysisResult(
            classification: RiskClassification.highRisk,
            confidence: 0.9,
            detectedCategories: [entry.key],
            explanation: '检测到风险应用',
            timestamp: DateTime.now(),
          );
        }
      }
    }

    return ContentAnalysisResult(
      classification: RiskClassification.safe,
      confidence: 0.8,
      detectedCategories: [],
      explanation: '应用安全',
      timestamp: DateTime.now(),
    );
  }

  RiskClassification _riskToClassification(double risk) {
    if (risk >= 0.9) return RiskClassification.blocked;
    if (risk >= 0.7) return RiskClassification.highRisk;
    if (risk >= 0.5) return RiskClassification.mediumRisk;
    if (risk >= 0.3) return RiskClassification.lowRisk;
    return RiskClassification.safe;
  }

  ModelStatus get status => _modelStatus;
  bool get isReady => _modelStatus == ModelStatus.ready;
}

enum ModelStatus {
  notLoaded,
  loading,
  ready,
  cloudFallback,
  error,
}
