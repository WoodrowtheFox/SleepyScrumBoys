import 'package:flutter/material.dart';
import '../presenter/caffeinePresenter.dart';

class CaffeineEntryScreen extends StatefulWidget {
  const CaffeineEntryScreen({super.key});

  @override
  State<CaffeineEntryScreen> createState() => _CaffeineEntryScreenState();
}

class _CaffeineEntryScreenState extends State<CaffeineEntryScreen> {
  final CaffeineEntryPresenter caffeinePresenter = CaffeineEntryPresenter();
  final TextEditingController _amountController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveEntry() async {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    setState(() => _saving = true);
    await caffeinePresenter.addCaffeineEntry(amount);
    if (mounted) {
      setState(() => _saving = false);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caffeine Entry')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Caffeine amount (mg)',
                hintText: 'e.g. 95',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saving ? null : _saveEntry,
              child: _saving ? const CircularProgressIndicator.adaptive() : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}