import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _api = ApiService();

  String? _selectedDistrict;
  String? _selectedArea;
  List<String> _districts = [];
  List<String> _areas = [];
  bool _loadingDistricts = true;
  bool _loadingAreas = false;

  @override
  void initState() {
    super.initState();
    _loadDistricts();

    // Pre-fill current selections
    final provider = context.read<ScheduleProvider>();
    _selectedDistrict = provider.selectedDistrict;
    _selectedArea = provider.selectedArea;
  }

  Future<void> _loadDistricts() async {
    try {
      final districts = await _api.fetchDistricts();
      setState(() {
        _districts = districts;
        _loadingDistricts = false;
      });

      // If a district is already selected, load its areas
      if (_selectedDistrict != null) {
        await _loadAreas(_selectedDistrict!);
      }
    } catch (e) {
      setState(() => _loadingDistricts = false);
    }
  }

  Future<void> _loadAreas(String district) async {
    setState(() => _loadingAreas = true);
    try {
      final areas = await _api.fetchAreas(district);
      setState(() {
        _areas = areas;
        _loadingAreas = false;
      });
    } catch (e) {
      setState(() => _loadingAreas = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Your Location',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose your district and area to receive accurate power cut schedules.',
            ),
            const SizedBox(height: 24),

            // District Dropdown
            if (_loadingDistricts)
              const CircularProgressIndicator()
            else
              DropdownButtonFormField<String>(
                value: _selectedDistrict,
                decoration: const InputDecoration(
                  labelText: 'District',
                  border: OutlineInputBorder(),
                ),
                items: _districts
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (district) async {
                  setState(() {
                    _selectedDistrict = district;
                    _selectedArea = null;
                    _areas = [];
                  });
                  if (district != null) await _loadAreas(district);
                },
              ),

            const SizedBox(height: 16),

            // Area Dropdown
            if (_loadingAreas)
              const CircularProgressIndicator()
            else
              DropdownButtonFormField<String>(
                value: _selectedArea,
                decoration: const InputDecoration(
                  labelText: 'Area',
                  border: OutlineInputBorder(),
                ),
                items: _areas
                    .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                    .toList(),
                onChanged: _selectedDistrict == null
                    ? null
                    : (area) => setState(() => _selectedArea = area),
                hint: _selectedDistrict == null
                    ? const Text('Select district first')
                    : null,
              ),

            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save & Get Schedule'),
                onPressed: (_selectedDistrict != null && _selectedArea != null)
                    ? () async {
                        await context.read<ScheduleProvider>().selectLocation(
                          _selectedDistrict!,
                          _selectedArea!,
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Location saved! Fetching schedule...',
                              ),
                            ),
                          );
                        }
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
