import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  bool _darkMode = false;
  String _language = 'العربية';
  String _currency = 'الليرة السورية';

  final List<String> _languages = ['العربية', 'English'];
  final List<String> _currencies = [
    'الليرة السورية',
    'الدولار الأمريكي',
    'اليورو'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('الإعدادات'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Section
            _buildSectionHeader('الحساب'),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.person,
                title: 'الملف الشخصي',
                subtitle: 'تعديل معلوماتك الشخصية',
                onTap: () {
                  Navigator.pushNamed(context, '/profile');
                },
              ),
              _buildSettingsTile(
                icon: Icons.security,
                title: 'الأمان وكلمة المرور',
                subtitle: 'تغيير كلمة المرور والإعدادات الأمنية',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة إعدادات الأمان قيد التطوير'),
                    ),
                  );
                },
              ),
              _buildSettingsTile(
                icon: Icons.payment,
                title: 'طرق الدفع',
                subtitle: 'إدارة طرق الدفع والفواتير',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة طرق الدفع قيد التطوير'),
                    ),
                  );
                },
              ),
            ]),

            const SizedBox(height: 24),

            // Notifications Section
            _buildSectionHeader('الإشعارات'),
            _buildSettingsCard([
              _buildSwitchTile(
                icon: Icons.notifications,
                title: 'تفعيل الإشعارات',
                subtitle: 'تلقي إشعارات حول النشاطات المهمة',
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
              ),
              _buildSwitchTile(
                icon: Icons.email,
                title: 'إشعارات البريد الإلكتروني',
                subtitle: 'تلقي إشعارات عبر البريد الإلكتروني',
                value: _emailNotifications,
                onChanged: _notificationsEnabled
                    ? (value) {
                        setState(() {
                          _emailNotifications = value;
                        });
                      }
                    : null,
              ),
              _buildSwitchTile(
                icon: Icons.sms,
                title: 'إشعارات الرسائل النصية',
                subtitle: 'تلقي إشعارات عبر الرسائل النصية',
                value: _smsNotifications,
                onChanged: _notificationsEnabled
                    ? (value) {
                        setState(() {
                          _smsNotifications = value;
                        });
                      }
                    : null,
              ),
            ]),

            const SizedBox(height: 24),

            // App Preferences Section
            _buildSectionHeader('تفضيلات التطبيق'),
            _buildSettingsCard([
              _buildSwitchTile(
                icon: Icons.dark_mode,
                title: 'الوضع المظلم',
                subtitle: 'تفعيل المظهر المظلم للتطبيق',
                value: _darkMode,
                onChanged: (value) {
                  setState(() {
                    _darkMode = value;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة الوضع المظلم قيد التطوير'),
                    ),
                  );
                },
              ),
              _buildDropdownTile(
                icon: Icons.language,
                title: 'اللغة',
                subtitle: 'اختيار لغة التطبيق',
                value: _language,
                items: _languages,
                onChanged: (value) {
                  setState(() {
                    _language = value!;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة تغيير اللغة قيد التطوير'),
                    ),
                  );
                },
              ),
              _buildDropdownTile(
                icon: Icons.monetization_on,
                title: 'العملة',
                subtitle: 'اختيار العملة المفضلة',
                value: _currency,
                items: _currencies,
                onChanged: (value) {
                  setState(() {
                    _currency = value!;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة تغيير العملة قيد التطوير'),
                    ),
                  );
                },
              ),
            ]),

            const SizedBox(height: 24),

            // Business Section
            _buildSectionHeader('الأعمال'),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.store,
                title: 'منتجاتي',
                subtitle: 'إدارة المنتجات التي أعرضها للبيع',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة إدارة المنتجات قيد التطوير'),
                    ),
                  );
                },
              ),
              _buildSettingsTile(
                icon: Icons.gavel,
                title: 'مزاداتي',
                subtitle: 'إدارة المزادات التي أنشأتها',
                onTap: () {
                  Navigator.pushNamed(context, '/auctions');
                },
              ),
              _buildSettingsTile(
                icon: Icons.analytics,
                title: 'إحصائيات المبيعات',
                subtitle: 'عرض تقارير وإحصائيات المبيعات',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة إحصائيات المبيعات قيد التطوير'),
                    ),
                  );
                },
              ),
              _buildSettingsTile(
                icon: Icons.card_membership,
                title: 'الاشتراكات',
                subtitle: 'إدارة اشتراكاتك وترقية حسابك',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة الاشتراكات قيد التطوير'),
                    ),
                  );
                },
              ),
            ]),

            const SizedBox(height: 24),

            // Support Section
            _buildSectionHeader('الدعم والمساعدة'),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.help,
                title: 'مركز المساعدة',
                subtitle: 'الأسئلة الشائعة والدعم الفني',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة مركز المساعدة قيد التطوير'),
                    ),
                  );
                },
              ),
              _buildSettingsTile(
                icon: Icons.contact_support,
                title: 'تواصل معنا',
                subtitle: 'إرسال رسالة للدعم الفني',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة التواصل قيد التطوير'),
                    ),
                  );
                },
              ),
              _buildSettingsTile(
                icon: Icons.star_rate,
                title: 'تقييم التطبيق',
                subtitle: 'قيم تجربتك مع التطبيق',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('شكراً لك! ميزة التقييم قيد التطوير'),
                    ),
                  );
                },
              ),
            ]),

            const SizedBox(height: 24),

            // Legal Section
            _buildSectionHeader('قانوني'),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.privacy_tip,
                title: 'سياسة الخصوصية',
                subtitle: 'اطلع على سياسة الخصوصية',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة سياسة الخصوصية قيد التطوير'),
                    ),
                  );
                },
              ),
              _buildSettingsTile(
                icon: Icons.description,
                title: 'شروط الاستخدام',
                subtitle: 'اطلع على شروط وأحكام الاستخدام',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ميزة شروط الاستخدام قيد التطوير'),
                    ),
                  );
                },
              ),
            ]),

            const SizedBox(height: 24),

            // App Info
            _buildSectionHeader('معلومات التطبيق'),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.info,
                title: 'حول التطبيق',
                subtitle: 'الإصدار 1.0.0',
                onTap: () {
                  _showAboutDialog();
                },
              ),
            ]),

            const SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _showLogoutDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue.shade600),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 12,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: onChanged != null ? Colors.blue.shade600 : Colors.grey.shade400,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: onChanged != null ? Colors.black : Colors.grey.shade400,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color:
              onChanged != null ? Colors.grey.shade600 : Colors.grey.shade400,
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue,
      ),
    );
  }

  Widget _buildDropdownTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue.shade600),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 12,
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('حول التطبيق'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'السوق السورية الإلكترونية',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text('الإصدار: 1.0.0'),
              SizedBox(height: 8),
              Text(
                'تطبيق للبيع والشراء والمزادات الإلكترونية في سوريا. يوفر منصة آمنة وسهلة للتجارة الإلكترونية.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('موافق'),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تسجيل الخروج'),
          content: const Text('هل أنت متأكد من أنك تريد تسجيل الخروج؟'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              },
              child: const Text(
                'تسجيل الخروج',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}
