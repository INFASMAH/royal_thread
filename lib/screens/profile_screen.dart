import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _cardNumCtrl;
  late TextEditingController _cardNameCtrl;
  late TextEditingController _cardExpiryCtrl;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameCtrl = TextEditingController(text: user?.fullName ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _phoneCtrl = TextEditingController(text: user?.phoneNumber ?? '');
    _addressCtrl = TextEditingController(text: user?.address ?? '');
    _cardNumCtrl = TextEditingController(text: user?.cardNumber ?? '');
    _cardNameCtrl = TextEditingController(text: user?.cardHolderName ?? '');
    _cardExpiryCtrl = TextEditingController(text: user?.cardExpiry ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cardNumCtrl.dispose();
    _cardNameCtrl.dispose();
    _cardExpiryCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<AuthProvider>().updateProfile(
      fullName: _nameCtrl.text,
      phoneNumber: _phoneCtrl.text,
      address: _addressCtrl.text,
      cardNumber: _cardNumCtrl.text,
      cardHolderName: _cardNameCtrl.text,
      cardExpiry: _cardExpiryCtrl.text,
    );
    setState(() => _editing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile updated!', style: GoogleFonts.jost()),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Logout?', style: GoogleFonts.cormorantGaramond(fontWeight: FontWeight.w700, color: AppColors.headings, fontSize: 22)),
        content: Text('Are you sure you want to logout?', style: GoogleFonts.jost(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.jost(color: AppColors.primary))),
          ElevatedButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: Text('Logout', style: GoogleFonts.jost()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primary,
            automaticallyImplyLeading: false,
            actions: [
              if (!_editing)
                TextButton.icon(
                  onPressed: () => setState(() => _editing = true),
                  icon: const Icon(Icons.edit, color: AppColors.accent, size: 18),
                  label: Text('Edit', style: GoogleFonts.jost(color: AppColors.accent)),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.secondary, AppColors.primary, Color(0xFF6B0AC9)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.accent, Color(0xFFA07820)],
                          ),
                          boxShadow: [
                            BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 16),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            user?.fullName.isNotEmpty == true
                                ? user!.fullName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        user?.fullName ?? 'User',
                        style: GoogleFonts.cormorantGaramond(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: GoogleFonts.jost(color: Colors.white.withOpacity(0.7), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Profile fields
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.07),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manage Your Account',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.headings,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const GoldDivider(),
                        const SizedBox(height: 16),
                        if (_editing) ...[
                          RoyalTextField(label: 'Full Name', hint: 'Your full name', icon: Icons.person_outline, controller: _nameCtrl),
                          const SizedBox(height: 14),
                          RoyalTextField(label: 'Email', hint: 'your@email.com', icon: Icons.email_outlined, controller: _emailCtrl, keyboardType: TextInputType.emailAddress, readOnly: true),
                          const SizedBox(height: 14),
                          RoyalTextField(label: 'Phone Number', hint: '+94 77 000 0000', icon: Icons.phone_outlined, controller: _phoneCtrl, keyboardType: TextInputType.phone),
                          const SizedBox(height: 14),
                          RoyalTextField(label: 'Address', hint: 'Street, City, Country', icon: Icons.location_on_outlined, controller: _addressCtrl),
                          const SizedBox(height: 14),
                          const SectionHeader(title: 'Payment Details'),
                          const SizedBox(height: 8),
                          RoyalTextField(label: 'Card Number', hint: '1234 5678 9012 3456', icon: Icons.credit_card, controller: _cardNumCtrl, keyboardType: TextInputType.number),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: RoyalTextField(label: 'Cardholder', hint: 'Name', icon: Icons.person_outline, controller: _cardNameCtrl)),
                              const SizedBox(width: 12),
                              Expanded(child: RoyalTextField(label: 'Expiry', hint: 'MM/YY', icon: Icons.calendar_today_outlined, controller: _cardExpiryCtrl)),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => setState(() => _editing = false),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppColors.primary),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  child: Text('Cancel', style: GoogleFonts.jost(color: AppColors.primary, fontWeight: FontWeight.w600)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _save,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  child: Text('Save', style: GoogleFonts.jost(fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          _ProfileField(label: 'Full Name', value: user?.fullName ?? '-', icon: Icons.person_outline),
                          _ProfileField(label: 'Email', value: user?.email ?? '-', icon: Icons.email_outlined),
                          _ProfileField(label: 'Phone Number', value: user?.phoneNumber.isEmpty == true ? 'Not set' : (user?.phoneNumber ?? '-'), icon: Icons.phone_outlined),
                          _ProfileField(label: 'Address', value: user?.address.isEmpty == true ? 'Not set' : (user?.address ?? '-'), icon: Icons.location_on_outlined),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick links
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: AppColors.primary.withOpacity(0.07), blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                         _MenuTile(
                          icon: Icons.history,
                          label: 'Order History',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                          ),
                        ),
                        const Divider(height: 1, indent: 20, endIndent: 20),
                        _MenuTile(
                          icon: Icons.location_on_outlined,
                          label: 'Saved Address',
                          onTap: () => _showSavedAddress(context),
                        ),
                        _MenuTile(
                          icon: Icons.payment_outlined,
                          label: 'Payment Method',
                          onTap: () => _showPaymentMethod(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Logout',
                    onTap: _logout,
                    backgroundColor: Colors.redAccent,
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSavedAddress(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Saved Address', style: GoogleFonts.cormorantGaramond(fontWeight: FontWeight.w700, fontSize: 22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GoldDivider(),
            const SizedBox(height: 16),
            _ProfileField(label: 'Full Name', value: user?.fullName ?? '-', icon: Icons.person_outline),
            _ProfileField(label: 'Phone', value: user?.phoneNumber ?? 'Not set', icon: Icons.phone_outlined),
            _ProfileField(label: 'Street Address', value: user?.address ?? 'Not set', icon: Icons.location_on_outlined),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.jost(color: AppColors.primary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _editing = true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text('Edit', style: GoogleFonts.jost()),
          ),
        ],
      ),
    );
  }

  void _showPaymentMethod(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Payment Method', style: GoogleFonts.cormorantGaramond(fontWeight: FontWeight.w700, fontSize: 22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GoldDivider(),
            const SizedBox(height: 16),
            if (user?.cardNumber.isNotEmpty == true) ...[
              _ProfileField(
                label: 'Card Number',
                value: '**** **** **** ${user!.cardNumber.substring(user.cardNumber.length - 4)}',
                icon: Icons.credit_card,
              ),
              _ProfileField(label: 'Cardholder', value: user.cardHolderName, icon: Icons.person_outline),
              _ProfileField(label: 'Expiry', value: user.cardExpiry, icon: Icons.calendar_today_outlined),
            ] else
              Text(
                'No payment method saved.',
                style: GoogleFonts.jost(color: AppColors.textSecondary),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.jost(color: AppColors.primary)),
          ),
          if (user?.cardNumber.isNotEmpty == true)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => _editing = true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text('Edit', style: GoogleFonts.jost()),
            ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _ProfileField({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.jost(fontSize: 11, color: AppColors.textSecondary)),
                Text(value, style: GoogleFonts.jost(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.headings)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(label, style: GoogleFonts.jost(fontWeight: FontWeight.w500, color: AppColors.headings)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.inactive),
      onTap: onTap,
    );
  }
}
