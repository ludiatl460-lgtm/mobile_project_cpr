import 'package:customer_app/feature/domain/entities/mechanic.dart';
import 'package:customer_app/feature/presentation/bloc/job_cubit.dart';
import 'package:customer_app/feature/presentation/bloc/mechanic_cubit.dart';
import 'package:customer_app/feature/presentation/widgets/app_color.dart';
import 'package:customer_app/utils/lao_address.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchCtrl = TextEditingController();
  final _provinceCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();

  String _query = '';
  String? _selectedJobId;
  String? _province;
  String? _district;
  bool _showFilters = false;
  int _resetKey = 0; 

  @override
  void initState() {
    super.initState();
    context.read<JobCubit>().getAll();
    context.read<MechanicCubit>().getAll();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _provinceCtrl.dispose();
    _districtCtrl.dispose();
    _villageCtrl.dispose();
    super.dispose();
  }

  // ====================== Helpers ======================

  OutlineInputBorder _border(double width, {Color? color}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: color ?? AppColor.main_color.withOpacity(0.35),
          width: width,
        ),
      );

  InputDecorationTheme get _inputTheme => InputDecorationTheme(
    isDense: true,
    filled: true,
    fillColor: Colors.white,
    border: _border(1),
    enabledBorder: _border(1),
    focusedBorder: _border(1.5, color: AppColor.main_color),
  );

  /// ຮອງຮັບທັງ String ("APPROVED") ແລະ enum
  bool _isApproved(Mechanic m) =>
      m.status.toString().toUpperCase().contains('APPROVED');

  /// "ບ້ານ X, ເມືອງ Y, ແຂວງ Z" -> (village, district, province)
  ({String village, String district, String province}) _parseAddress(
    String raw,
  ) {
    var village = '', district = '', province = '';
    for (final part in raw.split(',')) {
      final s = part.trim();
      if (s.startsWith('ບ້ານ')) {
        village = s.replaceFirst(RegExp(r'^ບ້ານ\s*'), '');
      } else if (s.startsWith('ເມືອງ')) {
        district = s.replaceFirst(RegExp(r'^ເມືອງ\s*'), '');
      } else if (s.startsWith('ແຂວງ')) {
        province = s.replaceFirst(RegExp(r'^ແຂວງ\s*'), '');
      }
    }
    return (village: village, district: district, province: province);
  }

  int get _activeFilterCount =>
      (_province != null ? 1 : 0) +
      (_district != null ? 1 : 0) +
      (_villageCtrl.text.trim().isNotEmpty ? 1 : 0);

  void _clearAddressFilter() {
    setState(() {
      _province = null;
      _district = null;
      _provinceCtrl.clear();
      _districtCtrl.clear();
      _villageCtrl.clear();
      _resetKey++;
    });
  }

  List<Mechanic> _filter(List<Mechanic> all, Map<String, String> jobNames) {
    final tokens = _query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final village = _villageCtrl.text.trim().toLowerCase();

    return all.where((m) {
      if (!_isApproved(m)) return false;
      if (_selectedJobId != null && m.jobId != _selectedJobId) return false;

      final addr = _parseAddress(m.presentAddress);
      if (_province != null && addr.province != _province) return false;
      if (_district != null && addr.district != _district) return false;
      if (village.isNotEmpty && !addr.village.toLowerCase().contains(village)) {
        return false;
      }

      if (tokens.isEmpty) return true;
      final haystack = [
        m.laoName,
        m.laoLastName,
        m.engName,
        m.engLastName,
        m.skill,
        jobNames[m.jobId] ?? '',
        m.presentAddress,
      ].join(' ').toLowerCase();

      // ພິມຫຼາຍຄຳໄດ້ ທຸກຄຳຕ້ອງມີຢູ່ໃນຂໍ້ມູນຊ່າງ (ພິມບາງສ່ວນກໍເຈິ)
      return tokens.every((t) => haystack.contains(t));
    }).toList();
  }

  // ====================== Build ======================

  @override
  Widget build(BuildContext context) {
    final jobState = context.watch<JobCubit>().state;
    final mechanicState = context.watch<MechanicCubit>().state;

    final jobNames = <String, String>{
      for (final j in jobState.jobs)
        if (j.id != null) j.id!: j.name ?? '',
    };
    final results = _filter(mechanicState.mechanics, jobNames);
    final isLoading =
        mechanicState.status == MechanicStatus.loading &&
        mechanicState.mechanics.isEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            // ສ່ວນຫົວ (ຄົ້ນຫາ / ຕົວກອງ / ປະເພດຊ່າງ) ຢູ່ກັບທີ່ ບໍ່ເລື່ອນຕາມ Grid
            // ຈຳກັດຄວາມສູງເພື່ອກັນ overflow ຕອນເປີດຕົວກອງ + keyboard
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.55,
              ),
              child: SingleChildScrollView(child: _buildHeader(jobState)),
            ),
            // ສະເພາະ Grid ທີ່ເລື່ອນໄດ້
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : results.isEmpty
                  ? _buildEmpty()
                  : GridView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 210,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            // ຖ້າ overflow ໃຫ້ຫຼຸດເປັນ 0.58
                            childAspectRatio: 0.62,
                          ),
                      itemCount: results.length,
                      itemBuilder: (context, i) => _MechanicCard(
                        mechanic: results[i],
                        jobName: jobNames[results[i].jobId],
                        address: _parseAddress(results[i].presentAddress),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ====================== Header ======================

  Widget _buildHeader(JobState jobState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _showFilters
                ? _buildAddressFilter()
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: 16),
          _sectionTitle('ປະເພດຊ່າງ'),
          const SizedBox(height: 8),
          _buildJobMenu(jobState),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
    text,
    style: TextStyle(
      color: AppColor.secondary_color,
      fontWeight: FontWeight.bold,
      fontSize: 15,
    ),
  );

  Widget _buildSearchBar() {
    final count = _activeFilterCount;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'ຄົ້ນຫາຊື່, ທັກສະ, ປະເພດຊ່າງ...',
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              enabledBorder: _border(1),
              focusedBorder: _border(1.5, color: AppColor.main_color),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: Material(
            color: _showFilters ? AppColor.main_color : Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _showFilters = !_showFilters),
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColor.main_color.withOpacity(0.35),
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  color: _showFilters ? Colors.white : AppColor.main_color,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ====================== ແຂວງ / ເມືອງ / ບ້ານ ======================

  Widget _buildAddressFilter() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.main_color.withOpacity(0.15)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final fieldWidth = (constraints.maxWidth - gap) / 2;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _sectionTitle('ຄົ້ນຫາຕາມທີ່ຢູ່')),
                  if (_activeFilterCount > 0)
                    TextButton(
                      onPressed: _clearAddressFilter,
                      child: const Text('ລ້າງ'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownMenu<String>(
                    key: ValueKey('p-$_resetKey'),
                    controller: _provinceCtrl,
                    width: fieldWidth,
                    label: const Text('ແຂວງ'),
                    enableFilter: true,
                    requestFocusOnTap: true,
                    menuHeight: 300,
                    inputDecorationTheme: _inputTheme,
                    dropdownMenuEntries: laoProvinces
                        .map(
                          (p) => DropdownMenuEntry<String>(value: p, label: p),
                        )
                        .toList(),
                    onSelected: (value) {
                      setState(() {
                        _province = value;
                        _district = null;
                        _districtCtrl.clear();
                      });
                    },
                  ),
                  const SizedBox(width: gap),
                  DropdownMenu<String>(
                    key: ValueKey('d-$_resetKey-$_province'),
                    controller: _districtCtrl,
                    width: fieldWidth,
                    enabled: _province != null,
                    label: const Text('ເມືອງ'),
                    enableFilter: true,
                    requestFocusOnTap: true,
                    menuHeight: 300,
                    inputDecorationTheme: _inputTheme,
                    dropdownMenuEntries: districtsOf(_province)
                        .map(
                          (d) => DropdownMenuEntry<String>(value: d, label: d),
                        )
                        .toList(),
                    onSelected: (value) => setState(() => _district = value),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _villageCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'ບ້ານ',
                  hintText: 'ປ້ອນຊື່ບ້ານ',
                  prefixIcon: const Icon(Icons.home_outlined),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: _border(1),
                  focusedBorder: _border(1.5, color: AppColor.main_color),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ====================== ເມນູ job ======================

  Widget _buildJobMenu(JobState state) {
    if (state.status == JobStatus.loading && state.jobs.isEmpty) {
      return const SizedBox(
        height: 40,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (state.status == JobStatus.failure) {
      return Text(
        state.message ?? 'ເກີດຂໍ້ຜິດພາດ',
        style: const TextStyle(color: Colors.red),
      );
    }

    final jobs = state.jobs;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: jobs.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final String label = isAll
              ? 'ທັງໝົດ'
              : (jobs[index - 1].name ?? '');
          final id = isAll ? null : jobs[index - 1].id;
          final selected = _selectedJobId == id;

          return ChoiceChip(
            label: Text(label),
            selected: selected,
            showCheckmark: false,
            selectedColor: AppColor.main_color,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : AppColor.main_color,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
            side: BorderSide(
              color: selected
                  ? AppColor.main_color
                  : AppColor.main_color.withOpacity(0.35),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onSelected: (_) => setState(() => _selectedJobId = id),
          );
        },
      ),
    );
  }

  // ====================== Empty ======================

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'ບໍ່ພົບຊ່າງທີ່ຕ້ອງການ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'ລອງປ່ຽນຄຳຄົ້ນຫາ ຫຼື ລ້າງຕົວກອງ',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

// ====================== ຮູບ + ປ້າຍສະຖານະ ======================

class _BadgeOverlay extends StatelessWidget {
  final bool isActive;
  final Widget child;

  const _BadgeOverlay({required this.isActive, required this.child});

  @override
  Widget build(BuildContext context) {
    final color = isActive ? const Color(0xFF16A34A) : Colors.grey.shade600;
    final label = isActive ? 'ຫວ່າງ' : 'ບໍ່ຫວ່າງ';

    return SizedBox(
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ====================== Card ຊ່າງ ======================

class _MechanicCard extends StatelessWidget {
  final Mechanic mechanic;
  final String? jobName;
  final ({String village, String district, String province}) address;

  const _MechanicCard({
    required this.mechanic,
    required this.jobName,
    required this.address,
  });

  /// ແຖວ "key: value" ໂດຍ key ເປັນໂຕເຂັ້ມ
  Widget _addressLine(String key, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$key: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 11.5, height: 1.3, color: Colors.grey.shade600),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fullName = '${mechanic.laoName} ${mechanic.laoLastName}';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          // TODO: ໄປໜ້າລາຍລະອຽດຊ່າງ
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: _BadgeOverlay(
                    isActive: mechanic.isActive == true,
                    child: Image.network(
                      mechanic.profile ?? '',
                      fit: BoxFit.cover,
                      loadingBuilder: (c, child, p) => p == null
                          ? child
                          : Container(
                              color: Colors.grey.shade100,
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            ),
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade100,
                        child: Icon(
                          Icons.person,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (jobName != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.main_color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          jobName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColor.main_color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    // ທີ່ຢູ່: ບ້ານ / ເມືອງ / ແຂວງ ລົງແຖວກັນ
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _addressLine('ບ້ານ', address.village),
                              _addressLine('ເມືອງ', address.district),
                              _addressLine('ແຂວງ', address.province),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.workspace_premium_outlined,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'ປະສົບການ ${mechanic.experience} ປີ',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey.shade600,
                          ),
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
  }
}