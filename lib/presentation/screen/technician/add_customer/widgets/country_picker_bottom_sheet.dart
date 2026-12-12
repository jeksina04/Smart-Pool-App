import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_skeleton/domain/model/countries_model.dart';
import 'package:flutter_skeleton/util/app_colors.dart';
import 'package:flutter_skeleton/util/app_typography.dart';

class CountryPickerBottomSheet extends StatefulWidget {
  final List<CountryItem> initialCountries;
  final CountryItem selectedCountry;
  final Future<List<CountryItem>> Function() onLoadCountries;

  const CountryPickerBottomSheet({
    super.key,
    required this.initialCountries,
    required this.selectedCountry,
    required this.onLoadCountries,
  });

  @override
  State<CountryPickerBottomSheet> createState() =>
      _CountryPickerBottomSheetState();
}

class _CountryPickerBottomSheetState extends State<CountryPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  late List<CountryItem> _countries;
  bool _isLoading = false;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _countries = widget.initialCountries;
    if (_countries.isEmpty) {
      _loadCountries();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCountries() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fetched = await widget.onLoadCountries();
      if (!mounted) return;
      setState(() {
        _countries = fetched;
        _isLoading = false;
        if (fetched.isEmpty) {
          _error = 'No countries available.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Unable to load countries.';
      });
    }
  }

  List<CountryItem> get _filteredCountries {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _countries;
    final digitsQuery = q.replaceFirst(RegExp(r'^\+'), '');
    return _countries.where((c) {
      final name = (c.name ?? '').toLowerCase();
      final code = (c.code ?? '').toLowerCase();
      final iso3 = (c.iso3 ?? '').toLowerCase();
      final dial = (c.dialCode ?? '').toLowerCase();
      final dialDigits = dial.replaceFirst(RegExp(r'^\+'), '');
      return name.contains(q) ||
          code.contains(q) ||
          iso3.contains(q) ||
          dial.contains(q) ||
          (digitsQuery.isNotEmpty && dialDigits.contains(digitsQuery));
    }).toList();
  }

  bool _isSameCountry(CountryItem a, CountryItem b) {
    final codeA = a.code?.trim().toUpperCase();
    final codeB = b.code?.trim().toUpperCase();
    if (codeA != null && codeA.isNotEmpty && codeA == codeB) return true;
    return a.dialCode == b.dialCode && a.name == b.name;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final filtered = _filteredCountries;
    final showSections =
        _query.trim().isEmpty && filtered.any((c) => c.popular);

    return Container(
      height: 0.78.sh,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            10.verticalSpace,
            Container(
              width: 38.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFDDE4EE),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select country',
                    style: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(18.r),
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Icon(
                        Icons.close_rounded,
                        size: 22.w,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                height: 44.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6FA),
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _query = val),
                  style: TextStyle(
                    fontFamily: AppTypography.poppinsFont,
                    fontSize: 13.5.sp,
                    color: AppColors.darkNavy,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search country or dial code',
                    hintStyle: TextStyle(
                      fontFamily: AppTypography.poppinsFont,
                      fontSize: 13.sp,
                      color: const Color(0xFF8A99AD),
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20.w,
                      color: const Color(0xFF7A8A9E),
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18.w,
                              color: const Color(0xFF7A8A9E),
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 11.h),
                  ),
                ),
              ),
            ),
            12.verticalSpace,
            const Divider(height: 1, thickness: 1, color: Color(0xFFEFF2F6)),
            Expanded(
              child: _buildListBody(filtered, showSections),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListBody(List<CountryItem> filtered, bool showSections) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _countries.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.poppinsFont,
                  fontSize: 13.5.sp,
                  color: AppColors.textGrey,
                ),
              ),
              12.verticalSpace,
              ElevatedButton(
                onPressed: _loadCountries,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'No matching countries',
          style: TextStyle(
            fontFamily: AppTypography.poppinsFont,
            fontSize: 13.5.sp,
            color: AppColors.textGrey,
          ),
        ),
      );
    }

    if (!showSections) {
      return ListView.separated(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const Divider(
          height: 1,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: Color(0xFFF3F6FA),
        ),
        itemBuilder: (context, index) => _buildCountryTile(filtered[index]),
      );
    }

    final popular = filtered.where((c) => c.popular).toList();
    final others = filtered.where((c) => !c.popular).toList();

    return ListView(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      children: [
        _buildSectionTitle('Popular'),
        ...popular.map(_buildCountryTile),
        if (others.isNotEmpty) ...[
          8.verticalSpace,
          _buildSectionTitle('All countries'),
          ...others.map(_buildCountryTile),
        ],
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

  Widget _buildCountryTile(CountryItem country) {
    final isSelected = _isSameCountry(country, widget.selectedCountry);
    final flag = (country.flag?.trim().isNotEmpty ?? false)
        ? country.flag!.trim()
        : '🌐';
    final name = (country.name?.trim().isNotEmpty ?? false)
        ? country.name!.trim()
        : (country.code ?? '');
    final dial = country.dialCode?.trim() ?? '';

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 2.h),
      leading: Text(
        flag,
        style: TextStyle(fontSize: 22.sp),
      ),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: AppTypography.poppinsFont,
          fontSize: 14.sp,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? AppColors.primaryBlue : AppColors.darkNavy,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            dial,
            style: TextStyle(
              fontFamily: AppTypography.poppinsFont,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.primaryBlue : AppColors.textGrey,
            ),
          ),
          if (isSelected) ...[
            8.horizontalSpace,
            Icon(
              Icons.check_rounded,
              size: 18.w,
              color: AppColors.primaryBlue,
            ),
          ],
        ],
      ),
      onTap: () => Navigator.of(context).pop(country),
    );
  }
}

/// Restricts phone text field input to digits and basic formatting symbols,
/// enforcing an optional country-specific digit limit.
class PhoneDigitsLimitFormatter extends TextInputFormatter {
  final int? maxDigits;

  const PhoneDigitsLimitFormatter({this.maxDigits});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final sanitized = newValue.text.replaceAll(RegExp(r'[^0-9()\-\s]'), '');
    final limit = maxDigits;
    if (limit == null || limit <= 0) {
      if (sanitized == newValue.text) return newValue;
      final clampedOffset =
          newValue.selection.baseOffset.clamp(0, sanitized.length);
      return TextEditingValue(
        text: sanitized,
        selection: TextSelection.collapsed(offset: clampedOffset),
      );
    }

    final buffer = StringBuffer();
    var digitCount = 0;
    for (var i = 0; i < sanitized.length; i++) {
      final code = sanitized.codeUnitAt(i);
      final isDigit = code >= 48 && code <= 57;
      if (isDigit) {
        if (digitCount >= limit) continue;
        digitCount++;
      }
      buffer.writeCharCode(code);
    }
    final result = buffer.toString();
    final baseOffset =
        result == sanitized ? newValue.selection.baseOffset : result.length;
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(
        offset: baseOffset.clamp(0, result.length),
      ),
    );
  }
}
