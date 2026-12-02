import 'package:customer_app/core/network/cloudinary_service.dart';
import 'package:customer_app/core/storage/token_storage.dart';
import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/domain/entities/mechanic.dart';
import 'package:customer_app/feature/presentation/bloc/bill_cubit.dart';
import 'package:customer_app/feature/presentation/widgets/app_color.dart';
import 'package:customer_app/utils/lao_address.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

class BookingBottomSheet {
  static showBookingBottomSheet(
    BuildContext context, {
    required Mechanic mechanic,
    Bill? bill,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF5F7FA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _BookingBottomSheetContent(mechanic: mechanic, bill: bill);
      },
    );
  }
}

class _BookingBottomSheetContent extends StatefulWidget {
  final Mechanic mechanic;
  final Bill? bill;

  const _BookingBottomSheetContent({required this.mechanic, this.bill});

  @override
  State<_BookingBottomSheetContent> createState() =>
      _BookingBottomSheetContentState();
}

class _BookingBottomSheetContentState
    extends State<_BookingBottomSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _villageController = TextEditingController();
  final TextEditingController _locationLinkController = TextEditingController();
  final TextEditingController _problemDescriptionController =
      TextEditingController();
  final List<XFile> _problemImages = [];

  String? _selectedProvince;
  String? _selectedDistrict;
  bool _isLoadingLocation = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _villageController.dispose();
    _locationLinkController.dispose();
    _problemDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!serviceEnabled) {
        _showSnackBar('ກະລຸນາເປີດ GPS (Location Service) ກ່ອນ');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (!mounted) return;
        if (permission == LocationPermission.denied) {
          _showSnackBar('ບໍ່ໄດ້ຮັບອະນຸຍາດໃຫ້ເຂົ້າເຖິບຕຳແໜ່ງ');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showSnackBar('ການເຂົ້າເຖິບຕຳແໜ່ງຖືກປິດຖາວອນ ກະລຸນາເປີດໃນ Settings');
        return;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      final mapUrl =
          'https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}';

      setState(() {
        _locationLinkController.text = mapUrl;
      });
    } catch (e) {
      _showSnackBar('ເກີດຂໍ້ຜິດພາດໃນການດຶງຕຳແໜ່ງ: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _submitBooking() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final now = DateTime.now();
    final customerId = await TokenStorage.getProfileId();
    if (!mounted) return;

    if (customerId == null || customerId.isEmpty) {
      setState(() => _isSubmitting = false);
      _showSnackBar('ບໍ່ພົບຂໍ້ມູນລູກຄ້າ, ກະລຸນາເຂົ້າສູ່ລະບົບໃໝ່');
      return;
    }

    final problemImageUrls = <String>[];
    try {
      if (_problemImages.isNotEmpty) {
        for (final image in _problemImages) {
          final bytes = await image.readAsBytes();
          problemImageUrls.add(
            await CloudinaryService.uploadBytes(bytes, image.name),
          );
          if (!mounted) return;
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showSnackBar('ອັບໂຫຼດຮູບບັນຫາບໍ່ສຳເລັດ: $e');
      return;
    }

    final createdBill = await context.read<BillCubit>().create(
      Bill(
        date: now,
        status: 'PENDING',
        customerId: customerId,
        mechanicId: widget.mechanic.id,
        address:
            'ບ້ານ ${_villageController.text.trim()}, ເມືອງ ${_selectedDistrict}, ແຂວງ ${_selectedProvince}',
        location: _locationLinkController.text.trim(),
        description: _problemDescriptionController.text.trim(),
        problemImages: problemImageUrls,
        items: [],
        repairCost: 0,
        fee: 0,
        sumTotal: 0,
        isPaid: false,
      ),
    );

    if (!mounted) return;

    final billState = context.read<BillCubit>().state;
    if (billState.status == BillStatus.failure || createdBill == null) {
      setState(() => _isSubmitting = false);
      _showSnackBar(billState.message ?? 'ສ້າງບິນບໍ່ສຳເລັດ');
      return;
    }

    final bookingData = {
      'mechanic': widget.mechanic,
      'bill': createdBill,
      'province': _selectedProvince,
      'district': _selectedDistrict,
      'village': _villageController.text.trim(),
      'locationUrl': _locationLinkController.text.trim(),
    };

    debugPrint('Booking Data: $bookingData');
    Navigator.pop(context, bookingData);
  }

  Future<void> _pickProblemImages() async {
    if (_problemImages.length >= 10) {
      _showSnackBar('ອັບໂຫຼດຮູບບັນຫາໄດ້ສູງສຸດ 10 ຮູບ');
      return;
    }

    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 85);
    if (!mounted) return;
    setState(() {
      for (final file in files) {
        if (_problemImages.length >= 10) break;
        _problemImages.add(file);
      }
    });
  }

  void _removeProblemImage(int index) {
    setState(() => _problemImages.removeAt(index));
  }

  InputDecoration _buildInputDecoration({
    required String label,
    String? hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: Colors.grey.shade700, fontSize: 14),
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(icon, color: AppColor.main_color, size: 22),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColor.main_color, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.mechanic;
    final availableDistricts = districtsOf(_selectedProvince);
    final mechanicName = '${m.laoName} ${m.laoLastName ?? ''}'.trim();

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. ແຖບຂີດດ້ານເທິງ (Drag Handle)
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // 2. ຫົວຂໍ້ + ປຸ່ມປິດ
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.main_color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          color: AppColor.main_color,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'ຂໍໍມູນທີ່ຢູ່ນັດໝາຍຊ່າງ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: Colors.grey.shade600),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3. ກາດສະແດງຂໍ້ມູນຊ່າງທີ່ເລືອກ (ໃຫ້ເຂົ້າກັບໜ້າ Profile)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColor.main_color.withOpacity(0.18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey.shade200,
                      child: (m.profile != null && m.profile!.isNotEmpty)
                          ? ClipOval(
                              child: Image.network(
                                m.profile!,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                webHtmlElementStrategy:
                                    WebHtmlElementStrategy.fallback,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : const Icon(Icons.person, color: Colors.grey),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  mechanicName.isNotEmpty
                                      ? mechanicName
                                      : 'ບໍ່ມີຊື່',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2D3142),
                                  ),
                                ),
                              ),
                              if (m.status == 'APPROVED') ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.verified,
                                  color: AppColor.main_color,
                                  size: 16,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.main_color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              m.job?.name ?? 'ຊ່າງທົ່ວໄປ',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColor.main_color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4. Dropdown ເລືອກແຂວງ
              DropdownButtonFormField<String>(
                value: _selectedProvince,
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColor.main_color,
                ),
                decoration: _buildInputDecoration(
                  label: 'ເລືອກແຂວງ',
                  icon: Icons.map_outlined,
                ),
                items: laoProvinces.map((province) {
                  return DropdownMenuItem(
                    value: province,
                    child: Text(
                      province,
                      style: const TextStyle(color: Color(0xFF2D3142)),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedProvince = value;
                    _selectedDistrict = null;
                  });
                },
                validator: (value) => value == null ? 'ກະລຸນາເລືອກແຂວງ' : null,
              ),
              const SizedBox(height: 12),

              // 5. Dropdown ເລືອກເມືອງ
              DropdownButtonFormField<String>(
                value: _selectedDistrict,
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: _selectedProvince == null
                      ? Colors.grey.shade400
                      : AppColor.main_color,
                ),
                decoration: _buildInputDecoration(
                  label: 'ເລືອກເມືອງ',
                  icon: Icons.location_city_outlined,
                ),
                items: availableDistricts.map((district) {
                  return DropdownMenuItem(
                    value: district,
                    child: Text(
                      district,
                      style: const TextStyle(color: Color(0xFF2D3142)),
                    ),
                  );
                }).toList(),
                onChanged: _selectedProvince == null
                    ? null
                    : (value) {
                        setState(() {
                          _selectedDistrict = value;
                        });
                      },
                validator: (value) => value == null ? 'ກະລຸນາເລືອກເມືອງ' : null,
              ),
              const SizedBox(height: 12),

              // 6. ຊ່ອງປ້ອນຊື່ບ້ານ
              TextFormField(
                controller: _villageController,
                style: const TextStyle(color: Color(0xFF2D3142)),
                decoration: _buildInputDecoration(
                  label: 'ປ້ອນຊື່ບ້ານ',
                  hint: 'ຕົວຢ່າງ: ບ້ານ ໂພນໄຊ, ໜ່ວຍ 12...',
                  icon: Icons.home_outlined,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'ກະລຸນາປ້ອນຊື່ບ້ານ'
                    : null,
              ),
              const SizedBox(height: 12),

              // 7. ຊ່ອງ Location ປັດຈຸບັນ + ປຸ່ມດຶງ GPS + ປຸ່ມແຊຣລິ້ງ
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _locationLinkController,
                      style: const TextStyle(
                        color: Color(0xFF2D3142),
                        fontSize: 13,
                      ),
                      decoration: _buildInputDecoration(
                        label: 'ລິ້ງຕຳແໜ່ງ (Location)',
                        hint: 'ກົດປຸ່ມ GPS ເພື່ອດຶງຕຳແໜ່ງ',
                        icon: Icons.pin_drop_outlined,
                        suffixIcon: _locationLinkController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.copy_rounded,
                                  size: 20,
                                  color: AppColor.main_color,
                                ),
                                tooltip: 'ສຳເນົາລິ້ງ',
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(
                                      text: _locationLinkController.text,
                                    ),
                                  );
                                  if (!mounted) return;
                                  _showSnackBar('ສຳເນົາລິ້ງຕຳແໜ່ງແລ້ວ');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // ປຸ່ມດຶງ GPS ປັດຈຸບັນ
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isLoadingLocation
                          ? null
                          : _getCurrentLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.main_color,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoadingLocation
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.my_location_rounded),
                    ),
                  ),
                  // ປຸ່ມ Share ລິ້ງ
                  if (_locationLinkController.text.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 54,
                      child: OutlinedButton(
                        onPressed: () {
                          Share.share(
                            'ທີ່ຢູ່ຂອງຂ້ອຍ: ບ້ານ ${_villageController.text.trim()}, ເມືອງ ${_selectedDistrict ?? ""}, ແຂວງ ${_selectedProvince ?? ""}\n${_locationLinkController.text}',
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColor.main_color,
                          backgroundColor: Colors.white,
                          side: BorderSide(color: AppColor.main_color),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Icon(Icons.share_rounded),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              // 8. ຊ່ອງປັດຈຸບັນສໍາລັບບັນຫາ
              TextFormField(
                controller: _problemDescriptionController,
                maxLines: 3,
                style: const TextStyle(color: Color(0xFF2D3142)),
                decoration: _buildInputDecoration(
                  label: 'ລາຍລະອຽດບັນຫາ',
                  hint: 'ລາຍລະອຽດບັນຫາທີ່ພົບໃນລະບົບ',
                  icon: Icons.description_outlined,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'ກະລຸນາລະບຸລາຍລະອຽດບັນຫາ'
                    : null,
              ),
              const SizedBox(height: 12),

              // 9. ສະແດງຮູບບັນຫາ (ອະນຸຍາດໃຫ້ເພີ່ມ 10 ຮູບ)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ຮູບບັນຫາ (ເພີ່ມໄດ້ສູງສຸດ 10 ຮູບ)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // 9.1. ສະແດງຮູບບັນຫາ
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.main_color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.image_outlined,
                          color: AppColor.main_color,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColor.main_color.withOpacity(0.18),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // 9.1.1. ສະແດງຮູບຕົວຢ່າງ
                              if (_problemImages.isEmpty) ...[
                                SizedBox(
                                  height: 100,
                                  child: Center(
                                    child: Text(
                                      'ບໍ່ມີຮູບບັນຫາໃດໆ',
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ] else ...[
                                SizedBox(
                                  height: 100,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _problemImages.length,
                                    separatorBuilder: (context, index) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (context, index) {
                                      return Stack(
                                        children: [
                                          Container(
                                            width: 100,
                                            height: 100,
                                            decoration: BoxDecoration(
                                              color: AppColor.main_color
                                                  .withOpacity(0.10),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: AppColor.main_color
                                                    .withOpacity(0.20),
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.image_rounded,
                                              color: AppColor.main_color,
                                              size: 36,
                                            ),
                                          ),
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: InkWell(
                                              onTap: () =>
                                                  _removeProblemImage(index),
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  3,
                                                ),
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.close_rounded,
                                                  size: 16,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],

                              const SizedBox(height: 8),

                              // 9.1.2. ປຸ່ມເພີ່ມຮູບ
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: _pickProblemImages,
                                    icon: Icon(
                                      Icons.add_a_photo,
                                      color: AppColor.main_color,
                                      size: 18,
                                    ),
                                    label: Text(
                                      'ເພີ່ມຮູບບັນຫາ',
                                      style: TextStyle(
                                        color: AppColor.main_color,
                                        fontSize: 14,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        side: BorderSide(
                                          color: AppColor.main_color,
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
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // 10. ປຸ່ມຢືນຢັນຂໍໍມູນ (ສີ ແລະ ຂະໜາດຄືກັບປຸ່ມໃນໜ້າ Profile)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitBooking,
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'ຢືນຢັນການເອີ້ນຊ່າງ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.main_color,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
