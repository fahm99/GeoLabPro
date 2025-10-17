import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';

class ReportItem extends StatelessWidget {
  final String title;
  final String date;
  final String status;
  final Color statusColor;
  final VoidCallback onViewTap;
  final VoidCallback onExportTap;
  final VoidCallback onDeleteTap;

  const ReportItem({
    super.key,
    required this.title,
    required this.date,
    required this.status,
    required this.statusColor,
    required this.onViewTap,
    required this.onExportTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'عرض',
                  backgroundColor: Colors.blue,
                  textColor: Colors.white,
                  onPressed: onViewTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CustomButton(
                  text: 'تصدير',
                  backgroundColor: Colors.grey.shade200,
                  textColor: Colors.grey.shade700,
                  onPressed: onExportTap,
                ),
              ),
              const SizedBox(width: 8),
              CustomButton(
                text: '',
                icon: Icons.delete,
                backgroundColor: Colors.red.shade100,
                textColor: Colors.red.shade600,
                onPressed: onDeleteTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
