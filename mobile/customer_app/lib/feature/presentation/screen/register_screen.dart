import 'package:customer_app/feature/domain/entities/customer.dart';
import 'package:customer_app/feature/domain/entities/user.dart';
import 'package:customer_app/feature/presentation/bloc/customer_cubit.dart';
import 'package:customer_app/feature/presentation/bloc/user_cubit.dart';
import 'package:customer_app/feature/presentation/widgets/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  String? _selectedGender;
  bool _isSubmitting = false;

  final List<String> _genders = ['ຊາຍ', 'ຍິງ'];
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _lastname = TextEditingController();
  final TextEditingController _contact = TextEditingController();
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _name.dispose();
    _lastname.dispose();
    _contact.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: AppColor.main_color,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                  const Text(
                    "ກັບຄືນ",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Center(
                child: SizedBox(
                  width: size.width * 0.25,
                  child: Image.asset(
                    "assets/images/logo_app.png",
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 8,
              child: Container(
                width: size.width,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "ສ້າງບັນຊີໃໝ່",
                          style: TextStyle(
                            fontSize: 24,
                            color: AppColor.main_color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "ກະລຸນາປ້ອນຂໍ້ມູນສ່ວນຕົວຂອງທ່ານເພື່ອລົງທະບຽນ",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                contrl: _name,
                                label: 'ຊື່ *',
                                hint: 'ປ້ອນຊື່',
                                icon: Icons.person_outline,
                                validator: (val) =>
                                    val == null || val.trim().isEmpty
                                    ? 'ກະລຸນາປ້ອນຊື່'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                contrl: _lastname,
                                label: 'ນາມສະກຸນ',
                                hint: 'ປ້ອນນາມສະກຸນ',
                                icon: Icons.person_outline,
                                isRequired: false,
                                validator: (val) => null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'ເພດ *',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedGender,
                          decoration: _inputDecoration(
                            hint: "ເລືອກເພດ",
                            icon: Icons.wc_outlined,
                          ),
                          items: _genders.map((gender) {
                            return DropdownMenuItem(
                              value: gender == "ຊາຍ" ? "MALE" : "FEMALE",
                              child: Text(gender),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedGender = value;
                            });
                          },
                          validator: (val) =>
                              val == null ? 'ກະລຸນາເລືອກເພດ' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: 'ເບີໂທລະສັບ *',
                          contrl: _contact,
                          hint: 'ປ້ອນເບີໂທລະສັບ',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'ກະລຸນາປ້ອນເບີໂທລະສັບ'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: 'ອີເມວ',
                          contrl: _email,
                          hint: 'example@email.com',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          isRequired: false,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return null;
                            final email = val.trim();
                            return RegExp(
                                  r"^[^@\s]+@[^@\s]+\.[^@\s]+$",
                                ).hasMatch(email)
                                ? null
                                : 'ອີເມວບໍ່ຖືກຕ້ອງ';
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: 'ຊື່ຜູ້ໃຊ້ລະບົບ *',
                          hint: 'ປ້ອນຊື່ຜູ້ໃຊ້',
                          contrl: _username,
                          icon: Icons.account_circle_outlined,
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'ກະລຸນາປ້ອນຊື່ຜູ້ໃຊ້'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'ລະຫັດຜ່ານ *',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _password,
                          obscureText: _obscurePassword,
                          decoration: _inputDecoration(
                            hint: "ປ້ອນລະຫັດຜ່ານ",
                            icon: Icons.lock_outline,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          validator: (val) =>
                              val == null || val.trim().length < 6
                              ? 'ລະຫັດຜ່ານຕ້ອງມີຢ່າງໜ້ອຍ 6 ຕົວອັກສອນ'
                              : null,
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.secondary_color,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            onPressed: _isSubmitting
                                ? null
                                : () async {
                                    if (!_formKey.currentState!.validate())
                                      return;

                                    setState(() => _isSubmitting = true);

                                    try {
                                      final createdUser = await context
                                          .read<UserCubit>()
                                          .create(
                                            User(
                                              username: _username.text.trim(),
                                              password: _password.text.trim(),
                                              role: 'CUSTOMER',
                                            ),
                                          );

                                      if (createdUser == null ||
                                          createdUser.id == null) {
                                        throw Exception(
                                          'ບໍ່ສາມາດສ້າງຜູ້ໃຊ້ໄດ້',
                                        );
                                      }

                                      final customer = Customer(
                                        name: _name.text.trim(),
                                        lastname: _lastname.text.trim(),
                                        gender: _selectedGender ?? 'MALE',
                                        contact: _contact.text.trim(),
                                        email: _email.text.trim().isEmpty
                                            ? null
                                            : _email.text.trim(),
                                        userId: createdUser.id!,
                                      );

                                      await context
                                          .read<CustomerCubit>()
                                          .create(customer);
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('ລົງທະບຽນສຳເລັດແລ້ວ'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                        context.pop();
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              e.toString().replaceFirst(
                                                'Exception: ',
                                                '',
                                              ),
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() => _isSubmitting = false);
                                      }
                                    }
                                  },
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text(
                                    "ລົງທະບຽນ",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required IconData icon,
    bool isRequired = true,
    TextEditingController? contrl,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: contrl,
          keyboardType: keyboardType,
          decoration: _inputDecoration(hint: hint, icon: icon),
          validator: validator,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      prefixIcon: Icon(icon, color: AppColor.main_color),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColor.main_color, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}
