import 'package:flutter/material.dart';
import 'constants/colors.dart';

class PrivacySecurityScreen extends StatefulWidget {
  static const routeName = '/privacy-security';
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _hideContactInfo = true;

  static const _navy  = Color(0xFF081B36);
  static const _beige = Color(0xFFE8D8C4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
backgroundColor: const Color(0xFFF0E8DE),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 12),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0x26081B36),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new, size: 16, color: _navy),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_navy, Color(0xFF122A50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x33081B36), blurRadius: 12, offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your security is\nour priority',
                          style: TextStyle(
                            fontFamily: 'Crimson', fontWeight: FontWeight.w700,
                            fontSize: 24, color: _beige, height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Manage your privacy settings\nand keep your account secure.',
                          style: TextStyle(
                            fontFamily: 'Crimson', fontSize: 13,
                            color: _beige.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 64, height: 64,
                    decoration: const BoxDecoration(
                      color: Color(0x26E8D8C4), shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shield_rounded, size: 36, color: _beige),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Account Security', Icons.lock_rounded),
                    _buildBox([
                      _buildItem(
                        icon: Icons.lock_outline,
                        title: 'Change Password',
                        subtitle: 'Update your password regularly',
                        onTap: () {},
                      ),
                      _buildItem(
                        icon: Icons.mark_email_read_outlined,
                        title: 'Email Verification',
                        subtitle: 'Your email is verified',
                        trailing: _buildBadge('Verified', Colors.green),
                      ),
                      _buildItem(
                        icon: Icons.devices_outlined,
                        title: 'Login Activity',
                        subtitle: 'See your recent login sessions',
                        onTap: () {},
                      ),
                      _buildItem(
                        icon: Icons.delete_forever_rounded,
                        title: 'Delete Account',
                        subtitle: 'Permanently delete your account',
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Account'),
                              content: const Text(
                                'Are you sure you want to permanently delete your account? This action cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Delete', style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          );
                        },
                        isLast: true,
                        isDanger: true,
                      ),
                    ]),
                    _buildSectionTitle('Privacy', Icons.visibility_outlined),
                    _buildBox([
                      _buildItem(
                        icon: Icons.person_outline,
                        title: 'Profile Visibility',
                        subtitle: 'Control who can see your profile',
                        trailing: _buildChip('Everyone'),
                        onTap: () {},
                      ),
                      _buildItem(
                        icon: Icons.contacts_outlined,
                        title: 'Hide Contact Information',
                        subtitle: 'Hide your email and phone number',
                        trailing: Switch(
                          value: _hideContactInfo,
                          onChanged: (val) => setState(() => _hideContactInfo = val),
                          activeColor: _navy,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      _buildItem(
                        icon: Icons.forum_outlined,
                        title: 'Who Can Contact You',
                        subtitle: 'Manage who can message you',
                        trailing: _buildChip('Everyone'),
                        onTap: () {},
                        isLast: true,
                      ),
                    ]),
                    _buildSectionTitle('Data Protection', Icons.security_rounded),
                    _buildBox([
                      _buildItem(
                        icon: Icons.storage_outlined,
                        title: 'Secure Data Storage',
                        subtitle: 'Your data is encrypted and securely stored',
                        trailing: _buildBadge('Protected', Colors.green, icon: Icons.verified_user_rounded),
                        isLast: true,
                      ),
                    ]),
                    _buildSectionTitle('Safety', Icons.health_and_safety_outlined),
                    _buildBox([
                      _buildItem(
                        icon: Icons.block_rounded,
                        title: 'Block Users',
                        subtitle: "Block users you don't want to interact with",
                        onTap: () {},
                      ),
                      _buildItem(
                        icon: Icons.flag_outlined,
                        title: 'Report a Problem',
                        subtitle: 'Report suspicious or inappropriate behavior',
                        onTap: () {},
                        isLast: true,
                      ),
                    ]),
                    _buildSectionTitle('Legal', Icons.gavel_rounded),
                    _buildBox([
                      _buildItem(
                        icon: Icons.policy_outlined,
                        title: 'Privacy Policy',
                        subtitle: 'Read our privacy policy',
                        onTap: () {},
                      ),
                      _buildItem(
                        icon: Icons.description_outlined,
                        title: 'Terms & Conditions',
                        subtitle: 'Read our terms and conditions',
                        onTap: () {},
                        isLast: true,
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _navy,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: _beige),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Crimson', fontWeight: FontWeight.w700,
                fontSize: 16, color: _beige, letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBox(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFBF7F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x33E8D8C4), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x12081B36), blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool isLast = false,
    bool isDanger = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: isDanger ? const Color(0x14FF0000) : const Color(0x18E8D8C4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDanger ? const Color(0x22FF0000) : const Color(0x44E8D8C4),
                      width: 1,
                    ),
                  ),
                  child: Icon(icon, size: 19, color: isDanger ? Colors.red : _navy),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Crimson', fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDanger ? Colors.red : _navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Crimson', fontSize: 12,
                          color: Color(0x99081B36),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (trailing != null)
                  trailing
                else if (onTap != null)
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0x44081B36)),
              ],
            ),
          ),
          if (!isLast)
            const Padding(
              padding: EdgeInsets.only(left: 66, right: 16),
              child: Divider(color: Color(0x1AE8D8C4), thickness: 1, height: 1),
            ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Crimson', fontSize: 12,
              color: color, fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE8D8C4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x66081B36), width: 1),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Crimson', fontSize: 12,
          color: _navy, fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}