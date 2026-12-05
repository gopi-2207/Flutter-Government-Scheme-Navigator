import 'package:flutter/material.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() =>
      _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _applicationAlerts = true;
  bool _newUserAlerts = true;
  bool _systemAlerts = true;
  bool _twoFactorAuthentication = false;
  bool _loginAlerts = true;
  bool _autoLogout = true;
  bool _analyticsCollection = true;

  String _selectedLanguage = 'English';
  String _selectedTheme = 'System Default';
  String _selectedAutoLogout = '30 minutes';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF164489),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Admin Settings',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Settings',
            onPressed: _showResetDialog,
            icon: const Icon(
              Icons.restart_alt_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            16,
            18,
            16,
            35,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 950,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _buildHeader(),

                  const SizedBox(height: 18),

                  _buildSectionTitle(
                    'General Settings',
                    Icons.tune_rounded,
                    'Customize the administrator experience.',
                  ),

                  const SizedBox(height: 10),

                  _buildGeneralCard(),

                  const SizedBox(height: 22),

                  _buildSectionTitle(
                    'Notifications',
                    Icons.notifications_none_rounded,
                    'Control alerts and administrator notifications.',
                  ),

                  const SizedBox(height: 10),

                  _buildNotificationCard(),

                  const SizedBox(height: 22),

                  _buildSectionTitle(
                    'Security',
                    Icons.shield_outlined,
                    'Protect administrator access and account activity.',
                  ),

                  const SizedBox(height: 10),

                  _buildSecurityCard(),

                  const SizedBox(height: 22),

                  _buildSectionTitle(
                    'Data & Privacy',
                    Icons.privacy_tip_outlined,
                    'Manage application data and privacy preferences.',
                  ),

                  const SizedBox(height: 10),

                  _buildPrivacyCard(),

                  const SizedBox(height: 22),

                  _buildSectionTitle(
                    'System Information',
                    Icons.info_outline_rounded,
                    'Application and administrator system information.',
                  ),

                  const SizedBox(height: 10),

                  _buildSystemInformation(),

                  const SizedBox(height: 22),

                  _buildDangerZone(),

                  const SizedBox(height: 20),

                  _buildSaveButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF164489),
            Color(0xFF2F6DB5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius:
                  BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.settings_rounded,
              color: Colors.white,
              size: 31,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Administrator Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Configure your account, notifications, security and system preferences.',
                  style: TextStyle(
                    color: Color(0xFFEAF2FF),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    IconData icon,
    String subtitle,
  ) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius:
                BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF164489),
            size: 20,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF172B4D),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGeneralCard() {
    return _buildCard(
      children: [
        _buildDropdownTile(
          icon: Icons.language_outlined,
          title: 'Language',
          subtitle:
              'Choose the language used in the admin panel.',
          value: _selectedLanguage,
          items: const [
            'English',
            'Hindi',
            'Telugu',
            'Gujarati',
            'Tamil',
            'Kannada',
            'Malayalam',
            'Bengali',
            'Marathi',
          ],
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              _selectedLanguage = value;
            });
          },
        ),
        _buildDivider(),
        _buildDropdownTile(
          icon: Icons.palette_outlined,
          title: 'Appearance',
          subtitle:
              'Select how the admin panel should appear.',
          value: _selectedTheme,
          items: const [
            'System Default',
            'Light',
            'Dark',
          ],
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              _selectedTheme = value;
            });
          },
        ),
        _buildDivider(),
        _buildActionTile(
          icon: Icons.dashboard_customize_outlined,
          title: 'Dashboard Layout',
          subtitle:
              'Manage dashboard card and information layout.',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF94A3B8),
          ),
          onTap: _showDashboardLayoutDialog,
        ),
      ],
    );
  }

  Widget _buildNotificationCard() {
    return _buildCard(
      children: [
        _buildSwitchTile(
          icon: Icons.email_outlined,
          title: 'Email Notifications',
          subtitle:
              'Receive important administrator updates by email.',
          value: _emailNotifications,
          onChanged: (value) {
            setState(() {
              _emailNotifications = value;
            });
          },
        ),
        _buildDivider(),
        _buildSwitchTile(
          icon: Icons.notifications_active_outlined,
          title: 'Push Notifications',
          subtitle:
              'Receive real-time notifications on the device.',
          value: _pushNotifications,
          onChanged: (value) {
            setState(() {
              _pushNotifications = value;
            });
          },
        ),
        _buildDivider(),
        _buildSwitchTile(
          icon: Icons.assignment_outlined,
          title: 'Application Alerts',
          subtitle:
              'Notify when citizens submit or update applications.',
          value: _applicationAlerts,
          onChanged: (value) {
            setState(() {
              _applicationAlerts = value;
            });
          },
        ),
        _buildDivider(),
        _buildSwitchTile(
          icon: Icons.person_add_alt_1_outlined,
          title: 'New User Alerts',
          subtitle:
              'Notify when a new citizen registers.',
          value: _newUserAlerts,
          onChanged: (value) {
            setState(() {
              _newUserAlerts = value;
            });
          },
        ),
        _buildDivider(),
        _buildSwitchTile(
          icon: Icons.warning_amber_outlined,
          title: 'System Alerts',
          subtitle:
              'Receive important system and security alerts.',
          value: _systemAlerts,
          onChanged: (value) {
            setState(() {
              _systemAlerts = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildSecurityCard() {
    return _buildCard(
      children: [
        _buildSwitchTile(
          icon: Icons.verified_user_outlined,
          title: 'Two-Factor Authentication',
          subtitle:
              'Add an additional verification step when signing in.',
          value: _twoFactorAuthentication,
          onChanged: (value) {
            setState(() {
              _twoFactorAuthentication = value;
            });

            if (value) {
              _showTwoFactorDialog();
            }
          },
        ),
        _buildDivider(),
        _buildSwitchTile(
          icon: Icons.login_outlined,
          title: 'Login Alerts',
          subtitle:
              'Notify when the administrator account is accessed.',
          value: _loginAlerts,
          onChanged: (value) {
            setState(() {
              _loginAlerts = value;
            });
          },
        ),
        _buildDivider(),
        _buildSwitchTile(
          icon: Icons.timer_outlined,
          title: 'Automatic Logout',
          subtitle:
              'Automatically sign out after a period of inactivity.',
          value: _autoLogout,
          onChanged: (value) {
            setState(() {
              _autoLogout = value;
            });
          },
        ),
        if (_autoLogout) ...[
          _buildDivider(),
          _buildDropdownTile(
            icon: Icons.access_time_outlined,
            title: 'Logout After',
            subtitle:
                'Choose the inactivity timeout period.',
            value: _selectedAutoLogout,
            items: const [
              '15 minutes',
              '30 minutes',
              '1 hour',
              '2 hours',
              '4 hours',
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _selectedAutoLogout = value;
              });
            },
          ),
        ],
        _buildDivider(),
        _buildActionTile(
          icon: Icons.lock_reset_outlined,
          title: 'Change Password',
          subtitle:
              'Update your administrator account password.',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF94A3B8),
          ),
          onTap: _showChangePasswordDialog,
        ),
        _buildDivider(),
        _buildActionTile(
          icon: Icons.devices_outlined,
          title: 'Active Sessions',
          subtitle:
              'Review devices currently signed in to this account.',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF94A3B8),
          ),
          onTap: _showActiveSessionsDialog,
        ),
      ],
    );
  }

  Widget _buildPrivacyCard() {
    return _buildCard(
      children: [
        _buildSwitchTile(
          icon: Icons.analytics_outlined,
          title: 'Usage Analytics',
          subtitle:
              'Allow anonymous usage statistics for improving the application.',
          value: _analyticsCollection,
          onChanged: (value) {
            setState(() {
              _analyticsCollection = value;
            });
          },
        ),
        _buildDivider(),
        _buildActionTile(
          icon: Icons.delete_sweep_outlined,
          title: 'Clear Local Cache',
          subtitle:
              'Remove temporary data stored on this device.',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF94A3B8),
          ),
          onTap: _showClearCacheDialog,
        ),
        _buildDivider(),
        _buildActionTile(
          icon: Icons.description_outlined,
          title: 'Privacy Policy',
          subtitle:
              'View the application privacy policy.',
          trailing: const Icon(
            Icons.open_in_new_outlined,
            color: Color(0xFF94A3B8),
            size: 19,
          ),
          onTap: _showPrivacyPolicyDialog,
        ),
      ],
    );
  }

  Widget _buildSystemInformation() {
    return _buildCard(
      children: [
        _buildInfoTile(
          icon: Icons.apps_outlined,
          title: 'Application',
          value: 'Government System Navigator',
        ),
        _buildDivider(),
        _buildInfoTile(
          icon: Icons.tag_outlined,
          title: 'Version',
          value: '1.0.0',
        ),
        _buildDivider(),
        _buildInfoTile(
          icon: Icons.cloud_outlined,
          title: 'Backend',
          value: 'Firebase Ready',
        ),
        _buildDivider(),
        _buildInfoTile(
          icon: Icons.security_outlined,
          title: 'Security Status',
          value: 'Protected',
          valueColor: const Color(0xFF16A34A),
        ),
        _buildDivider(),
        _buildInfoTile(
          icon: Icons.update_outlined,
          title: 'Last System Update',
          value: '05 October 2026',
        ),
      ],
    );
  }

  Widget _buildDangerZone() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F7),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFFECACA),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEECEC),
                  borderRadius:
                      BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFDC2626),
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Danger Zone',
                      style: TextStyle(
                        color: Color(0xFF991B1B),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Actions in this section may affect your administrator account.',
                      style: TextStyle(
                        color: Color(0xFF7F1D1D),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showResetDialog,
              icon: const Icon(
                Icons.restore_rounded,
              ),
              label: const Text(
                'Reset All Settings',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    const Color(0xFFDC2626),
                side: const BorderSide(
                  color: Color(0xFFDC2626),
                ),
                padding:
                    const EdgeInsets.symmetric(
                  vertical: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _saveSettings,
        icon: const Icon(
          Icons.save_outlined,
        ),
        label: const Text(
          'Save Settings',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF164489),
          foregroundColor: Colors.white,
          elevation: 0,
          padding:
              const EdgeInsets.symmetric(
            vertical: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          _buildIconBox(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF172B4D),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: value,
            activeThumbColor: const Color(0xFF164489),
            onChanged: onChanged,
          ),
        ],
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
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          _buildIconBox(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF172B4D),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 4,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius:
                  BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: Color(0xFF164489),
                ),
                style: const TextStyle(
                  color: Color(0xFF164489),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                items: items
                    .map(
                      (item) =>
                          DropdownMenuItem<String>(
                        value: item,
                        child: Text(item),
                      ),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _buildIconBox(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF172B4D),
                        fontSize: 13.5,
                        fontWeight:
                            FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 10.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          _buildIconBox(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color:
                    valueColor ??
                    const Color(0xFF172B4D),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconBox(IconData icon) {
    return Container(
      width: 39,
      height: 39,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        icon,
        color: const Color(0xFF164489),
        size: 20,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      indent: 65,
      endIndent: 14,
      color: Color(0xFFE2E8F0),
    );
  }

  void _saveSettings() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF164489),
          ),
        );
      },
    );

    Future.delayed(
      const Duration(milliseconds: 900),
      () {
        if (!mounted) return;

        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Settings saved successfully',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  void _showChangePasswordDialog() {
    final formKey = GlobalKey<FormState>();

    final currentController =
        TextEditingController();
    final newController = TextEditingController();
    final confirmController =
        TextEditingController();

    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(20),
              ),
              title: const Row(
                children: [
                  Icon(
                    Icons.lock_reset_outlined,
                    color: Color(0xFF164489),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Change Password',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller:
                            currentController,
                        obscureText: obscureCurrent,
                        decoration:
                            _passwordDecoration(
                          'Current Password',
                          obscureCurrent,
                          () {
                            setDialogState(() {
                              obscureCurrent =
                                  !obscureCurrent;
                            });
                          },
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return 'Enter current password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        controller: newController,
                        obscureText: obscureNew,
                        decoration:
                            _passwordDecoration(
                          'New Password',
                          obscureNew,
                          () {
                            setDialogState(() {
                              obscureNew =
                                  !obscureNew;
                            });
                          },
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.length < 8) {
                            return 'Minimum 8 characters required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 13),
                      TextFormField(
                        controller:
                            confirmController,
                        obscureText: obscureConfirm,
                        decoration:
                            _passwordDecoration(
                          'Confirm Password',
                          obscureConfirm,
                          () {
                            setDialogState(() {
                              obscureConfirm =
                                  !obscureConfirm;
                            });
                          },
                        ),
                        validator: (value) {
                          if (value !=
                              newController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF164489),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (!formKey.currentState!
                        .validate()) {
                      return;
                    }

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Password changed successfully',
                        ),
                        behavior:
                            SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text(
                    'Update Password',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  InputDecoration _passwordDecoration(
    String label,
    bool obscure,
    VoidCallback onToggle,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: const Icon(
        Icons.lock_outline,
        color: Color(0xFF164489),
      ),
      suffixIcon: IconButton(
        onPressed: onToggle,
        icon: Icon(
          obscure
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
        ),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF164489),
          width: 1.5,
        ),
      ),
    );
  }

  void _showTwoFactorDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.security_rounded,
                color: Color(0xFF164489),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Two-Factor Authentication',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Two-factor authentication will require an additional verification code when the administrator signs in.',
            style: TextStyle(
              color: Color(0xFF475569),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _twoFactorAuthentication = false;
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF164489),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Two-factor authentication enabled',
                    ),
                    behavior:
                        SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Enable'),
            ),
          ],
        );
      },
    );
  }

  void _showDashboardLayoutDialog() {
    String selectedLayout = 'Standard';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(20),
              ),
              title: const Text(
                'Dashboard Layout',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: RadioGroup<String>(
                groupValue: selectedLayout,
                onChanged: (value) {
                  if (value == null) return;

                  setDialogState(() {
                    selectedLayout = value;
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...[
                      'Standard',
                      'Compact',
                      'Detailed',
                    ].map(
                      (layout) => RadioListTile<String>(
                        value: layout,
                        activeColor:
                            const Color(0xFF164489),
                        title: Text(layout),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF164489),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      SnackBar(
                        content: Text(
                          '$selectedLayout layout selected',
                        ),
                        behavior:
                            SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showActiveSessionsDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.devices_outlined,
                color: Color(0xFF164489),
              ),
              SizedBox(width: 10),
              Text(
                'Active Sessions',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSessionItem(
                'Current Device',
                'Windows • Chrome',
                'Active now',
                true,
              ),
              const SizedBox(height: 10),
              _buildSessionItem(
                'Mobile Device',
                'Android • Government Navigator',
                '2 hours ago',
                false,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Other sessions have been signed out',
                    ),
                    behavior:
                        SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text(
                'Sign Out Others',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSessionItem(
    String title,
    String device,
    String time,
    bool current,
  ) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.devices_outlined,
            color: Color(0xFF164489),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF172B4D),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  device,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          Text(
            current ? 'Active' : time,
            style: TextStyle(
              color: current
                  ? const Color(0xFF16A34A)
                  : const Color(0xFF64748B),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Clear Local Cache?',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            'Temporary data will be removed from this device. Your account and server data will not be deleted.',
            style: TextStyle(
              color: Color(0xFF475569),
              fontSize: 13,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF164489),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Local cache cleared',
                    ),
                    behavior:
                        SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Clear Cache'),
            ),
          ],
        );
      },
    );
  }

  void _showPrivacyPolicyDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Privacy Policy',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const SingleChildScrollView(
            child: Text(
              'Government System Navigator is designed to help citizens access information about government services and welfare schemes.\n\n'
              'Administrator access is protected through authentication and role-based access controls.\n\n'
              'Citizen information should be handled securely and only used for legitimate application processing and service delivery.\n\n'
              'Firebase Authentication, Firestore and secure storage can be integrated in the production version.',
              style: TextStyle(
                color: Color(0xFF475569),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFDC2626),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Reset Settings',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'All administrator preferences will be restored to their default values. Your account, services, schemes and application data will not be deleted.',
            style: TextStyle(
              color: Color(0xFF475569),
              fontSize: 13,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  _emailNotifications = true;
                  _pushNotifications = true;
                  _applicationAlerts = true;
                  _newUserAlerts = true;
                  _systemAlerts = true;
                  _twoFactorAuthentication =
                      false;
                  _loginAlerts = true;
                  _autoLogout = true;
                  _analyticsCollection = true;
                  _selectedLanguage = 'English';
                  _selectedTheme =
                      'System Default';
                  _selectedAutoLogout =
                      '30 minutes';
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Settings restored to defaults',
                    ),
                    behavior:
                        SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }
}