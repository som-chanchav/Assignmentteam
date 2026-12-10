import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/app_language.dart';
import '../../theme/app_colors.dart';
import '../../widgets/brand_house_logo.dart';
import '../home/main_navigation_screen.dart';

class DemoQrScreen extends StatefulWidget {
  const DemoQrScreen({super.key, required this.method});

  final String method;

  @override
  State<DemoQrScreen> createState() => _DemoQrScreenState();
}

class _DemoQrScreenState extends State<DemoQrScreen> {
  int _remaining = 5;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
        timer.cancel();
        return;
      }
      if (_remaining == 1) {
        timer.cancel();
        Navigator.of(context).pop(true);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _DemoPaymentFrame(
      title: 'Scan to Pay!',
      children: [
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Chip(
                  label: Text(widget.method == 'aba' ? 'ABA KHQR' : 'ACLEDA'),
                ),
                QrImageView(
                  data:
                      'RentHome demo only. No payment can be made with this code.',
                  size: 176,
                  backgroundColor: Colors.white,
                ),
                Text(
                  '00:0$_remaining',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const LocalizedText('ពេលវេលានៅសល់'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DemoPaymentSuccessScreen extends StatelessWidget {
  const DemoPaymentSuccessScreen({super.key, required this.bookingId});

  final String bookingId;

  void _openTab(BuildContext context, int tab) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => MainNavigationScreen(initialIndex: tab),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _DemoPaymentFrame(
      title: 'Payment Successful!',
      showBackButton: false,
      children: [
        const Icon(Icons.check_circle, color: AppColors.primary, size: 64),
        const SizedBox(height: 8),
        const LocalizedText(
          'ការសាកល្បងបានបញ្ចប់។ ការកក់កំពុងរង់ចាំ។',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const LocalizedText('លេខយោងការកក់'),
            subtitle: SelectableText(bookingId),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _openTab(context, 0),
          icon: const Icon(Icons.home_outlined),
          label: const LocalizedText('ទៅទំព័រដើម'),
        ),
        OutlinedButton(
          onPressed: () => _openTab(context, 1),
          child: const LocalizedText('មើលការកក់របស់ខ្ញុំ'),
        ),
      ],
    );
  }
}

class _DemoPaymentFrame extends StatelessWidget {
  const _DemoPaymentFrame({
    required this.title,
    required this.children,
    this.showBackButton = true,
  });

  final String title;
  final List<Widget> children;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: BrandHouseLogo(size: 48)),
                  const Text(
                    'RentHome',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const LocalizedText(
                    'សាកល្បងប៉ុណ្ណោះ · គ្មានការកាត់ប្រាក់',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 12),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
