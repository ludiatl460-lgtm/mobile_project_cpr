import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:heroman_app/core/auth/auth.dart';
import 'package:heroman_app/core/network/dio_client.dart';
import 'package:heroman_app/core/storage/token_storage.dart';
import 'package:heroman_app/feature/data/models/mechanic_model.dart';
import 'package:heroman_app/feature/presentation/screen/login_screen.dart';
import 'package:heroman_app/feature/presentation/widgets/app_color.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  MechanicModel? _mechanic;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mechanicId = await TokenStorage.getProfileId();
      if (mechanicId == null || mechanicId.isEmpty) {
        throw Exception('ບໍ່ພົບລະຫັດໂປຣຟາຍຊ່າງ');
      }

      final response = await DioClient.dio.get('/mechanic/$mechanicId');
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw Exception('ຂໍ້ມູນໂປຣຟາຍບໍ່ຖືກຕ້ອງ');
      }

      if (!mounted) return;
      setState(() {
        _mechanic = MechanicModel.fromJson(data);
        _isLoading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error =
            e.response?.data?['message']?.toString() ?? 'ບໍ່ສາມາດໂຫຼດໂປຣຟາຍໄດ້';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _saveProfile(Map<String, dynamic> data) async {
    if (_mechanic?.id == null) return;

    setState(() => _isSaving = true);
    try {
      final response = await DioClient.dio.patch(
        '/mechanic/${_mechanic!.id}',
        data: data,
      );
      if (!mounted) return;

      final updated = response.data;
      setState(() {
        _mechanic = updated is Map<String, dynamic>
            ? MechanicModel.fromJson(updated)
            : _mechanic;
        _isSaving = false;
      });

      Navigator.pop(context);
      _showMessage('ບັນທຶກໂປຣຟາຍສຳເລັດ', success: true);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      final message = e.response?.data is Map
          ? e.response?.data['message']?.toString()
          : null;
      _showMessage(message ?? 'ບັນທຶກໂປຣຟາຍບໍ່ສຳເລັດ');
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage('ບັນທຶກໂປຣຟາຍບໍ່ສຳເລັດ');
    }
  }

  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> _logout() async {
    await Auth().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColor.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColor.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppColor.textSecondary,
                ),
                const SizedBox(height: 12),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _loadProfile,
                  icon: const Icon(Icons.refresh),
                  label: const Text('ໂຫຼດໃໝ່'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final mechanic = _mechanic!;
    final fullName = [
      mechanic.laoName,
      mechanic.laoLastName,
    ].where((value) => value != null && value.trim().isNotEmpty).join(' ');

    return Scaffold(
      backgroundColor: AppColor.background,
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColor.main_color,
                    AppColor.main_color.withValues(alpha: 0.82),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: Colors.white,
                    backgroundImage: (mechanic.profile ?? '').isNotEmpty
                        ? NetworkImage(mechanic.profile!)
                        : null,
                    child: (mechanic.profile ?? '').isEmpty
                        ? Text(
                            mechanic.laoName.isNotEmpty
                                ? mechanic.laoName[0].toUpperCase()
                                : 'M',
                            style: TextStyle(
                              color: AppColor.main_color,
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    fullName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    mechanic.job?.name ?? 'ຊ່າງຜູ້ປະຕິບັດງານ',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openEditSheet(mechanic),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('ແກ້ໄຂໂປຣຟາຍ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColor.main_color,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              title: 'ຂໍ້ມູນສ່ວນຕົວ',
              icon: Icons.person_outline_rounded,
              children: [
                _infoTile(Icons.badge_outlined, 'ຊື່ ແລະ ນາມສະກຸນ', fullName),
                _infoTile(
                  Icons.translate,
                  'ຊື່ພາສາອັງກິດ',
                  [mechanic.engName, mechanic.engLastName]
                      .where(
                        (value) => value != null && value.trim().isNotEmpty,
                      )
                      .join(' '),
                ),
                _infoTile(
                  Icons.wc_outlined,
                  'ເພດ',
                  mechanic.gender == 'MALE'
                      ? 'ຊາຍ'
                      : mechanic.gender == 'FEMALE'
                      ? 'ຍິງ'
                      : mechanic.gender,
                ),
                _infoTile(
                  Icons.cake_outlined,
                  'ວັນເດືອນປີເກີດ',
                  _formatDate(mechanic.birth),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: 'ຂໍ້ມູນຕິດຕໍ່',
              icon: Icons.contact_phone_outlined,
              children: [
                _infoTile(Icons.phone_outlined, 'ເບີໂທ', mechanic.tel),
                _infoTile(Icons.email_outlined, 'ອີເມວ', mechanic.email),
                _infoTile(
                  Icons.location_on_outlined,
                  'ທີ່ຢູ່ປັດຈຸບັນ',
                  mechanic.presentAddress,
                ),
                _infoTile(
                  Icons.home_outlined,
                  'ທີ່ຢູ່ກຳເນີດ',
                  mechanic.bornAddress,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: 'ຂໍ້ມູນການເຮັດວຽກ',
              icon: Icons.build_outlined,
              children: [
                _infoTile(
                  Icons.handyman_outlined,
                  'ຊຳນານພິເສດ',
                  mechanic.skill?.isNotEmpty == true ? mechanic.skill! : '-',
                ),
                _infoTile(
                  Icons.workspace_premium_outlined,
                  'ປະສົບການ',
                  '${mechanic.experience} ປີ',
                ),
                _infoTile(
                  Icons.description_outlined,
                  'ສະຖານະ',
                  mechanic.status,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: 'CV ແລະ Portfolio',
              icon: Icons.collections_bookmark_outlined,
              children: [
                if (mechanic.cv.isNotEmpty)
                  InkWell(
                    onTap: () async {
                      final uri = Uri.tryParse(mechanic.cv);
                      if (uri != null) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.picture_as_pdf_outlined,
                            color: AppColor.secondary_color,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'ເປີດ CV',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Icon(Icons.open_in_new, size: 18),
                        ],
                      ),
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('ຍັງບໍ່ມີ CV'),
                  ),
                if (mechanic.portfolio.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: mechanic.portfolio
                        .map(
                          (url) => ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              url,
                              width: 92,
                              height: 92,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 92,
                                height: 92,
                                color: AppColor.background,
                                child: const Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('ອອກຈາກລະບົບ'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.secondary_color,
                side: BorderSide(color: AppColor.secondary_color),
                padding: const EdgeInsets.symmetric(vertical: 14),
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

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColor.main_color, size: 21),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppColor.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColor.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openEditSheet(MechanicModel mechanic) {
    final laoName = TextEditingController(text: mechanic.laoName);
    final laoLastName = TextEditingController(text: mechanic.laoLastName ?? '');
    final engName = TextEditingController(text: mechanic.engName);
    final engLastName = TextEditingController(text: mechanic.engLastName ?? '');
    final email = TextEditingController(text: mechanic.email);
    final tel = TextEditingController(text: mechanic.tel);
    final presentAddress = TextEditingController(text: mechanic.presentAddress);
    final bornAddress = TextEditingController(text: mechanic.bornAddress);
    final skill = TextEditingController(text: mechanic.skill ?? '');
    final experience = TextEditingController(
      text: mechanic.experience.toString(),
    );

    String profileUrl = mechanic.profile ?? '';
    String cvUrl = mechanic.cv;
    final portfolioUrls = <String>[...mechanic.portfolio];
    File? selectedProfile;
    File? selectedCv;
    final selectedPortfolio = <File>[];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (sheetStateContext, setSheetState) {
              Future<void> pickProfile() async {
                final picked = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 85,
                  maxWidth: 1600,
                );
                if (picked != null) {
                  setSheetState(() {
                    selectedProfile = File(picked.path);
                  });
                }
              }

              Future<void> pickCv() async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: const ['pdf', 'doc', 'docx'],
                );
                if (result != null && result.files.single.path != null) {
                  setSheetState(() {
                    selectedCv = File(result.files.single.path!);
                  });
                }
              }

              Future<void> pickPortfolio() async {
                final remaining =
                    6 - (portfolioUrls.length + selectedPortfolio.length);
                if (remaining <= 0) {
                  _showMessage('ສາມາດເພີ່ມ Portfolio ໄດ້ສູງສຸດ 6 ຮູບ');
                  return;
                }
                final picked = await ImagePicker().pickMultiImage(
                  imageQuality: 85,
                  maxWidth: 1600,
                );
                if (picked.isNotEmpty) {
                  setSheetState(() {
                    selectedPortfolio.addAll(
                      picked.take(remaining).map((item) => File(item.path)),
                    );
                  });
                }
              }

              return SafeArea(
                top: false,
                child: SizedBox(
                  height: MediaQuery.sizeOf(sheetContext).height * 0.86,
                  child: Column(
                    children: [
                      Container(
                        width: 42,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColor.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'ແກ້ໄຂໂປຣຟາຍ',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _editField(laoName, 'ຊື່ພາສາລາວ'),
                              _editField(laoLastName, 'ນາມສະກຸນພາສາລາວ'),
                              _editField(engName, 'ຊື່ພາສາອັງກິດ'),
                              _editField(engLastName, 'ນາມສະກຸນພາສາອັງກິດ'),
                              _editField(
                                email,
                                'ອີເມວ',
                                keyboardType: TextInputType.emailAddress,
                              ),
                              _editField(
                                tel,
                                'ເບີໂທ',
                                keyboardType: TextInputType.phone,
                              ),
                              _editField(
                                presentAddress,
                                'ທີ່ຢູ່ປັດຈຸບັນ',
                                maxLines: 2,
                              ),
                              _editField(
                                bornAddress,
                                'ທີ໢ຢູ່ກຳເນີດ',
                                maxLines: 2,
                              ),
                              _editField(skill, 'ຊຳນານພິເສດ'),
                              _editField(
                                experience,
                                'ປະສົບການ (ປີ)',
                                keyboardType: TextInputType.number,
                              ),

                              const Text(
                                'ຮູບໂປຣຟາຍ',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 44,
                                    backgroundColor: AppColor.background,
                                    backgroundImage: selectedProfile != null
                                        ? FileImage(selectedProfile!)
                                        : profileUrl.isNotEmpty
                                        ? NetworkImage(profileUrl)
                                        : null,
                                    child:
                                        selectedProfile == null &&
                                            profileUrl.isEmpty
                                        ? const Icon(
                                            Icons.person_outline,
                                            size: 36,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  OutlinedButton.icon(
                                    onPressed: pickProfile,
                                    icon: const Icon(
                                      Icons.photo_library_outlined,
                                    ),
                                    label: const Text('ເລືອກຮູບ'),
                                  ),
                                  if (selectedProfile != null ||
                                      profileUrl.isNotEmpty)
                                    IconButton(
                                      tooltip: 'ລຶບຮູບໂປຣຟາຍ',
                                      onPressed: () => setSheetState(() {
                                        selectedProfile = null;
                                        profileUrl = '';
                                      }),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 16),
                              const Text(
                                'CV',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColor.background,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColor.border),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.picture_as_pdf_outlined,
                                      color: AppColor.secondary_color,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        selectedCv?.path
                                                .split(Platform.pathSeparator)
                                                .last ??
                                            (cvUrl.isNotEmpty
                                                ? 'CV ປັດຈຸບັນ'
                                                : 'ຍັງບໍ່ມີ CV'),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed: pickCv,
                                      icon: const Icon(Icons.upload_file),
                                      label: Text(
                                        selectedCv != null || cvUrl.isNotEmpty
                                            ? 'ປ່ຽນ CV'
                                            : 'ອັບໂຫຼດ CV',
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),
                              const Text(
                                'ຮູບຜົນງານ Portfolio',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (var i = 0; i < portfolioUrls.length; i++)
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Image.network(
                                            portfolioUrls[i],
                                            width: 92,
                                            height: 92,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Positioned(
                                          right: 0,
                                          top: 0,
                                          child: IconButton(
                                            onPressed: () => setSheetState(
                                              () => portfolioUrls.removeAt(i),
                                            ),
                                            icon: const Icon(
                                              Icons.cancel,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  for (
                                    var i = 0;
                                    i < selectedPortfolio.length;
                                    i++
                                  )
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Image.file(
                                            selectedPortfolio[i],
                                            width: 92,
                                            height: 92,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Positioned(
                                          right: 0,
                                          top: 0,
                                          child: IconButton(
                                            onPressed: () => setSheetState(
                                              () =>
                                                  selectedPortfolio.removeAt(i),
                                            ),
                                            icon: const Icon(
                                              Icons.cancel,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (portfolioUrls.length +
                                          selectedPortfolio.length <
                                      6)
                                    InkWell(
                                      onTap: pickPortfolio,
                                      child: Container(
                                        width: 92,
                                        height: 92,
                                        decoration: BoxDecoration(
                                          color: AppColor.background,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: AppColor.border,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.add_a_photo_outlined,
                                          color: AppColor.main_color,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isSaving
                                  ? null
                                  : () => Navigator.pop(sheetContext),
                              child: const Text('ຍົກເລີກ'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isSaving
                                  ? null
                                  : () async {
                                      setSheetState(() {});
                                      setState(() => _isSaving = true);

                                      String? uploadedProfile = profileUrl;
                                      if (selectedProfile != null) {
                                        uploadedProfile =
                                            await _uploadFileToCloudinary(
                                              selectedProfile!,
                                              'profile',
                                            );
                                        if (uploadedProfile == null) {
                                          setState(() => _isSaving = false);
                                          return;
                                        }
                                      }

                                      String? uploadedCv = cvUrl;
                                      if (selectedCv != null) {
                                        uploadedCv =
                                            await _uploadFileToCloudinary(
                                              selectedCv!,
                                              'cv',
                                            );
                                        if (uploadedCv == null) {
                                          setState(() => _isSaving = false);
                                          return;
                                        }
                                      }

                                      final uploadedPortfolio = <String>[
                                        ...portfolioUrls,
                                      ];
                                      for (final file in selectedPortfolio) {
                                        final url =
                                            await _uploadFileToCloudinary(
                                              file,
                                              'portfolio',
                                            );
                                        if (url == null) {
                                          setState(() => _isSaving = false);
                                          return;
                                        }
                                        uploadedPortfolio.add(url);
                                      }

                                      final experienceValue =
                                          int.tryParse(
                                            experience.text.trim(),
                                          ) ??
                                          mechanic.experience;
                                      await _saveProfile({
                                        'laoName': laoName.text.trim(),
                                        'laoLastName': laoLastName.text.trim(),
                                        'engName': engName.text.trim(),
                                        'engLastName': engLastName.text.trim(),
                                        'email': email.text.trim(),
                                        'tel': tel.text.trim(),
                                        'profile': uploadedProfile,
                                        'presentAddress': presentAddress.text
                                            .trim(),
                                        'bornAddress': bornAddress.text.trim(),
                                        'skill': skill.text.trim(),
                                        'cv': uploadedCv,
                                        'portfolio': uploadedPortfolio,
                                        'experience': experienceValue,
                                      });
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.main_color,
                                foregroundColor: Colors.white,
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('ບັນທຶກ'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _editField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColor.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.border),
          ),
        ),
      ),
    );
  }

  Future<String?> _uploadFileToCloudinary(File file, String subFolder) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.uri.pathSegments.last,
        ),
        'upload_preset': 'kenglee',
        'folder': 'image_kyc/$subFolder',
      });

      final response = await Dio().post(
        'https://api.cloudinary.com/v1_1/g8cjkrtc/auto/upload',
        data: formData,
      );
      final url = response.data['secure_url'];
      return url is String && url.isNotEmpty ? url : null;
    } catch (_) {
      _showMessage('ອັບໂຫຼດໄຟລ໌ບໍ່ສຳເລັດ');
      return null;
    }
  }
}
