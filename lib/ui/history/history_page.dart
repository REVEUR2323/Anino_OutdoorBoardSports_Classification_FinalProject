import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../core/models/detection_record.dart';
import '../../core/models/history_filter.dart';
import '../../core/models/record_filter.dart';
import '../../core/services/detection_storage_service.dart';
import '../detection/detection_result_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  HistoryFilter _filter = const HistoryFilter();

  @override
  Widget build(BuildContext context) {
    final storage = DetectionStorageService.instance;
    final records = storage.getAdvancedFilteredRecords(
      verificationFilter: _filter.verificationFilter,
      classIndex: _filter.classIndex,
      isCorrect: _filter.isCorrect,
    );
    final totalRecords = storage.records.length;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.accentCyan.withOpacity(0.1),
                  AppColors.accentTeal.withOpacity(0.05),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.history_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Scan History',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _filter.hasActiveFilters
                                ? '${records.length} of $totalRecords records'
                                : '$totalRecords scan${totalRecords == 1 ? '' : 's'} recorded',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _FilterButton(
                      filter: _filter,
                      onFilterChanged: (newFilter) {
                        setState(() => _filter = newFilter);
                      },
                    ),
                  ],
                ),
                if (_filter.hasActiveFilters) ...[
                  const SizedBox(height: 12),
                  _ActiveFilterChips(
                    filter: _filter,
                    onFilterChanged: (newFilter) {
                      setState(() => _filter = newFilter);
                    },
                  ),
                ],
              ],
            ),
          ),

          // Content
          if (records.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.waves_rounded,
                        size: 48,
                        color: AppColors.accentCyan.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No scans yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Start scanning boards to see your history',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: records.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final record = records[index];
                  return _buildRecordCard(context, record);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, DetectionRecord record) {
    final isCorrect = record.isCorrect;
    final colorIndex = record.predictedIndex % AppColors.classColors.length;
    final accentColor = AppColors.classColors[colorIndex];

    return GestureDetector(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DetectionResultPage(
              detectedClassName: record.predictedClass,
              confidence: record.confidence * 100,
              scores: record.scores,
              recordId: record.id,
            ),
          ),
        );
        // Refresh the list when returning (in case verification status changed)
        if (mounted) setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accentColor.withOpacity(0.15),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Board image
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accentColor.withOpacity(0.2),
                    accentColor.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Image.asset(
                  AppColors.getImagePath(colorIndex),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.surfing,
                    color: accentColor,
                    size: 26,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          record.predictedClass,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (record.isVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 12,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Verified',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Selected: ${record.groundTruthClass}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isCorrect ? Icons.check : Icons.close,
                        size: 14,
                        color: isCorrect ? Colors.green : Colors.red,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${(record.confidence * 100).toStringAsFixed(1)}% confidence',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatTimestamp(record.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inDays < 1) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
    }
  }
}

/// Filter button that opens a bottom sheet with filter options.
class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.filter,
    required this.onFilterChanged,
  });

  final HistoryFilter filter;
  final ValueChanged<HistoryFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          onPressed: () => _showFilterSheet(context),
          icon: const Icon(Icons.filter_list),
          color: filter.hasActiveFilters
              ? AppColors.primaryOrange
              : AppColors.textSecondary,
        ),
        if (filter.hasActiveFilters)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: AppColors.primaryOrange,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${filter.activeFilterCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FilterBottomSheet(
        filter: filter,
        onFilterChanged: onFilterChanged,
      ),
    );
  }
}

/// Bottom sheet with filter options.
class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet({
    required this.filter,
    required this.onFilterChanged,
  });

  final HistoryFilter filter;
  final ValueChanged<HistoryFilter> onFilterChanged;

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late HistoryFilter _tempFilter;

  @override
  void initState() {
    super.initState();
    _tempFilter = widget.filter;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Text(
                'Filter History',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    _tempFilter = const HistoryFilter();
                  });
                },
                child: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Verification filter
          const Text(
            'Verification Status',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: RecordFilter.values.map((f) {
              final isSelected = _tempFilter.verificationFilter == f;
              return ChoiceChip(
                label: Text(f.label),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _tempFilter = _tempFilter.copyWith(verificationFilter: f);
                  });
                },
                selectedColor: AppColors.primaryOrange.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primaryOrange : AppColors.textPrimary,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Correct/incorrect filter
          const Text(
            'Result',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _tempFilter.isCorrect == null,
                onSelected: (selected) {
                  setState(() {
                    _tempFilter = _tempFilter.copyWith(clearIsCorrect: true);
                  });
                },
                selectedColor: AppColors.primaryOrange.withOpacity(0.2),
              ),
              ChoiceChip(
                label: const Text('Correct'),
                selected: _tempFilter.isCorrect == true,
                onSelected: (selected) {
                  setState(() {
                    _tempFilter = _tempFilter.copyWith(isCorrect: true);
                  });
                },
                selectedColor: Colors.green.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: _tempFilter.isCorrect == true
                      ? Colors.green
                      : AppColors.textPrimary,
                ),
              ),
              ChoiceChip(
                label: const Text('Incorrect'),
                selected: _tempFilter.isCorrect == false,
                onSelected: (selected) {
                  setState(() {
                    _tempFilter = _tempFilter.copyWith(isCorrect: false);
                  });
                },
                selectedColor: Colors.red.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: _tempFilter.isCorrect == false
                      ? Colors.red
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Class filter
          const Text(
            'Board Type',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AppColors.classNames.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  final isSelected = _tempFilter.classIndex == null;
                  return ChoiceChip(
                    label: const Text('All'),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _tempFilter = _tempFilter.copyWith(clearClassIndex: true);
                      });
                    },
                    selectedColor: AppColors.primaryOrange.withOpacity(0.2),
                  );
                }
                final classIndex = index - 1;
                final isSelected = _tempFilter.classIndex == classIndex;
                return ChoiceChip(
                  label: Text(AppColors.classNames[classIndex]),
                  selected: isSelected,
                  avatar: CircleAvatar(
                    backgroundColor: AppColors.classColors[classIndex],
                    radius: 8,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      _tempFilter = _tempFilter.copyWith(classIndex: classIndex);
                    });
                  },
                  selectedColor: AppColors.classColors[classIndex].withOpacity(0.2),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Apply button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onFilterChanged(_tempFilter);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Apply Filters',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Shows active filter chips that can be tapped to remove.
class _ActiveFilterChips extends StatelessWidget {
  const _ActiveFilterChips({
    required this.filter,
    required this.onFilterChanged,
  });

  final HistoryFilter filter;
  final ValueChanged<HistoryFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (filter.verificationFilter != RecordFilter.all)
          _buildChip(
            label: filter.verificationFilter.label,
            color: filter.verificationFilter == RecordFilter.verified
                ? Colors.green
                : Colors.orange,
            onRemove: () {
              onFilterChanged(
                filter.copyWith(verificationFilter: RecordFilter.all),
              );
            },
          ),
        if (filter.isCorrect != null)
          _buildChip(
            label: filter.isCorrect! ? 'Correct' : 'Incorrect',
            color: filter.isCorrect! ? Colors.green : Colors.red,
            onRemove: () {
              onFilterChanged(filter.copyWith(clearIsCorrect: true));
            },
          ),
        if (filter.classIndex != null)
          _buildChip(
            label: AppColors.classNames[filter.classIndex!],
            color: AppColors.classColors[filter.classIndex!],
            onRemove: () {
              onFilterChanged(filter.copyWith(clearClassIndex: true));
            },
          ),
      ],
    );
  }

  Widget _buildChip({
    required String label,
    required Color color,
    required VoidCallback onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              Icons.close,
              size: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
