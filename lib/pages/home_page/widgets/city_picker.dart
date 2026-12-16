import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';

import '/backend/city_profile.dart';
import 'city_common.dart';

/// Position de l'appareil → commune (liste officielle). Null si refusé ou
/// introuvable.
Future<CommuneHit?> locateCommune() async {
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return null;
  }
  final pos = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
  );
  return communeAt(pos.latitude, pos.longitude);
}

/// Feuille de recherche d'une commune de France. Renvoie la commune choisie.
Future<CommuneHit?> showCityPicker(BuildContext context) {
  return showModalBottomSheet<CommuneHit>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => const _CityPickerSheet(),
  );
}

class _CityPickerSheet extends StatefulWidget {
  const _CityPickerSheet();

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<CommuneHit> _results = [];
  bool _loading = false;
  bool _locating = false;
  bool _error = false;
  int _query = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value));
  }

  Future<void> _search(String value) async {
    final id = ++_query;
    if (value.trim().length < 2) {
      setState(() {
        _results = [];
        _loading = false;
        _error = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final hits = await searchCommunes(value);
      if (!mounted || id != _query) return;
      setState(() {
        _results = hits;
        _loading = false;
        _error = false;
      });
    } catch (_) {
      if (!mounted || id != _query) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      final c = await locateCommune();
      if (!mounted) return;
      if (c != null) {
        Navigator.of(context).pop(c);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'citypicker_locate_error'))));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(context, 'citypicker_locate_error'))));
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.black12, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(tr(context, 'citypicker_title'),
                        style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: kCityText)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: _onChanged,
                onSubmitted: _search,
                decoration: InputDecoration(
                  hintText: tr(context, 'citypicker_hint'),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: kCityBg,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: _locating
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location, color: kCityGreen),
              title: Text(tr(context, 'citypicker_locate'),
                  style: GoogleFonts.readexPro(
                      color: kCityGreen, fontWeight: FontWeight.w500)),
              onTap: _locating ? null : _locate,
            ),
            const Divider(height: 1),
            Expanded(child: _buildResults(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error) {
      return _message(tr(context, 'citypicker_error'));
    }
    if (_controller.text.trim().length >= 2 && _results.isEmpty) {
      return _message(tr(context, 'citypicker_empty'));
    }
    return ListView.separated(
      itemCount: _results.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 20),
      itemBuilder: (context, i) {
        final c = _results[i];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: const Icon(Icons.location_city_outlined, color: kCityMuted),
          title: Text(c.name,
              style: GoogleFonts.readexPro(
                  fontWeight: FontWeight.w600, color: kCityText)),
          subtitle: Text(
            [
              if (c.postcodes.isNotEmpty)
                c.postcodes.length > 1
                    ? '${c.postcodes.first} …'
                    : c.postcodes.first,
              if (c.department.isNotEmpty)
                '${c.department} (${c.departmentCode})',
            ].join(' · '),
            style: GoogleFonts.readexPro(fontSize: 13, color: kCityMuted),
          ),
          onTap: () => Navigator.of(context).pop(c),
        );
      },
    );
  }

  Widget _message(String text) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text,
            textAlign: TextAlign.center,
            style: GoogleFonts.readexPro(color: kCityMuted)),
      );
}
