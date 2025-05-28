import 'package:flutter/material.dart';

class StatusItem {
  final String title;
  final String value;
  final IconData icon;
  final Color? valueColor;

  StatusItem({
    required this.title,
    required this.value,
    required this.icon,
    this.valueColor,
  });
}

class StatusCard extends StatelessWidget {
  final String title;
  final List<StatusItem> items;

  const StatusCard({
    Key? key,
    required this.title,
    required this.items,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...items.map((item) => _buildStatusItem(context, item)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(BuildContext context, StatusItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(item.icon, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              item.title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            item.value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: item.valueColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
} 