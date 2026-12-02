import 'package:customer_app/feature/domain/entities/mechanic.dart';
import 'package:customer_app/feature/presentation/widgets/app_color.dart';
import 'package:customer_app/feature/presentation/widgets/booking_bottom_sheet.dart';
import 'package:flutter/material.dart';

class MechanicProfile extends StatefulWidget {
  final Mechanic mechanic;
  const MechanicProfile({super.key, required this.mechanic});

  @override
  State<MechanicProfile> createState() => _MechanicProfileState();
}

class _MechanicProfileState extends State<MechanicProfile> {
  @override
  Widget build(BuildContext context) {
    final m = widget.mechanic;
    final fullNameLao = '${m.laoName ?? ''} ${m.laoLastName ?? ''}'.trim();
    final fullNameEng = '${m.engName ?? ''} ${m.engLastName ?? ''}'.trim();
    final portfolio = m.portfolio ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          // 1. Header ແບບ SliverAppBar ພ້ອມຮູບໂປຣຟາຍ ແລະ ຊື່ຊ່າງ
          SliverAppBar(
            expandedHeight: 270,
            pinned: true,
            backgroundColor: AppColor.main_color,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'ໂປຣຟາຍຂອງຊ່າງ',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColor.main_color,
                      AppColor.main_color.withOpacity(0.85),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 36),
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            // ໃຊ້ Image.network ແທນ backgroundImage
                            // ເພື່ອໃຫ້ fallback ເປັນ HTML element ໄດ້ໃນ Web
                            child: ClipOval(
                              child: Container(
                                width: 96,
                                height: 96,
                                color: Colors.grey.shade200,
                                child: (m.profile == null || m.profile!.isEmpty)
                                    ? const Icon(Icons.person,
                                        size: 48, color: Colors.grey)
                                    : Image.network(
                                        m.profile!,
                                        width: 96,
                                        height: 96,
                                        fit: BoxFit.cover,
                                        webHtmlElementStrategy:
                                            WebHtmlElementStrategy.fallback,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.person,
                                                size: 48, color: Colors.grey),
                                      ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: (m.isActive ?? false)
                                    ? Colors.greenAccent.shade400
                                    : Colors.grey,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            fullNameLao.isNotEmpty ? fullNameLao : 'ບໍ່ມີຊື່',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (m.status == 'APPROVED') ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.verified,
                                color: Colors.lightBlueAccent, size: 20),
                          ],
                        ],
                      ),
                      if (fullNameEng.isNotEmpty)
                        Text(
                          fullNameEng,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 13,
                            letterSpacing: 0.8,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          m.job?.name ?? 'ຊ່າງທົ່ວໄປ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 2. ເນື້ອຫາຫຼັກ
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ແຖບສະຖິຕິຫຍໍ້
                  _buildStatsCard(m, portfolio.length),
                  const SizedBox(height: 16),

                  // ຄວາມສາມາດ ແລະ ຄວາມຊຳນານ
                  _buildSectionTitle('ຄວາມສາມາດ ແລະ ຄວາມຊຳນານ', Icons.build),
                  const SizedBox(height: 8),
                  _buildCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColor.main_color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.handyman_rounded,
                              color: AppColor.main_color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            m.skill ?? 'ບໍ່ໄດ້ລະບຸຂໍ້ມູນຄວາມສາມາດ',
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: Color(0xFF2D3142),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ທີ່ຢູ່ປັດຈຸບັນເທົ່ານັ້ນ
                  _buildSectionTitle('ທີ່ຢູ່ປັດຈຸບັນ', Icons.location_on_outlined),
                  const SizedBox(height: 8),
                  _buildCard(
                    child: _buildInfoRow(
                      Icons.location_on_outlined,
                      'ທີ່ຢູ່ປັດຈຸບັນ',
                      m.presentAddress ?? '-',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ຜົນງານທີ່ຜ່ານມາ (Portfolio Gallery)
                  if (portfolio.isNotEmpty) ...[
                    _buildSectionTitle(
                      'ຜົນງານທີ່ຜ່ານມາ (${portfolio.length})',
                      Icons.photo_library_outlined,
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: portfolio.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemBuilder: (context, index) {
                        final imageUrl = portfolio[index];
                        return GestureDetector(
                          onTap: () => _showImagePreview(
                              context, imageUrl, 'ຜົນງານທີ ${index + 1}'),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.broken_image,
                                    color: Colors.grey),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ໃບຢັ້ງຢືນ ແລະ ປະຫວັດຫຍໍ້ (Certificate & CV)
                  if ((m.certificate != null && m.certificate!.isNotEmpty) ||
                      (m.cv != null && m.cv!.isNotEmpty)) ...[
                    _buildSectionTitle(
                        'ໃບຢັ້ງຢືນ ແລະ ປະຫວັດຫຍໍ້', Icons.workspace_premium),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (m.certificate != null &&
                            m.certificate!.isNotEmpty)
                          Expanded(
                            child: _buildDocButton(
                              context,
                              title: 'ໃບຢັ້ງຢືນວິຊາຊີບ',
                              icon: Icons.card_membership,
                              imageUrl: m.certificate!,
                            ),
                          ),
                        if (m.certificate != null &&
                            m.certificate!.isNotEmpty &&
                            m.cv != null &&
                            m.cv!.isNotEmpty)
                          const SizedBox(width: 10),
                        if (m.cv != null && m.cv!.isNotEmpty)
                          Expanded(
                            child: _buildDocButton(
                              context,
                              title: 'ເບິ່ງ CV',
                              icon: Icons.description_outlined,
                              imageUrl: m.cv!,
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),

      // 3. ປຸ່ມເອີ້ນຫາຊ່າງປຸ່ມດຽວຢູ່ດ້ານລຸ່ມ
      bottomNavigationBar: widget.mechanic.isActive == true ? 
      Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              final result = await BookingBottomSheet.showBookingBottomSheet(
                context,
                mechanic: m,
              );

              if (result != null && context.mounted) {
                debugPrint('Booking Result: $result');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'ສົ່ງຄຳຂໍເອີ້ນຫາຊ່າງ ${fullNameLao.isNotEmpty ? fullNameLao : ''} ສຳເລັດແລ້ວ',
                    ),
                  ),
                );
                // TODO: ເອີ້ນ Bloc / Cubit / Usecase ເພື່ອບັນທຶກຂໍ້ມູນການຈອງຕໍ່ໄປ
              }
            },
            icon: const Icon(Icons.build_circle_outlined, color: Colors.white),
            label: const Text(
              'ເອີ້ນຫາຊ່າງ',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.secondary_color,
              padding: const EdgeInsets.symmetric(vertical: 15),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ) : null
    );
  }

  Widget _buildStatsCard(Mechanic m, int portfolioCount) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildStatItem(
            '${m.experience ?? 0} ປີ',
            'ປະສົບການ',
            Icons.work_history_outlined,
            Colors.orange,
          ),
          _verticalDivider(),
          _buildStatItem(
            '$portfolioCount ຮູບ',
            'ຜົນງານ',
            Icons.collections_outlined,
            Colors.blue,
          ),
          _verticalDivider(),
          _buildStatItem(
            (m.isActive ?? false) ? 'ພ້ອມຮັບງານ' : 'ບໍ່ວ່າງ',
            'ສະຖານະ',
            Icons.circle,
            (m.isActive ?? false) ? Colors.green : Colors.grey,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String value, String label, IconData icon, Color iconColor) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3142),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(height: 36, width: 1, color: Colors.grey.shade200);
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColor.main_color),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3142),
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColor.main_color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2D3142),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String imageUrl,
  }) {
    return InkWell(
      onTap: () => _showImagePreview(context, imageUrl, title),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: AppColor.main_color),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImagePreview(BuildContext context, String url, String title) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              backgroundColor: Colors.black,
              title: Text(title,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, __, ___) => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Icon(Icons.broken_image, color: Colors.white, size: 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}