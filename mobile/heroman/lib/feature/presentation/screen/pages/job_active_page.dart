import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroman_app/feature/domain/entities/item.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:heroman_app/feature/domain/entities/bill.dart';
import 'package:heroman_app/feature/presentation/bloc/bill_cubit.dart';
import 'package:heroman_app/feature/presentation/widgets/app_color.dart';

class ActiveJobPage extends StatefulWidget {
  final List<Bill> bills;

  const ActiveJobPage({super.key, required this.bills});

  @override
  State<ActiveJobPage> createState() => _ActiveJobPageState();
}

class _ActiveJobPageState extends State<ActiveJobPage> {
  Bill? _activeBill;
  List<BillItem> _items = [];
  bool _isUpdatingStatus = false;
  bool _isSavingItems = false;
  bool _isConfirmedAndSaved = false;

  // Controllers ສຳລັບເພີ່ມ BillItem
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _qtyController = TextEditingController(text: '1');
  final _descController = TextEditingController();
  double _previewTotal = 0;

  // Controller ສຳລັບຄ່າຊ້ອມແປງ (default = 0)
  final _repairCostController = TextEditingController(text: '0');
  double _manualRepairCost = 0;

  @override
  void initState() {
    super.initState();
    final cubitBills = context.read<BillCubit>().state.bills;
    final sourceBills = cubitBills.isNotEmpty ? cubitBills : widget.bills;
    _activeBill = _findActiveBill(sourceBills);
    _items = _extractInitialItems(_activeBill);

    final initialRepair = _toDouble(_activeBill?.repairCost);
    _manualRepairCost = initialRepair;
    _repairCostController.text =
        initialRepair > 0 ? _formatNumber(initialRepair) : '0';

    // ຖ້າຄ່າທຳນຽມ (fee) ໃຫຍ່ກວ່າ 0 ສະແດງຂໍ້ຄວາມລໍຖ້າລູກຄ້າຢືນຢັນ
    _isConfirmedAndSaved = _toDouble(_activeBill?.fee) > 0;

    _priceController.addListener(_recalculatePreview);
    _qtyController.addListener(_recalculatePreview);
    _repairCostController.addListener(_onRepairCostChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    _descController.dispose();
    _repairCostController.dispose();
    super.dispose();
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  String _normalizeStatus(dynamic status) {
    if (status == null) return '';
    return status.toString().split('.').last.toUpperCase();
  }

  Bill? _findActiveBill(List<Bill> list) {
    for (final b in list) {
      final s = _normalizeStatus(b.status);
      if (s != 'PENDING' && s != 'SUCCESS' && s != 'CANCEL') {
        return b;
      }
    }
    return null;
  }

  List<BillItem> _extractInitialItems(Bill? bill) {
    final rawItems = bill?.items;
    if (rawItems == null) return [];
    return List<BillItem>.from(rawItems);
  }

  void _recalculatePreview() {
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    setState(() {
      _previewTotal = price * qty;
    });
  }

  void _onRepairCostChanged() {
    final cost = double.tryParse(_repairCostController.text.trim()) ?? 0;
    setState(() {
      _manualRepairCost = cost;
    });
  }

  /// ລວມຄ່າອາໄຫລ່ທັງໝົດ
  double get _itemsSubtotal {
    return _items.fold<double>(0, (sum, item) => sum + item.total);
  }

  /// ລວມທັງໝົດ = ຄ່າອາໄຫລ່ + ຄ່າຊ້ອມແປງ (ບໍ່ບວກຄ່າທຳນຽມ 10%)
  double get _grandTotal {
    return _itemsSubtotal + _manualRepairCost;
  }

  /// ຄ່າທຳນຽມລະບົບ 10% ທີ່ຕັດອອກຈາກລວມທັງໝົດ
  double get _systemFeePercentAmount {
    return _manualRepairCost * 0.10;
  }

  /// ສ່ວນທີເຫຼືອຂອງຊ່າງ (90% ຫຼັງຕັດຄ່າທຳນຽມລະບົບ 10%)
  double get _mechanicNetAmount {
    return _grandTotal - _systemFeePercentAmount;
  }

  void _addItemToList() {
    if (_isConfirmedAndSaved) return;

    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final qty = int.tryParse(_qtyController.text.trim());
    final desc = _descController.text.trim();

    if (name.isEmpty) {
      _showSnackBar('ກະລຸນາປ້ອນຊື່ອາໄຫລ່ / ລາຍການ', Colors.orange);
      return;
    }
    if (price == null || price <= 0) {
      _showSnackBar('ກະລຸນາປ້ອນລາຄາໃຫ້ຖືກຕ້ອງ', Colors.orange);
      return;
    }
    if (qty == null || qty <= 0) {
      _showSnackBar('ກະລຸນາປ້ອນຈຳນວນໃຫ້ຖືກຕ້ອງ', Colors.orange);
      return;
    }

    final total = price * qty;
    final newItem = BillItem(
      name: name,
      price: price,
      quantity: qty,
      total: total,
      description: desc.isEmpty ? null : desc,
    );

    setState(() {
      _items.add(newItem);
      _nameController.clear();
      _priceController.clear();
      _qtyController.text = '1';
      _descController.clear();
      _previewTotal = 0;
    });
  }

  void _removeItemAt(int index) {
    if (_isConfirmedAndSaved) return;
    setState(() {
      _items.removeAt(index);
    });
  }

  Future<bool> _confirmBeforeSave() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('ຢືນຢັນຂໍ້ມູນ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ທ່ານແນ່ໃຈບໍ່ວ່າຂໍ້ມູນທັງໝົດຖືກຕ້ອງແລ້ວ?'),
            const SizedBox(height: 12),
            Text('ຈຳນວນລາຍການອາໄຫລ່: ${_items.length}'),
            Text('ລວມຄ່າອາໄຫລ່: ${_formatNumber(_itemsSubtotal)}'),
            Text('ຄ່າຊ້ອມແປງ: ${_formatNumber(_manualRepairCost)}'),
            Text(
              'ລວມທັງໝົດ: ${_formatNumber(_grandTotal)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'ຫັກຄ່າທຳນຽມລະບົບ (10%): -${_formatNumber(_systemFeePercentAmount)}',
              style: TextStyle(color: Colors.red.shade700),
            ),
            Text(
              'ຊ່າງໄດ້ຮັບ (90%): ${_formatNumber(_mechanicNetAmount)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green.shade700,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ກວດສອບອີກຄັ້ງ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.main_color,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ຢືນຢັນບັນທຶກ'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _saveItemsToBill() async {
    if (_activeBill == null || _isSavingItems || _isConfirmedAndSaved) return;

    final confirmed = await _confirmBeforeSave();
    if (!confirmed || !mounted) return;

    setState(() => _isSavingItems = true);
    try {
      final currentBill = _activeBill!;
      final updatedBill = Bill(
        id: currentBill.id,
        date: currentBill.date,
        mechanicId: currentBill.mechanicId,
        customerId: currentBill.customerId,
        status: currentBill.status,
        address: currentBill.address,
        location: currentBill.location,
        description: currentBill.description,
        problemImages: currentBill.problemImages,
        repairCost: _manualRepairCost,
        fee: _systemFeePercentAmount,
        sumTotal: _grandTotal,
        isPaid: currentBill.isPaid,
        mechanic: currentBill.mechanic,
        customer: currentBill.customer,
        items: List<BillItem>.from(_items),
      );

      final savedBill = await context.read<BillCubit>().update(updatedBill);

      if (!mounted) return;
      setState(() {
        _activeBill = savedBill;
      });

      _showSnackBar('ບັນທຶກຂໍ້ມູນສຳເລັດແລ້ວ', Colors.green);
    } catch (e) {
      _showSnackBar('ບັນທຶກບໍ່ສຳເລັດ: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isSavingItems = false);
    }
  }

  String? _nextStatus(String currentStatus) {
    switch (currentStatus) {
      case 'APPROVED':
        return 'COMMING';
      case 'COMMING':
        return 'FIXING';
      default:
        return null;
    }
  }

  String _nextStatusButtonLabel(String currentStatus) {
    switch (currentStatus) {
      case 'APPROVED':
        return 'ກຳລັງເດີນທາງ (COMMING)';
      case 'COMMING':
        return 'ເລີ່ມສ້ອມແປງ (FIXING)';
      default:
        return '';
    }
  }

  Future<void> _onAdvanceStatusPressed() async {
    if (_activeBill == null || _isUpdatingStatus) return;

    final currentStatus = _normalizeStatus(_activeBill!.status);
    final next = _nextStatus(currentStatus);
    if (next == null) return;

    setState(() => _isUpdatingStatus = true);
    try {
      final b = _activeBill!;
      final updatedBill = Bill(
        id: b.id,
        date: b.date,
        mechanicId: b.mechanicId,
        customerId: b.customerId,
        status: next,
        address: b.address,
        location: b.location,
        description: b.description,
        problemImages: b.problemImages,
        repairCost: b.repairCost,
        fee: b.fee,
        sumTotal: b.sumTotal,
        isPaid: b.isPaid,
        mechanic: b.mechanic,
        customer: b.customer,
        items: b.items,
      );

      await context.read<BillCubit>().update(updatedBill);

      if (!mounted) return;
      setState(() {
        _activeBill = updatedBill;
      });
      _showSnackBar('ປ່ຽນສະຖານະເປັນ $next ແລ້ວ', Colors.green);
    } catch (e) {
      _showSnackBar('ປ່ຽນສະຖານະບໍ່ສຳເລັດ: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isUpdatingStatus = false);
    }
  }

  Future<void> _openMap(String? mapUrl) async {
    if (mapUrl == null || mapUrl.trim().isEmpty) {
      _showSnackBar('ບໍ່ມີລິ້ງແຜນທີ່', Colors.orange);
      return;
    }
    final uri = Uri.tryParse(mapUrl.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _callCustomer(String? phone) async {
    if (phone == null || phone.trim().isEmpty) return;
    await launchUrl(Uri.parse('tel:${phone.trim()}'));
  }

  void _viewFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: Image.network(imageUrl, fit: BoxFit.contain),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'APPROVED':
        return Colors.blue.shade700;
      case 'COMMING':
        return Colors.indigo.shade600;
      case 'FIXING':
        return Colors.deepOrange.shade600;
      case 'SUCCESS':
        return Colors.green.shade700;
      case 'CANCEL':
        return Colors.red.shade600;
      default:
        return Colors.amber.shade800;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'APPROVED':
        return 'ຮັບງານແລ້ວ';
      case 'COMMING':
        return 'ກຳລັງເດີນທາງ';
      case 'FIXING':
        return 'ກຳລັງສ້ອມແປງ';
      case 'SUCCESS':
        return 'ສຳເລັດແລ້ວ';
      case 'CANCEL':
        return 'ຍົກເລີກ';
      default:
        return status;
    }
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 15 : 13.5,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.black87 : Colors.grey.shade700,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: color ?? (isBold ? AppColor.main_color : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: AppColor.main_color),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildFixingItemsSection() {
    final bool shouldHideSaveButton =
        _isConfirmedAndSaved || _toDouble(_activeBill?.fee) > 0;

    return _buildSectionCard(
      title: 'ເພີ່ມອາໄຫລ່ ແລະ ຄ່າຊ້ອມແປງ',
      icon: Icons.inventory_2_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!shouldHideSaveButton) ...[
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'ຊື່ອາໄຫລ່ / ລາຍການ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _priceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    decoration: InputDecoration(
                      labelText: 'ລາຄາ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: _qtyController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'ຈຳນວນ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: 'ໝາຍເຫດ (ທາງເລືອກ)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ລວມລາຍການນີ້: ${_formatNumber(_previewTotal)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColor.main_color,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addItemToList,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('ເພີ່ມ'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.secondary_color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (_items.isNotEmpty) ...[
            if (!shouldHideSaveButton) const Divider(height: 24),
            const Text(
              'ລາຍການອາໄຫລ່',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const Divider(height: 12),
              itemBuilder: (context, idx) {
                final it = _items[idx];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            it.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${_formatNumber(it.price)} x ${it.quantity}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (it.description != null &&
                              it.description!.isNotEmpty)
                            Text(
                              it.description!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      _formatNumber(it.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (!shouldHideSaveButton)
                      IconButton(
                        icon:
                            const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _removeItemAt(idx),
                      ),
                  ],
                );
              },
            ),
          ],

          const Divider(height: 24),

          if (!shouldHideSaveButton) ...[
            TextField(
              controller: _repairCostController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              decoration: InputDecoration(
                labelText: 'ຄ່າຊ້ອມແປງ (ປ້ອນເອງ)',
                prefixIcon: const Icon(Icons.build_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 14),
          ],

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                _buildSummaryRow(
                  'ລວມຄ່າອາໄຫລ່:',
                  _formatNumber(_itemsSubtotal),
                ),
                _buildSummaryRow(
                  'ຄ່າຊ້ອມແປງ:',
                  _formatNumber(_manualRepairCost),
                ),
                const Divider(height: 14),
                _buildSummaryRow(
                  'ລວມທັງໝົດ:',
                  _formatNumber(_grandTotal),
                  isBold: true,
                ),
                const SizedBox(height: 6),
                _buildSummaryRow(
                  'ຫັກຄ່າທຳນຽມລະບົບ (10%):',
                  '-${_formatNumber(_systemFeePercentAmount)}',
                  color: Colors.red.shade700,
                ),
                _buildSummaryRow(
                  'ສ່ວນທີເຫຼືອຂອງຊ່າງ (90%):',
                  _formatNumber(_mechanicNetAmount),
                  isBold: true,
                  color: Colors.green.shade700,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          if (shouldHideSaveButton)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.hourglass_top_rounded, color: Colors.amber.shade900),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'ລໍຖ້າການຢືນຢັນສຳເລັດຈາກລູກຄ້າ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.amber.shade900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSavingItems ? null : _saveItemsToBill,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.main_color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSavingItems
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'ບັນທຶກ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bill = _activeBill;

    if (bill == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF6F7F9),
        appBar: AppBar(
          title: const Text('ງານຕອນນີ້'),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0.5,
        ),
        body: const Center(
          child: Text(
            'ບໍ່ມີງານທີ່ກຳລັງດຳເນີນການຢູ່ຕອນນີ້',
            style: TextStyle(color: Colors.grey, fontSize: 15),
          ),
        ),
      );
    }

    final status = _normalizeStatus(bill.status);
    final statusColor = _statusColor(status);
    final customer = bill.customer;
    final customerName = [
      customer?.name ?? '',
      customer?.lastname ?? '',
    ].where((e) => e.trim().isNotEmpty).join(' ');

    final problemImages = bill.problemImages;
    final hasLocation = bill.location.trim().isNotEmpty;
    final nextLabel = _nextStatusButtonLabel(status);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: const Text(
          'ງານຕອນນີ້',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '#${(bill.id ?? '').toString().toUpperCase()}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColor.main_color,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: statusColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      _statusLabel(status),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'ຂໍ້ມູນສ່ວນຕົວລູກຄ້າ',
              icon: Icons.person_outline,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundImage: (customer?.profile ?? '').isNotEmpty
                        ? NetworkImage(customer!.profile!)
                        : null,
                    child: (customer?.profile ?? '').isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customerName.isEmpty ? '-' : customerName,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'ເບີໂທ: ${customer?.contact ?? '-'}',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        Text(
                          'ອີເມວ: ${customer?.email ?? '-'}',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  if ((customer?.contact ?? '').isNotEmpty)
                    IconButton.filledTonal(
                      onPressed: () => _callCustomer(customer?.contact),
                      icon: const Icon(Icons.phone, color: Colors.green),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'ລາຍລະອຽດບັນຫາ',
              icon: Icons.build_circle_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (bill.description ?? '').trim().isEmpty
                        ? '-'
                        : bill.description!,
                    style: const TextStyle(fontSize: 14.5),
                  ),
                  if (problemImages.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 90,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: problemImages.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) => GestureDetector(
                          onTap: () => _viewFullImage(problemImages[idx]),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              problemImages[idx],
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'ທີ່ຢູ່ ແລະ ສະຖານທີ່',
              icon: Icons.location_on_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (bill.address ?? '').trim().isEmpty ? '-' : bill.address,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                          hasLocation ? () => _openMap(bill.location) : null,
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('ເປີດເບິ່ງແຜນທີ່ (Google Maps)'),
                    ),
                  ),
                ],
              ),
            ),
            if (status == 'FIXING') ...[
              const SizedBox(height: 12),
              _buildFixingItemsSection(),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: nextLabel.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _isUpdatingStatus ? null : _onAdvanceStatusPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.main_color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isUpdatingStatus
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            nextLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}