import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:heroman_app/feature/domain/entities/bill.dart';
import 'package:heroman_app/feature/presentation/bloc/bill_cubit.dart';
import 'package:heroman_app/feature/presentation/widgets/app_color.dart';

class BillDetailPage extends StatefulWidget {
  final Bill bill;
  final List<Bill> allBills;

  const BillDetailPage({super.key, required this.bill, required this.allBills});

  @override
  State<BillDetailPage> createState() => _BillDetailPageState();
}

class _BillDetailPageState extends State<BillDetailPage> {
  late Bill _currentBill;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _currentBill = widget.bill;
  }

  String _normalizeStatus(dynamic status) {
    if (status == null) return '';
    return status.toString().split('.').last.toUpperCase();
  }

  bool get _isPending => _normalizeStatus(_currentBill.status) == 'PENDING';

  /// ກວດວ່າທຸກລາຍການໃນ allBills ເປັນ PENDING ໝົດບໍ່
  bool _canAcceptJob(List<Bill> latestBills) {
    final billsToCheck = latestBills.isNotEmpty ? latestBills : widget.allBills;

    for (final item in billsToCheck) {
      if (item.id == _currentBill.id) continue;
      if (_normalizeStatus(item.status) != 'PENDING' &&
          _normalizeStatus(item.status) != 'SUCCESS') {
        return false;
      }
    }
    return true;
  }

  Future<void> _openMap(String? mapUrl) async {
    if (mapUrl == null || mapUrl.trim().isEmpty) {
      _showSnackBar('ບໍ່ມີລິ້ງແຜນທີ່ສຳລັບລາຍການນີ້', Colors.orange);
      return;
    }

    final uri = Uri.tryParse(mapUrl.trim());
    if (uri == null) {
      _showSnackBar('ຮູບແບບລິ້ງແຜນທີ່ບໍ່ຖືກຕ້ອງ', Colors.red);
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      _showSnackBar('ບໍ່ສາມາດເປີດແຜນທີ່ໄດ້', Colors.red);
    }
  }

  Future<void> _callCustomer(String? phone) async {
    if (phone == null || phone.trim().isEmpty) return;
    final uri = Uri.parse('tel:${phone.trim()}');
    await launchUrl(uri);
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
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Padding(
                  padding: EdgeInsets.all(40),
                  child: Icon(
                    Icons.broken_image,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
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

  Future<void> _onAcceptPressed() async {
    if (_isSubmitting) return;

    final cubitState = context.read<BillCubit>().state;
    final latestBills = cubitState.bills.isNotEmpty
        ? cubitState.bills
        : widget.allBills;

    if (!_canAcceptJob(latestBills)) {
      _showSnackBar(
        'ມີງານອື່ນທີ່ຍັງດຳເນີນການບໍ່ແລ້ວ ບໍ່ສາມາດຮັບງານເພີ່ມໄດ້',
        Colors.red,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final updatedBill = _copyWithStatus(_currentBill, 'APPROVED');
      final savedBill = await context.read<BillCubit>().update(updatedBill);

      setState(() {
        _currentBill = savedBill;
      });

      _showSnackBar('ຮັບງານສຳເລັດແລ້ວ', Colors.green);
    } catch (e) {
      _showSnackBar('ເກີດຂໍ້ຜິດພາດ: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _onCancelPressed() async {
    if (_isSubmitting) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ຢືນຢັນການຍົກເລີກ'),
        content: const Text('ເຈົ້າຕ້ອງການຍົກເລີກລາຍການນີ້ແທ້ບໍ່?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ບໍ່'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ຍົກເລີກ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isSubmitting = true);

    try {
      final updatedBill = _copyWithStatus(_currentBill, 'CANCEL');
      final savedBill = await context.read<BillCubit>().update(updatedBill);

      setState(() {
        _currentBill = savedBill;
      });

      _showSnackBar('ຍົກເລີກລາຍການແລ້ວ', Colors.orange);
    } catch (e) {
      _showSnackBar('ເກີດຂໍ້ຜິດພາດ: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Bill _copyWithStatus(Bill bill, String newStatus) {
    return Bill(
      id: bill.id,
      date: bill.date,
      mechanicId: bill.mechanicId,
      customerId: bill.customerId,
      status: newStatus,
      address: bill.address,
      location: bill.location,
      description: bill.description,
      problemImages: bill.problemImages,
      repairCost: bill.repairCost,
      fee: bill.fee,
      sumTotal: bill.sumTotal,
      isPaid: bill.isPaid,
      mechanic: bill.mechanic,
      customer: bill.customer,
      items: bill.items,
    );
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  Color _statusColor(dynamic status) {
    switch (_normalizeStatus(status)) {
      case 'PENDING':
        return Colors.amber.shade800;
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
        return Colors.grey.shade700;
    }
  }

  String _statusLabel(dynamic status) {
    switch (_normalizeStatus(status)) {
      case 'PENDING':
        return 'ລໍຖ້າດຳເນີນການ';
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
        return _normalizeStatus(status);
    }
  }

  String _genderLabel(String? gender) {
    switch ((gender ?? '').toUpperCase()) {
      case 'MALE':
        return 'ຊາຍ';
      case 'FEMALE':
        return 'ຍິງ';
      default:
        return gender ?? '-';
    }
  }

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return '-';
    final parsed = DateTime.tryParse(dateValue.toString())?.toLocal();
    if (parsed == null) return dateValue.toString();

    final day = parsed.day.toString().padLeft(2, '0');
    final month = parsed.month.toString().padLeft(2, '0');
    final year = parsed.year.toString();
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    return '$day/$month/$year • $hour:$minute';
  }

  Widget _buildAvatar(String? url) {
    const fallback = CircleAvatar(
      radius: 28,
      backgroundColor: Color(0xFFF1F5F9),
      child: Icon(Icons.person, size: 30, color: Colors.grey),
    );

    if (url == null || url.isEmpty) return fallback;

    return ClipOval(
      child: Image.network(
        url,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(_currentBill.status);
    final customer = _currentBill.customer;
    final customerName = [
      customer?.name ?? '',
      customer?.lastname ?? '',
    ].where((e) => e.trim().isNotEmpty).join(' ');

    final problemImages = _currentBill.problemImages ?? [];
    final hasLocation = (_currentBill.location ?? '').trim().isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: const Text(
          'ລາຍລະອຽດການແຈ້ງຊ້ອມ',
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
            // 1. ຫົວຂໍ້ ID ແລະ ສະຖານະ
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ລະຫັດໃບແຈ້ງຊ້ອມ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '#${(_currentBill.id ?? '').toString().toUpperCase()}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColor.main_color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(_currentBill.date),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      _statusLabel(_currentBill.status),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. ຂໍ້ມູນສ່ວນຕົວລູກຄ້າ
            _buildSectionCard(
              title: 'ຂໍ້ມູນສ່ວນຕົວລູກຄ້າ',
              icon: Icons.person_outline,
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildAvatar(customer?.profile),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              customerName.isEmpty
                                  ? 'ບໍ່ລະບຸຊື່ລູກຄ້າ'
                                  : customerName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'ເພດ: ${_genderLabel(customer?.gender)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if ((customer?.contact ?? '').isNotEmpty)
                        IconButton.filledTonal(
                          onPressed: () => _callCustomer(customer?.contact),
                          icon: const Icon(Icons.phone, color: Colors.green),
                          tooltip: 'ໂທຫາລູກຄ້າ',
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow('ເບີໂທ:', customer?.contact ?? '-'),
                  _buildInfoRow('ອີເມວ:', customer?.email ?? '-'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3. ບັນຫາຂອງລູກຄ້າ ແລະ ຮູບພາບ
            _buildSectionCard(
              title: 'ລາຍລະອຽດບັນຫາ',
              icon: Icons.build_circle_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (_currentBill.description ?? '').trim().isEmpty
                        ? 'ບໍ່ມີຄຳອະທິບາຍບັນຫາ'
                        : _currentBill.description!,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                  if (problemImages.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'ຮູບພາບປະກອບ (${problemImages.length})',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 95,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: problemImages.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final imgUrl = problemImages[idx];
                          return GestureDetector(
                            onTap: () => _viewFullImage(imgUrl),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                imgUrl,
                                width: 95,
                                height: 95,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 95,
                                  height: 95,
                                  color: Colors.grey.shade200,
                                  child: const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. ທີ່ຢູ່ ແລະ ແຜນທີ່
            _buildSectionCard(
              title: 'ທີ່ຢູ່ ແລະ ສະຖານທີ່',
              icon: Icons.location_on_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (_currentBill.address ?? '').trim().isEmpty
                        ? 'ບໍ່ລະບຸທີ່ຢູ່'
                        : _currentBill.address!,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: hasLocation
                          ? () => _openMap(_currentBill.location)
                          : null,
                      icon: const Icon(Icons.map_outlined, size: 19),
                      label: const Text(
                        'ເປີດເບິ່ງແຜນທີ່ (Google Maps)',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColor.main_color,
                        side: BorderSide(color: AppColor.main_color),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),

      // ສະແດງປຸ່ມ ຮັບງານ / ຍົກເລີກ ສະເພາະຕອນ PENDING ເທົ່ານັ້ນ
      bottomNavigationBar: _isPending
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting ? null : _onCancelPressed,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'ຍົກເລີກງານ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _onAcceptPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.main_color,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'ຮັບງານ',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
