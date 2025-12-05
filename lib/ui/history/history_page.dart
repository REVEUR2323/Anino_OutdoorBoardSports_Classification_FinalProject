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

class _HistoryPageState extends State<HistoryPage> with SingleTickerProviderStateMixin {
  HistoryFilter _filter = const HistoryFilter();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          switch (_tabController.index) {
            case 0:
              _filter = _filter.copyWith(verificationFilter: RecordFilter.all);
              break;
            case 1:
              _filter = _filter.copyWith(verificationFilter: RecordFilter.verified);
              break;
            case 2:
              _filter = _filter.copyWith(verificationFilter: RecordFilter.notVerified);
              break;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = DetectionStorageService.instance;
    final records = storage.getAdvancedFilteredRecords(
      verificationFilter: _filter.verificationFilter,
      classIndex: _filter.classIndex,
      isCorrect: _filter.isCorrect,
    );
    final totalRecords = storage.records.length;
    final verifiedCount = storage.getFilteredRecords(RecordFilter.verified).length;
    final correctCount = storage.records.where((r) => r.isCorrect).length;

    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            // Collapsible header with stats
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primaryOrange.withOpacity(0.08),
                      AppColors.backgroundCream,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'History',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                              letterSpacing: -1,
                            ),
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
                    const SizedBox(height: 16),
                    // Stats row
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.qr_code_scanner_rounded,
                            iconColor: AppColors.primaryOrange,
                            label: 'Scans',
                            value: '$totalRecords',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.verified_rounded,
                            iconColor: AppColors.accentTeal,
                            label: 'Verified',
                            value: '$verifiedCount',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.check_circle_outline_rounded,
                            iconColor: Colors.green,
                            label: 'Correct',
                            value: '$correctCount',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.percent_rounded,
                            iconColor: AppColors.accentCyan,
                            label: 'Accuracy',
                            value: totalRecords > 0
                                ? '${((correctCount / totalRecords) * 100).toStringAsFixed(0)}%'
                                : '--',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Tab bar
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primaryOrange,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primaryOrange,
                  indicatorWeight: 3,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(text: 'All'),
                    Tab(text: 'Verified'),
                    Tab(text: 'Pending'),
                  ],
                ),
              ),
            ),
          ],
          body: records.isEmpty
              ? _buildEmptyState()
              : _buildRecordsList(records),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryOrange.withOpacity(0.1),
                  AppColors.accentTeal.withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.surfing_rounded,
              size: 56,
              color: AppColors.primaryOrange.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No scans yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start scanning boards to build your history',
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsList(List<DetectionRecord> records) {
    // Group records by date
    final groupedRecords = <String, List<DetectionRecord>>{};
    for (final record in records) {
      final dateKey = _getDateKey(record.timestamp);
      groupedRecords.putIfAbsent(dateKey, () => []).add(record);
    }

    final dateKeys = groupedRecords.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: dateKeys.length,
      itemBuilder: (context, index) {
        final dateKey = dateKeys[index];
        final dateRecords = groupedRecords[dateKey]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date header
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      dateKey,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryOrange,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.textSecondary.withOpacity(0.15),
                    ),
                  ),
                ],
              ),
            ),
            // Records for this date
            ...dateRecords.map((record) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildRecordTile(context, record),
            )),
          ],
        );
      },
    );
  }

  String _getDateKey(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final recordDate = DateTime(timestamp.year, timestamp.month, timestamp.day);

    if (recordDate == today) return 'Today';
    if (recordDate == yesterday) return 'Yesterday';
    if (now.difference(timestamp).inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[timestamp.weekday - 1];
    }
    return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
  }

  Widget _buildRecordTile(BuildContext context, DetectionRecord record) {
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
        if (mounted) setState(() {});
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Board image
              Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accentColor.withOpacity(0.2)),
                ),
                child: Image.asset(
                  AppColors.getImagePath(colorIndex),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.surfing,
                    color: accentColor,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            record.predictedClass,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isCorrect
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${(record.confidence * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isCorrect ? Colors.green : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            record.groundTruthClass,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary.withOpacity(0.8),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (record.isVerified)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(
                              Icons.verified_rounded,
                              size: 14,
                              color: AppColors.accentTeal,
                            ),
                          ),
                        Text(
                          _formatTime(record.timestamp),
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary.withOpacity(0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour > 12 ? timestamp.hour - 12 : timestamp.hour;
    final period = timestamp.hour >= 12 ? 'PM' : 'AM';
    return '${hour == 0 ? 12 : hour}:${timestamp.minute.toString().padLeft(2, '0')} $period';
  }
}

// Stat card widget
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 12, color: iconColor),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: AppColors.textSecondary.withOpacity(0.8),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// Sliver tab bar delegate
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverTabBarDelegate(this.tabBar);
  final TabBar tabBar;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.backgroundCream,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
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
