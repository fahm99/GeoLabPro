import 'package:flutter/material.dart';
import '../../../widgets/custom_app_bar.dart';

// شاشة الإشعارات
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // Sample notifications data
  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'تقرير الفحص جاهز',
      'body': 'تم إنشاء تقرير فحص التربة الخاص بك وجاهز للمشاهدة',
      'time': 'قبل 10 دقائق',
      'isRead': false,
    },
    {
      'title': 'اختبار جديد مجدول',
      'body': 'لديك اختبار جديد مجدول لفحص التربة غداً في الساعة 10:00 صباحاً',
      'time': 'قبل ساعة',
      'isRead': true,
    },
    {
      'title': 'تحديث التطبيق',
      'body': 'يتوفر إصدار جديد من التطبيق بتحسينات وأمان محسّن',
      'time': 'قبل يوم',
      'isRead': true,
    },
    {
      'title': 'تذكير الفحص الدوري',
      'body': 'تذكير بإجراء فحص دوري للتربة وفقاً للجدول المحدد',
      'time': 'قبل 3 أيام',
      'isRead': true,
    },
  ];

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification['isRead'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم وضع علامة على جميع الإشعارات كمقروءة'),
      ),
    );
  }

  void _deleteNotification(int index) {
    setState(() {
      _notifications.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حذف الإشعار'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'الإشعارات',

        actions: [
          IconButton(
            onPressed: _markAllAsRead,
            icon: const Icon(Icons.mark_email_read),
          ),
        ],
      ),
      body: _notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 80,
                    color: Color(0xFF9CA3AF),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'لا توجد إشعارات',
                    style: TextStyle(
                      fontSize: 20,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'ستظهر الإشعارات هنا عند توفرها',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: notification['isRead']
                        ? Colors.white
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: notification['isRead']
                              ? Colors.transparent
                              : const Color(0xFFE5AF24),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: notification['isRead']
                                ? const Color(0xFF9CA3AF)
                                : const Color(0xFFE5AF24),
                            width: 2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification['title'],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: notification['isRead']
                                    ? const Color(0xFF1F2937)
                                    : const Color(0xFF92400E),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notification['body'],
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              notification['time'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _deleteNotification(index),
                        icon: const Icon(
                          Icons.delete,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
