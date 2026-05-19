import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../models/product.dart';
import '../widgets/common_widgets.dart';

import '../models/order_model.dart';
import '../services/order_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _zipCtrl = TextEditingController();
  
  final _cardNumCtrl = TextEditingController();
  final _cardNameCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  
  final OrderService _orderService = OrderService();
  bool _placing = false;
  int _paymentMethod = 1; // 0=card, 1=cod (Default to COD as requested)

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameCtrl.text = user.fullName;
      _phoneCtrl.text = user.phoneNumber;
      _streetCtrl.text = user.address;
      
      // Pre-fill card details if they exist
      _cardNumCtrl.text = user.cardNumber;
      _cardNameCtrl.text = user.cardHolderName;
      _expiryCtrl.text = user.cardExpiry;
      
      // If user has saved card, maybe default to Card payment? 
      // But user requested COD as default before. Let's stick to their flow.
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _zipCtrl.dispose();
    _cardNumCtrl.dispose();
    _cardNameCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_nameCtrl.text.isEmpty || _phoneCtrl.text.isEmpty || _streetCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all delivery details')),
      );
      return;
    }
    
    if (_paymentMethod == 0 && (_cardNumCtrl.text.isEmpty || _cardNameCtrl.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill your card details')),
      );
      return;
    }

    setState(() => _placing = true);
    
    final cart = context.read<CartProvider>();
    final order = OrderModel(
      orderId: '', // Will be set by service
      userId: '', // Will be set by service
      customerName: _nameCtrl.text,
      phone: _phoneCtrl.text,
      address: _streetCtrl.text,
      city: _cityCtrl.text,
      postalCode: _zipCtrl.text,
      items: cart.items.map((item) => OrderItem(
        productId: item.product.id,
        name: item.product.name,
        imageUrl: item.product.imageUrl,
        price: item.product.price,
        quantity: item.quantity,
        size: item.selectedSize,
        color: item.selectedColor,
      )).toList(),
      totalAmount: cart.total,
      orderStatus: 'Pending',
      paymentMethod: _paymentMethod == 0 ? 'Credit / Debit Card' : 'Cash on Delivery',
      createdAt: DateTime.now(),
    );

    final error = await _orderService.placeOrder(order);
    
    if (!mounted) return;
    setState(() => _placing = false);

    if (error == null) {
      // ✅ Update user profile with address AND payment details (Now Awaited)
      await context.read<AuthProvider>().updateProfile(
        fullName: _nameCtrl.text,
        phoneNumber: _phoneCtrl.text,
        address: _streetCtrl.text,
        cardNumber: _paymentMethod == 0 ? _cardNumCtrl.text : null,
        cardHolderName: _paymentMethod == 0 ? _cardNameCtrl.text : null,
        cardExpiry: _paymentMethod == 0 ? _expiryCtrl.text : null,
      );
      _showSuccess();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    }
  }

  void _showSuccess() {
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const _OrderSuccessScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Checkout',
          style: GoogleFonts.cormorantGaramond(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: AppColors.accent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary
            _SectionCard(
              title: 'Order Summary',
              child: Column(
                children: [
                  ...cart.items.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.product.imageUrl,
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 52,
                                  height: 52,
                                  color: AppColors.cardBg,
                                  child: const Icon(Icons.image, size: 20, color: AppColors.primary),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: GoogleFonts.jost(fontWeight: FontWeight.w600, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${item.selectedSize} · ${item.selectedColor} × ${item.quantity}',
                                    style: GoogleFonts.jost(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'Rs. ${(item.product.price * item.quantity).toStringAsFixed(0)}',
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 8),
                  const GoldDivider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total', style: GoogleFonts.jost(fontWeight: FontWeight.w700, color: AppColors.headings)),
                      Text(
                        'Rs. ${cart.total.toStringAsFixed(0)}',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Delivery Details
            _SectionCard(
              title: 'Delivery Details',
              child: Column(
                children: [
                  RoyalTextField(
                    label: 'Full Name',
                    hint: 'Your full name',
                    icon: Icons.person_outline,
                    controller: _nameCtrl,
                  ),
                  const SizedBox(height: 14),
                  RoyalTextField(
                    label: 'Phone Number',
                    hint: '0123456789',
                    icon: Icons.phone_outlined,
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                   RoyalTextField(
                    label: 'Street Address',
                    hint: '123 Main Street',
                    icon: Icons.location_on_outlined,
                    controller: _streetCtrl,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: RoyalTextField(
                          label: 'City',
                          hint: 'Colombo',
                          icon: Icons.location_city_outlined,
                          controller: _cityCtrl,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RoyalTextField(
                          label: 'Zip Code',
                          hint: '10001',
                          icon: Icons.markunread_mailbox_outlined,
                          controller: _zipCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Payment Method
            _SectionCard(
              title: 'Payment Method',
              child: Column(
                children: [
                  _PaymentOption(
                    icon: Icons.credit_card,
                    label: 'Credit / Debit Card',
                    selected: _paymentMethod == 0,
                    onTap: () => setState(() => _paymentMethod = 0),
                  ),
                  const SizedBox(height: 8),
                  _PaymentOption(
                    icon: Icons.money,
                    label: 'Cash on Delivery',
                    selected: _paymentMethod == 1,
                    onTap: () => setState(() => _paymentMethod = 1),
                  ),
                  if (_paymentMethod == 0) ...[
                    const SizedBox(height: 16),
                    RoyalTextField(
                      label: 'Card Number',
                      hint: '1234 5678 9012 3456',
                      icon: Icons.credit_card,
                      controller: _cardNumCtrl,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    RoyalTextField(
                      label: 'Cardholder Name',
                      hint: 'Name on card',
                      icon: Icons.person_outline,
                      controller: _cardNameCtrl,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: RoyalTextField(
                            label: 'Expiry Date',
                            hint: 'MM/YY',
                            icon: Icons.calendar_today_outlined,
                            controller: _expiryCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: RoyalTextField(
                            label: 'CVV',
                            hint: '•••',
                            icon: Icons.lock_outline,
                            controller: _cvvCtrl,
                            isPassword: true,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 28),

            PrimaryButton(
              label: 'Place Order',
              onTap: _placeOrder,
              isLoading: _placing,
              backgroundColor: AppColors.accent,
              textColor: AppColors.textMain,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
            title,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.headings,
            ),
          ),
          const SizedBox(height: 4),
          const GoldDivider(),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PaymentOption({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.cardBg : Colors.transparent,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.primary.withOpacity(0.2),
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? AppColors.primary : AppColors.inactive),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.jost(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            if (selected) const Icon(Icons.check_circle, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _OrderSuccessScreen extends StatelessWidget {
  const _OrderSuccessScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.secondary, AppColors.primary],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                  boxShadow: [
                    BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 30, spreadRadius: 5),
                  ],
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 56),
              ),
              const SizedBox(height: 28),
              Text(
                'Thank You!',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Come Again, Our Valuable Customer',
                style: GoogleFonts.jost(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '🤝',
                style: const TextStyle(fontSize: 36),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: PrimaryButton(
                  label: 'Continue Shopping',
                  onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
                  backgroundColor: AppColors.accent,
                  textColor: AppColors.textMain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
