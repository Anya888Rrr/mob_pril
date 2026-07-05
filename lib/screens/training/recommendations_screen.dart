import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/client_recommendation_model.dart';
import '../../services/training_service.dart';
import '../../l10n/app_localizations.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  final TrainingService _trainingService = TrainingService();
  late Future<List<ClientRecommendation>> _recommendationsFuture;

  @override
  void initState() {
    super.initState();
    _recommendationsFuture = _trainingService.getRecommendations();
  }

  void _refreshRecommendations() {
    setState(() {
      _recommendationsFuture = _trainingService.getRecommendations();
    });
  }

  Future<void> _markAsRead(ClientRecommendation recommendation) async {
    if (recommendation.isRead) return;

    try {
      await _trainingService.markAsRead(recommendation.id);
      _refreshRecommendations();
      if (mounted) {
        Navigator.pop(context, true); // Возвращаем true для обновления счетчика
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recommendations),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshRecommendations,
            tooltip: l10n.refresh,
          ),
        ],
      ),
      body: FutureBuilder<List<ClientRecommendation>>(
        future: _recommendationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.errorLoadingRecommendations,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _refreshRecommendations,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          final recommendations = snapshot.data ?? [];
          final unreadRecommendations = recommendations.where((r) => !r.isRead).toList();
          final readRecommendations = recommendations.where((r) => r.isRead).toList();

          if (recommendations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.message_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noRecommendations,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.translate('trainersWillSend'),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _refreshRecommendations();
              await _recommendationsFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (unreadRecommendations.isNotEmpty) ...[
                  Text(
                    '${l10n.translate('unread')} (${unreadRecommendations.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...unreadRecommendations.map((rec) => _buildRecommendationCard(rec, l10n)),
                  const SizedBox(height: 24),
                ],
                if (readRecommendations.isNotEmpty) ...[
                  Text(
                    l10n.translate('read'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...readRecommendations.map((rec) => _buildRecommendationCard(rec, l10n)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecommendationCard(ClientRecommendation recommendation, AppLocalizations l10n) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: recommendation.isRead ? 1 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: recommendation.isRead
            ? BorderSide.none
            : BorderSide(
                color: Theme.of(context).primaryColor.withOpacity(0.5),
                width: 2,
              ),
      ),
      child: InkWell(
        onTap: () => _showRecommendationDetail(recommendation),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                recommendation.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!recommendation.isRead)
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.translate('from')}: ${recommendation.trainerName}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                recommendation.content,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                DateFormat('MMM dd, yyyy • HH:mm').format(recommendation.createdAt),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRecommendationDetail(ClientRecommendation recommendation) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(recommendation.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${l10n.translate('from')}: ${recommendation.trainerName}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                recommendation.content,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                DateFormat('MMM dd, yyyy • HH:mm').format(recommendation.createdAt),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (!recommendation.isRead) {
                await _markAsRead(recommendation);
                if (mounted) {
                  Navigator.pop(context, true);
                }
              }
            },
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}

