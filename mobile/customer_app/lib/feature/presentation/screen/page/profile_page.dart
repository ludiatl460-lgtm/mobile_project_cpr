import 'package:customer_app/core/network/cloudinary_service.dart';
import 'package:customer_app/feature/domain/entities/customer.dart';
import 'package:customer_app/feature/presentation/bloc/customer_cubit.dart';
import 'package:customer_app/feature/presentation/widgets/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CustomerCubit>().getById();
      }
    });
  }

  String _formatGender(String? gender) {
    switch (gender?.toUpperCase()) {
      case 'FEMALE':
        return 'ຍິງ';
      case 'MALE':
        return 'ຊາຍ';
      default:
        return gender ?? '-';
    }
  }

  Future<void> _changeProfileImage(Customer customer) async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (file == null) return;

    try {
      final bytes = await file.readAsBytes();
      final url = await CloudinaryService.uploadBytes(bytes, file.name);
      if (!mounted) return;
      await context.read<CustomerCubit>().update(
        Customer(
          id: customer.id,
          name: customer.name,
          lastname: customer.lastname,
          gender: customer.gender,
          contact: customer.contact,
          email: customer.email,
          userId: customer.userId,
          profile: url,
        ),
      );
      if (!mounted) return;
      await context.read<CustomerCubit>().getById();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ອັບໂຫຼດຮູບໂປຣຟາຍບໍ່ສຳເລັດ: $e')),
      );
    }
  }

  Future<void> _removeProfileImage(Customer customer) async {
    try {
      await context.read<CustomerCubit>().update(
        Customer(
          id: customer.id,
          name: customer.name,
          lastname: customer.lastname,
          gender: customer.gender,
          contact: customer.contact,
          email: customer.email,
          userId: customer.userId,
          profile: null,
        ),
      );
      if (!mounted) return;
      await context.read<CustomerCubit>().getById();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ລຶບຮູບໂປຣຟາຍບໍ່ສຳເລັດ: $e')),
      );
    }
  }

  void _showImageOptions(Customer customer, bool hasProfile) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColor.main_color.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: AppColor.main_color,
                  ),
                ),
                title: const Text(
                  'ເລືອກຮູບໂປຣຟາຍໃໝ່',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _changeProfileImage(customer);
                },
              ),
              if (hasProfile)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.red.shade50,
                    child: Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red.shade600,
                    ),
                  ),
                  title: Text(
                    'ລຶບຮູບໂປຣຟາຍປັດຈຸບັນ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.red.shade600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _removeProfileImage(customer);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditForm(Customer customer) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: customer.name);
    final lastnameController = TextEditingController(text: customer.lastname);
    final contactController = TextEditingController(text: customer.contact);
    final emailController = TextEditingController(text: customer.email);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ແຖບຈັບລາກ
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    // ຫົວຂໍ້ຟອມ
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColor.main_color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.edit_note_rounded,
                            color: AppColor.main_color,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ແກ້ໄຂຂໍ້ມູນໂປຣຟາຍ',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'ປັບປຸງຂໍ້ມູນສ່ວນຕົວຂອງທ່ານໃຫ້ເປັນປັດຈຸບັນ',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: Icon(
                            Icons.close_rounded,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ຊື່ & ນາມສະກຸນ
                    Row(
                      children: [
                        Expanded(
                          child: _ModernTextField(
                            controller: nameController,
                            label: 'ຊື່',
                            icon: Icons.person_outline_rounded,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'ກະລຸນາປ້ອນຊື່'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ModernTextField(
                            controller: lastnameController,
                            label: 'ນາມສະກຸນ',
                            icon: Icons.badge_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // ເບີໂທ
                    _ModernTextField(
                      controller: contactController,
                      label: 'ເບີໂທຕິດຕໍ່',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'ກະລຸນາປ້ອນເບີໂທ'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // ອີເມວ
                    _ModernTextField(
                      controller: emailController,
                      label: 'ອີເມວ',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),

                    // ປຸ່ມຍົກເລີກ & ບັນທຶກ
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey.shade700,
                              side: BorderSide(color: Colors.grey.shade300),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'ຍົກເລີກ',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;

                              Navigator.pop(sheetContext);
                              await context.read<CustomerCubit>().update(
                                Customer(
                                  id: customer.id,
                                  name: nameController.text.trim(),
                                  lastname: lastnameController.text.trim(),
                                  gender: customer.gender,
                                  contact: contactController.text.trim(),
                                  email: emailController.text.trim().isEmpty
                                      ? null
                                      : emailController.text.trim(),
                                  userId: customer.userId,
                                  profile: customer.profile,
                                ),
                              );

                              if (!mounted) return;
                              final state = context.read<CustomerCubit>().state;
                              if (state.status == CustomerStatus.success) {
                                await context.read<CustomerCubit>().getById();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      state.message ?? 'ບັນທຶກໂປຣຟາຍບໍ່ສຳເລັດ',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text(
                              'ບັນທຶກການປ່ຽນແປງ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.main_color,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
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
      },
    );

    nameController.clear();
    lastnameController.clear();
    contactController.clear();
    emailController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: BlocBuilder<CustomerCubit, CustomerState>(
          builder: (context, state) {
            if (state.status == CustomerStatus.loading) {
              return Center(
                child: CircularProgressIndicator(color: AppColor.main_color),
              );
            }

            if (state.status == CustomerStatus.failure) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Colors.redAccent,
                        size: 52,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message ?? 'ບໍ່ສາມາດໂຫຼດຂໍ້ມູນໂປຣໄຟລ໌ໄດ້',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () =>
                            context.read<CustomerCubit>().getById(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('ລອງໃໝ່'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.main_color,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final Customer? customer = state.customer;
            if (customer == null) {
              return const Center(child: Text('ບໍ່ພົບຂໍ້ມູນຜູ້ໃຊ້'));
            }

            final fullName = '${customer.name} ${customer.lastname ?? ''}'
                .trim();
            final profileUrl = customer.profile;
            final hasProfile = profileUrl != null && profileUrl.isNotEmpty;

            return RefreshIndicator(
              color: AppColor.main_color,
              onRefresh: () => context.read<CustomerCubit>().getById(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ກາດສ່ວນຫົວໂປຣໄຟລ໌
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Avatar ພ້ອມປຸ່ມກ້ອງມຸມຂວາລຸ່ມ
                        Stack(
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  _showImageOptions(customer, hasProfile),
                              child: Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColor.main_color.withValues(
                                    alpha: 0.1,
                                  ),
                                  border: Border.all(
                                    color: AppColor.main_color.withValues(
                                      alpha: 0.25,
                                    ),
                                    width: 2.5,
                                  ),
                                ),
                                child: ClipOval(
                                  child: hasProfile
                                      ? Image.network(
                                          profileUrl,
                                          key: ValueKey(profileUrl),
                                          width: 96,
                                          height: 96,
                                          fit: BoxFit.cover,
                                          webHtmlElementStrategy:
                                              WebHtmlElementStrategy.fallback,
                                          loadingBuilder: (c, child, p) =>
                                              p == null
                                              ? child
                                              : const Center(
                                                  child: SizedBox(
                                                    width: 22,
                                                    height: 22,
                                                    child:
                                                        CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                        ),
                                                  ),
                                                ),
                                          errorBuilder: (_, __, ___) => Icon(
                                            Icons.person_rounded,
                                            size: 48,
                                            color: AppColor.main_color,
                                          ),
                                        )
                                      : Icon(
                                          Icons.person_rounded,
                                          size: 48,
                                          color: AppColor.main_color,
                                        ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () =>
                                    _showImageOptions(customer, hasProfile),
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: AppColor.main_color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.15,
                                        ),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          fullName.isNotEmpty ? fullName : 'ບໍ່ມີຊື່',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          (customer.email != null &&
                                  customer.email!.trim().isNotEmpty)
                              ? customer.email!
                              : (customer.contact.isNotEmpty
                                    ? customer.contact
                                    : '-'),
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: () => _showEditForm(customer),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text(
                              'ແກ້ໄຂຂໍ້ມູນໂປຣຟາຍ',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColor.main_color,
                              side: BorderSide(
                                color: AppColor.main_color.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                              backgroundColor: AppColor.main_color.withValues(
                                alpha: 0.06,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'ຂໍ້ມູນສ່ວນຕົວ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),

                  // ກາດລາຍລະອຽດຂໍ້ມູນ
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _InfoTile(
                          icon: Icons.badge_outlined,
                          label: 'ຊື່ ແລະ ນາມສະກຸນ',
                          value: fullName.isNotEmpty ? fullName : '-',
                        ),
                        Divider(
                          height: 1,
                          indent: 68,
                          color: Colors.grey.shade100,
                        ),
                        _InfoTile(
                          icon: Icons.wc_outlined,
                          label: 'ເພດ',
                          value: _formatGender(customer.gender),
                        ),
                        Divider(
                          height: 1,
                          indent: 68,
                          color: Colors.grey.shade100,
                        ),
                        _InfoTile(
                          icon: Icons.phone_outlined,
                          label: 'ເບີໂທຕິດຕໍ່',
                          value: customer.contact.isEmpty
                              ? '-'
                              : customer.contact,
                        ),
                        Divider(
                          height: 1,
                          indent: 68,
                          color: Colors.grey.shade100,
                        ),
                        _InfoTile(
                          icon: Icons.email_outlined,
                          label: 'ອີເມວ',
                          value: customer.email ?? '-',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ModernTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _ModernTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: AppColor.main_color),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColor.main_color, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.red.shade400),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColor.main_color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColor.main_color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}