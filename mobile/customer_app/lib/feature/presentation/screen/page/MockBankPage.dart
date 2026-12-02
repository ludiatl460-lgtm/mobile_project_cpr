import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/presentation/bloc/bill_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
class MockBankPage extends StatefulWidget {
  final String bankName;
  final Bill bill;

  const MockBankPage({super.key, required this.bankName, required this.bill});
  @override
  State<MockBankPage> createState() => _MockBankPageState();
}

class _MockBankPageState extends State<MockBankPage> {
  static const String _fromName = 'ລູກຄ້າ';
  static const String _fromAccount = 'DEMO-XXXX-0001';
  static const String _toName = 'HeroMan';
  static const String _toBank = 'ທະນາຄານການຄ້າຕ່າງປະເທດ';
  static const String _toAccount = 'DEMO-XXXX-9999';
  static const String _reason = 'ຄ່າບໍລິການແອັບ HeroMan';

  bool _isProcessing = false;
  DateTime? _paidAt;
  late final String _transactionId =
      'DEMO-${DateTime.now().millisecondsSinceEpoch}';

  @override
  Widget build(BuildContext context) {
    final bool isDone = _paidAt != null;
    return PopScope<bool>(
      canPop: !_isProcessing && !isDone,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isDone) Navigator.pop(context, true);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F8),
        appBar: AppBar(
          title: Text(isDone ? 'ຜົນການໂອນ' : 'ໂອນເງິນ'),
          centerTitle: true,
          automaticallyImplyLeading: !_isProcessing && !isDone,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 16),
            if (isDone) _buildReceipt() else ..._buildTransferForm(),
          ],
        ),
        bottomNavigationBar: _buildButtons(),
      ),
    );
  }
  List<Widget> _buildTransferForm() {
    return [
      _accountCard(
        label: 'ບັນຊີຕົ້ນທາງ',
        name: _fromName,
        bank: widget.bankName,
        account: _fromAccount,
        icon: Icons.account_balance_wallet,
        color: Colors.indigo,
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Icon(Icons.arrow_downward, color: Colors.grey),
      ),
      _accountCard(
        label: 'ບັນຊີປາຍທາງ',
        name: _toName,
        bank: _toBank,
        account: _toAccount,
        icon: Icons.storefront,
        color: Colors.orange,
      ),
      const SizedBox(height: 12),
      _card(
        child: Column(
          children: [
            const Text('ຈຳນວນເງິນ', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 4),
            _amountText(),
            const Divider(height: 24),
            _detailRow('ເຫດຜົນ', _reason),
            _detailRow('ລະຫັດທຸລະກຳ', _transactionId),
            _detailRow('ລະຫັດບິນ', 'TXC001N2026772380'),
          ],
        ),
      ),
    ];
  }
  Widget _buildReceipt() {
    return Stack(
      children: [
        _card(
          child: Column(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 8),
              const Text(
                'ການໂອນສຳເລັດ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _amountText(),
              const Divider(height: 32),
              _detailRow('ລະຫັດທຸລະກຳ', _transactionId),
              _detailRow('ວັນທີ ແລະ ເວລາ', _formatDateTime(_paidAt!)),
              const Divider(height: 24),
              _detailRow(
                'ຈາກ',
                '$_fromName\n${widget.bankName}\n$_fromAccount',
              ),
              const SizedBox(height: 8),
              _detailRow('ໄປຫາ', '$_toName\n$_toBank\n$_toAccount'),
              const Divider(height: 24),
              _detailRow('ເຫດຜົນ', _reason),
              _detailRow('ລະຫັດບິນ', 'TXC001N2026772380'),
            ],
          ),
        ),
        // ລາຍນ້ຳທັບໃບສະຫຼຸບ
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Transform.rotate(
                angle: -0.5,
                child: FittedBox(
                  child: Text(
                    'DEMO MY APP',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.withAlpha(55),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _accountCard({
    required String label,
    required String name,
    required String bank,
    required String account,
    required IconData icon,
    required Color color,
  }) {
    return _card(
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.grey)),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(bank),
                Text(account, style: const TextStyle(letterSpacing: 1)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountText() {
    return Text(
      _formatMoney(widget.bill.sumTotal),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    final bool isDone = _paidAt != null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _isProcessing
                  ? null
                  : isDone
                  ? () {
                      Navigator.pop(context, true);
                      Navigator.pop(context);
                    }
                  : _simulatePayment,
              child: _isProcessing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isDone ? 'ກັບສູ່ແອັບ HeroMan' : 'ຢືນຢັນການໂອນ'),
            ),
            if (!isDone)
              TextButton(
                onPressed: _isProcessing ? null : () => Navigator.pop(context),
                child: const Text('ຍົກເລີກ'),
              ),
          ],
        ),
      ),
    );
  }
  Future<void> _simulatePayment() async {
    setState(() => _isProcessing = true);

    final b = widget.bill;
    await context.read<BillCubit>().update(
      Bill(
        id: b.id, 
        date: b.date,
        status: 'SUCCESS',
        address: b.address,
        location: b.location,
        items: b.items,
        repairCost: b.repairCost,
        fee: b.fee,
        sumTotal: b.sumTotal,
        isPaid: true,
        mechanicId: b.mechanicId,
        mechanic: b.mechanic,
        customerId: b.customerId,
        customer: b.customer,
        description: b.description,
        problemImages: b.problemImages,
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    setState(() {
      _isProcessing = false;
      _paidAt = DateTime.now();
    });
  }

  String _formatDateTime(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}:${two(date.second)}';
  }

  String _formatMoney(num? value) {
    final String number = (value ?? 0).round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '$number ກີບ';
  }
}
