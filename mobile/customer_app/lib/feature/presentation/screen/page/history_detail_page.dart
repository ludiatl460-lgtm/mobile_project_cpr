import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/presentation/screen/page/MockBankPage.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class _Bank {
  final String code;
  final String name;
  final Color color;
  const _Bank(this.code, this.name, this.color);
}

// ປັບລາຍຊື່ໃຫ້ກົງກັບທະນາຄານທີ່ລະບົບຮອງຮັບຈິງ
const List<_Bank> _banks = [
  _Bank('BCEL', 'ທະນາຄານການຄ້າຕ່າງປະເທດລາວ', Colors.red),
  _Bank('LDB', 'ທະນາຄານພັດທະນາລາວ', Colors.blue),
  _Bank('JDB', 'ທະນາຄານຮ່ວມພັດທະນາ', Colors.indigo),
  _Bank('APB', 'ທະນາຄານສົ່ງເສີມກະສິກຳ', Colors.green),
  _Bank('LVB', 'ທະນາຄານຮ່ວມທຸລະກິດລາວ-ຫວຽດ', Colors.teal),
];

class HistoryDetailPage extends StatefulWidget {
  final Bill bill;
  const HistoryDetailPage({super.key, required this.bill});

  @override
  State<HistoryDetailPage> createState() => _HistoryDetailPageState();
}

class _HistoryDetailPageState extends State<HistoryDetailPage> {
  bool _isSubmitting = false;

  Bill get bill => widget.bill;

  @override
  Widget build(BuildContext context) {
    // ໃຊ້ dynamic ເພື່ອໃຫ້ຮອງຮັບທັງ field ທີ່ເປັນ nullable ແລະ non-nullable
    final dynamic data = bill;
    final List<dynamic> items = (data.items as List<dynamic>?) ?? const [];
    final List<String> images = List<String>.from(data.problemImages ?? const []);
    final dynamic mechanic = data.mechanic;
    final num repairCost = (data.repairCost as num?) ?? 0;
    final String status = _enumText(data.status);
    final bool canConfirm =
        repairCost > 0 && status != 'SUCCESS' && status != 'CANCEL';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(title: const Text('ລາຍລະອຽດ'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeader(data),
          _buildProblem(data, images),
          _buildAddress(data),
          if (mechanic != null) _buildMechanic(mechanic),
          _buildItems(items),
          _buildSummary(data),
        ],
      ),
      // ສະແດງປຸ່ມເມື່ອ repairCost > 0 ແລະ ວຽກຍັງບໍ່ສຳເລັດ ຫຼື ຍົກເລີກ
      bottomNavigationBar: canConfirm ? _buildConfirmButton() : null,
    );
  }

  // ---------------- ສ່ວນຕ່າງໆຂອງໜ້າ ----------------

  Widget _buildHeader(dynamic data) {
    final status = _enumText(data.status);
    final bool isPaid = data.isPaid == true;

    return _section(
      children: [
        Row(
          children: [
            _badge(_statusLabel(status), _statusColor(status)),
            const SizedBox(width: 8),
            _badge(
              isPaid ? 'ຊຳລະແລ້ວ' : 'ຍັງບໍ່ຊຳລະ',
              isPaid ? Colors.green : Colors.red,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _infoRow(Icons.calendar_today, _formatDate(data.date)),
        _infoRow(Icons.receipt_long, 'ລະຫັດ: ${data.id}'),
      ],
    );
  }

  Widget _buildProblem(dynamic data, List<String> images) {
    final String description = data.description?.toString().trim() ?? '';

    return _section(
      title: 'ບັນຫາທີ່ແຈ້ງ',
      children: [
        Text(description.isEmpty ? 'ບໍ່ມີລາຍລະອຽດ' : description),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 12),
          _imageList(images),
        ],
      ],
    );
  }

  Widget _buildAddress(dynamic data) {
    final String address = data.address?.toString() ?? '';
    final String location = data.location?.toString() ?? '';

    return _section(
      title: 'ສະຖານທີ່',
      children: [
        _infoRow(Icons.location_on, address.isEmpty ? '-' : address),
        if (location.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openUrl(Uri.tryParse(location)),
              icon: const Icon(Icons.map),
              label: const Text('ເປີດແຜນທີ່'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMechanic(dynamic mechanic) {
    final String profile = mechanic.profile?.toString() ?? '';
    final String laoName =
        '${mechanic.laoName ?? ''} ${mechanic.laoLastName ?? ''}'.trim();
    final String engName =
        '${mechanic.engName ?? ''} ${mechanic.engLastName ?? ''}'.trim();
    final String tel = mechanic.tel?.toString() ?? '';
    final String skill = mechanic.skill?.toString() ?? '';
    final List<String> portfolio =
        List<String>.from(mechanic.portfolio ?? const []);

    return _section(
      title: 'ຂໍ້ມູນຊ່າງ',
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 30,
              foregroundImage:
                  profile.isNotEmpty ? NetworkImage(profile) : null,
              // ຖ້າໂຫຼດຮູບບໍ່ໄດ້ ຈະເຫັນ icon ແທນ
              onForegroundImageError:
                  profile.isNotEmpty ? (_, __) {} : null,
              child: const Icon(Icons.person),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    laoName.isEmpty ? '-' : laoName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (engName.isNotEmpty)
                    Text(engName, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 24),
        if (mechanic.experience != null)
          _infoRow(Icons.work, 'ປະສົບການ ${mechanic.experience} ປີ'),
        if (skill.isNotEmpty) _infoRow(Icons.build, skill),
        if (portfolio.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('ຜົນງານ', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _imageList(portfolio),
        ],
      ],
    );
  }

  Widget _buildItems(List<dynamic> items) {
    return _section(
      title: 'ລາຍການອາໄຫຼ່ / ອຸປະກອນ',
      children: [
        // ກໍລະນີບໍ່ມີ item
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 40, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('ຍັງບໍ່ມີລາຍການ',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          )
        // ກໍລະນີມີ item
        else
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(),
            _itemRow(items[i]),
          ],
      ],
    );
  }

  Widget _itemRow(dynamic item) {
    final String description = item.description?.toString().trim() ?? '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name?.toString() ?? '-',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '${item.quantity} x ${_formatMoney(item.price)}',
                style: const TextStyle(color: Colors.grey),
              ),
              if (description.isNotEmpty)
                Text(description, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(_formatMoney(item.total)),
      ],
    );
  }

  Widget _buildSummary(dynamic data) {
    return _section(
      title: 'ສະຫຼຸບຄ່າໃຊ້ຈ່າຍ',
      children: [
        _priceRow('ຄ່າສ້ອມແປງ', data.repairCost),
        _priceRow('ຄ່າທຳນຽມ', data.fee),
        const Divider(),
        _priceRow('ລວມທັງໝົດ', data.sumTotal, isTotal: true),
      ],
    );
  }

  Widget _buildConfirmButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          onPressed: _isSubmitting ? null : _confirmComplete,
          child: _isSubmitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('ຢືນຢັນສຳເລັດ', style: TextStyle(fontSize: 16)),
        ),
      ),
    );
  }

  // ---------------- Actions ----------------

  Future<void> _confirmComplete() async {
    // ຖ້າຊຳລະແລ້ວ ບໍ່ຕ້ອງເລືອກທະນາຄານອີກ
    final bool isPaid = (bill as dynamic).isPaid == true;
    _Bank? bank;

    // ກົດ "ກັບຄືນ" ໃນຂັ້ນຕອນສຸດທ້າຍ ຈະກັບໄປເລືອກທະນາຄານໃໝ່
    while (true) {
      if (!isPaid) {
        bank = await _selectBank(bank);
        if (bank == null || !mounted) return;
      }

      final bool? confirmed = await _showFinalConfirm(bank);
      if (!mounted) return;
      if (confirmed == true) break;
      // null = ປິດ dialog, false = ຍົກເລີກ ຫຼື ກັບຄືນ
      if (confirmed == null || isPaid) return;
    }

    // ເປີດໜ້າທະນາຄານຈຳລອງ ພ້ອມສົ່ງຊື່ທະນາຄານ ແລະ bill
    if (bank != null) {
      final String bankName = '${bank.name} (${bank.code})';
      final bool? paid = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => MockBankPage(bankName: bankName, bill: widget.bill),
        ),
      );
      // ຖ້າຍົກເລີກ ຫຼື ກົດກັບຄືນ ຈະບໍ່ດຳເນີນການຕໍ່
      if (paid != true || !mounted) return;
    }

    setState(() => _isSubmitting = true);
    try {
      // TODO: ເອີ້ນ API / Bloc / Provider ໂດຍສົ່ງ bill.id ແລະ bank?.code
      // bank ຈະເປັນ null ຖ້າບິນຊຳລະແລ້ວ
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<_Bank?> _selectBank(_Bank? initial) {
    _Bank? selected = initial;

    return showModalBottomSheet<_Bank>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => StatefulBuilder(
        builder: (_, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'ເລືອກທະນາຄານທີ່ຈະຊຳລະ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _priceRow(
                  'ຍອດຊຳລະ',
                  (bill as dynamic).sumTotal as num?,
                  isTotal: true,
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final bank in _banks)
                        _bankTile(
                          bank,
                          isSelected: selected == bank,
                          onTap: () => setSheetState(() => selected = bank),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  // ກົດໄດ້ເມື່ອເລືອກທະນາຄານແລ້ວ
                  onPressed: selected == null
                      ? null
                      : () => Navigator.pop(sheetContext, selected),
                  child: const Text('ຕໍ່ໄປ'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bankTile(
    _Bank bank, {
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? Colors.green : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: bank.color,
          child: Text(
            bank.code.substring(0, 1),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(bank.code),
        subtitle: Text(bank.name),
        trailing: Icon(
          isSelected ? Icons.check_circle : Icons.circle_outlined,
          color: isSelected ? Colors.green : Colors.grey,
        ),
      ),
    );
  }

  Future<bool?> _showFinalConfirm(_Bank? bank) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ຢືນຢັນສຳເລັດ'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ທ່ານຕ້ອງການຢືນຢັນວ່າການສ້ອມແປງສຳເລັດແລ້ວບໍ?'),
              if (bank != null) ...[
                const SizedBox(height: 12),
                Text('ທະນາຄານ: ${bank.code}'),
                Text(bank.name),
                const SizedBox(height: 8),
                Text(
                  'ຍອດຊຳລະ: ${_formatMoney((bill as dynamic).sumTotal as num?)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(bank == null ? 'ຍົກເລີກ' : 'ກັບຄືນ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ຢືນຢັນ'),
          ),
        ],
      ),
    );
  }

  Future<void> _openUrl(Uri? uri) async {
    bool opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ບໍ່ສາມາດເປີດໄດ້')),
      );
    }
  }

  void _showImage(String url) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _section({String? title, required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
          ],
          ...children,
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _priceRow(String label, num? value, {bool isTotal = false}) {
    final style = TextStyle(
      fontSize: isTotal ? 17 : 14,
      fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(_formatMoney(value), style: style),
        ],
      ),
    );
  }

  Widget _imageList(List<String> urls) {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, index) => GestureDetector(
          onTap: () => _showImage(urls[index]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              urls[index],
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 90,
                color: Colors.grey.shade200,
                child: const Icon(Icons.broken_image),
              ),
            ),
          ),
        ),
      ),
    );
  }


  String _formatMoney(num? value) {
    final String number = (value ?? 0).round().toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    return '$number ກີບ';
  }

  String _formatDate(Object? value) {
    final DateTime? date = value is DateTime
        ? value
        : DateTime.tryParse(value?.toString() ?? '');
    if (date == null) return '-';
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  // ຮອງຮັບທັງ String ແລະ enum
  String _enumText(Object? value) {
    return value?.toString().split('.').last.toUpperCase() ?? '';
  }

  // ສະຖານະຕາມ enum BillStatus ໃນ Prisma schema
  String _statusLabel(String status) {
    switch (status) {
      case 'PENDING':
        return 'ລໍຖ້າດຳເນີນການ';
      case 'APPROVED':
        return 'ຮັບວຽກແລ້ວ';
      case 'COMMING': // ສະກົດຕາມ schema
        return 'ຊ່າງກຳລັງເດີນທາງ';
      case 'FIXING':
        return 'ກຳລັງສ້ອມແປງ';
      case 'SUCCESS':
        return 'ສຳເລັດ';
      case 'CANCEL':
        return 'ຍົກເລີກ';
      default:
        return status.isEmpty ? '-' : status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.amber.shade800;
      case 'APPROVED':
        return Colors.blue;
      case 'COMMING':
        return Colors.indigo;
      case 'FIXING':
        return Colors.orange;
      case 'SUCCESS':
        return Colors.green;
      case 'CANCEL':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }
}