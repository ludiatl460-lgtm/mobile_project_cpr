import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroman_app/feature/domain/entities/bill.dart';
import 'package:heroman_app/feature/presentation/bloc/bill_cubit.dart';
import 'package:heroman_app/feature/presentation/screen/pages/bill_detail_page.dart';
import 'package:heroman_app/feature/presentation/screen/pages/job_active_page.dart';
import 'package:heroman_app/feature/presentation/widgets/app_color.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  void initState() {
    super.initState();
    context.read<BillCubit>().getAll();
  }

  String _normalizeStatus(dynamic status) {
    if (status == null) return '';
    // ຮອງຮັບທັງ String ("PENDING") ແລະ Enum (BillStatus.PENDING)
    return status.toString().split('.').last.toUpperCase();
  }

  Color _statusColor(dynamic status) {
    switch (_normalizeStatus(status)) {
      case 'PENDING':
        return Colors.amber.shade800; // ລໍຖ້າອະນຸມັດ/ຕອບຮັບ
      case 'APPROVED':
        return Colors.blue.shade700; // ຮັບງານແລ້ວ
      case 'COMMING':
        return Colors.indigo.shade600; // ກຳລັງເດີນທາງ
      case 'FIXING':
        return Colors.deepOrange.shade600; // ກຳລັງສ້ອມແປງ
      case 'SUCCESS':
        return Colors.green.shade700; // ສຳເລັດແລ້ວ
      case 'CANCEL':
        return Colors.red.shade600; // ຍົກເລີກ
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

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return '';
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
      radius: 24,
      backgroundColor: Color(0xFFF1F5F9),
      child: Icon(Icons.person, color: Colors.grey),
    );

    if (url == null || url.isEmpty) return fallback;

    return ClipOval(
      child: Image.network(
        url,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }

  Widget _buildStatusBadge(dynamic status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _openDetail(Bill item, List<Bill> allBills) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BillDetailPage(bill: item, allBills: allBills),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final billState = context.watch<BillCubit>().state;
    final List<Bill> bills = billState.bills;
    final isLoading = billState.status == BillStatus.loading;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: const Text(
          'ແຈ້ງເຕືອນການຊ້ອມແປງ',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : bills.isEmpty
          ? const Center(
              child: Text(
                'ບໍ່ມີຂໍ້ມູນແຈ້ງຊ້ອມແປງ',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => context.read<BillCubit>().getAll(),
              child: ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: bills.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = bills[index];
                  final customerName = [
                    item.customer?.name ?? '',
                    item.customer?.lastname ?? '',
                  ].where((e) => e.trim().isNotEmpty).join(' ');

                  final shortId = (item.id ?? '').toString().toUpperCase();
                  final displayId = '#${shortId}';

                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _openDetail(item, bills),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildAvatar(item.customer?.profile),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        displayId,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.5,
                                          color: AppColor.main_color,
                                        ),
                                      ),
                                      _buildStatusBadge(item.status),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    customerName.isEmpty
                                        ? 'ບໍ່ລະບຸຊື່ລູກຄ້າ'
                                        : customerName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  if ((item.description ?? '')
                                      .trim()
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      item.description!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _formatDate(item.date),
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'ລາຍລະອຽດ',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColor.main_color,
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          Icon(
                                            Icons.chevron_right,
                                            size: 16,
                                            color: AppColor.main_color,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ActiveJobPage(bills: bills)),
          );
        },
        backgroundColor: AppColor.secondary_color,
        icon: const Icon(Icons.engineering, color: Colors.white),
        label: const Text(
          'ເບິ່ງງານ',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
