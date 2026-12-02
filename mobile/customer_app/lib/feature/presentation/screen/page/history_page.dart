import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/presentation/bloc/bill_cubit.dart';
import 'package:customer_app/feature/presentation/screen/page/history_detail_page.dart';
import 'package:customer_app/feature/presentation/widgets/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<BillCubit>().getAll();
  }

  Future<void> _onRefresh() async {
    await context.read<BillCubit>().getAll();
  }

  Future<void> _confirmCancelBill(BuildContext context, Bill item) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'ຢືນຢັນການຍົກເລີກ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: const Text(
          'ທ່ານຕ້ອງການຍົກເລີກລາຍການແຈ້ງສ້ອມນີ້ແທ້ບໍ່?',
          style: TextStyle(fontSize: 14, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('ປິດ', style: TextStyle(color: Colors.grey.shade700)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ຢືນຢັນຍົກເລີກ'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      // TODO: ເອີ້ນໃຊ້ method ຍົກເລີກໃນ BillCubit ເຊັ່ນ:
      // await context.read<BillCubit>().cancelBill(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final billState = context.watch<BillCubit>().state;
    final List<Bill> bills = billState.bills;
    final isLoading = billState.status == BillStatus.loading;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: AppColor.main_color))
          : bills.isEmpty
          ? RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.65,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'ບໍ່ພົບປະຫວັດການແຈ້ງສ້ອມ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              color: AppColor.main_color,
              onRefresh: _onRefresh,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                itemCount: bills.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = bills[index];
                  return _BillSummaryCard(
                    item: item,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HistoryDetailPage(bill: item),
                        ),
                      );
                    },
                    onCancel: () => _confirmCancelBill(context, item),
                  );
                },
              ),
            ),
    );
  }
}

class _BillSummaryCard extends StatelessWidget {
  final Bill item;
  final VoidCallback onTap;
  final VoidCallback onCancel;

  const _BillSummaryCard({
    required this.item,
    required this.onTap,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final mechanic = item.mechanic;
    final String? profileUrl = mechanic?.profile;
    final bool hasProfile = profileUrl != null && profileUrl.isNotEmpty;

    final String mechanicName = [
      mechanic?.laoName,
      mechanic?.laoLastName,
    ].where((e) => e != null && e.trim().isNotEmpty).join(' ');

    final String status = (item.status ?? '').toUpperCase();
    final bool isPending = status == 'PENDING';
    final _StatusStyle statusStyle = _getStatusStyle(status);

    final String rawId = item.id?.toString() ?? '';
    final String shortId = '#${rawId.toUpperCase()}';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      shortId,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColor.main_color,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusStyle.bgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusStyle.textColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            statusStyle.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusStyle.textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // ແຖວກາງ: ຮູບຊ່າງ + ຊື່ຊ່າງ + ອາການລົດສັ້ນໆ
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade100,
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: hasProfile
                            ? Image.network(
                                profileUrl,
                                key: ValueKey(profileUrl),
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                webHtmlElementStrategy:
                                    WebHtmlElementStrategy.fallback,
                                loadingBuilder: (c, child, p) => p == null
                                    ? child
                                    : Container(
                                        color: Colors.grey.shade100,
                                        child: const Center(
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.person_outline_rounded,
                                  color: Colors.grey.shade400,
                                ),
                              )
                            : Icon(
                                Icons.person_outline_rounded,
                                color: Colors.grey.shade400,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mechanicName.isNotEmpty
                                ? 'ຊ່າງ $mechanicName'
                                : 'ກຳລັງຊອກຫາຊ່າງ...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (item.description != null &&
                                    item.description!.trim().isNotEmpty)
                                ? item.description!
                                : 'ກົດເພື່ອເບິ່ງລາຍລະອຽດເພີ່ມເຕີມ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Divider(height: 1, color: Colors.grey.shade100),
                const SizedBox(height: 10),

                // ແຖວລຸ່ມ: ວັນທີ/ເວລາ + ປຸ່ມຍົກເລີກ (ສະເພາະ PENDING)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _formatDate(item.date),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    if (isPending)
                      SizedBox(
                        height: 32,
                        child: OutlinedButton.icon(
                          onPressed: onCancel,
                          icon: const Icon(Icons.close_rounded, size: 15),
                          label: const Text(
                            'ຍົກເລີກ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade600,
                            side: BorderSide(color: Colors.red.shade200),
                            backgroundColor: Colors.red.shade50.withValues(
                              alpha: 0.5,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusStyle {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _StatusStyle({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });
}

_StatusStyle _getStatusStyle(String status) {
  switch (status) {
    case 'PENDING':
      return _StatusStyle(
        label: 'ລໍຖ້າດຳເນີນການ',
        bgColor: Colors.amber.shade50,
        textColor: Colors.amber.shade800,
      );
    case 'ACCEPTED':
    case 'IN_PROGRESS':
      return _StatusStyle(
        label: 'ກຳລັງດຳເນີນການ',
        bgColor: Colors.blue.shade50,
        textColor: Colors.blue.shade700,
      );
    case 'COMPLETED':
    case 'DONE':
      return _StatusStyle(
        label: 'ສຳເລັດແລ້ວ',
        bgColor: Colors.green.shade50,
        textColor: Colors.green.shade700,
      );
    case 'CANCELLED':
    case 'REJECTED':
      return _StatusStyle(
        label: 'ຍົກເລີກແລ້ວ',
        bgColor: Colors.red.shade50,
        textColor: Colors.red.shade700,
      );
    default:
      return _StatusStyle(
        label: status.isEmpty ? '-' : status,
        bgColor: Colors.grey.shade100,
        textColor: Colors.grey.shade700,
      );
  }
}

String _formatDate(dynamic rawDate) {
  if (rawDate == null) return '-';
  final DateTime? dt = rawDate is DateTime
      ? rawDate.toLocal()
      : DateTime.tryParse(rawDate.toString())?.toLocal();
  if (dt == null) return rawDate.toString();

  final d = dt.day.toString().padLeft(2, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final y = dt.year;
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$d/$m/$y • $hh:$mm';
}
