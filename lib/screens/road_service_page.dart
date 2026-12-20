import 'package:flutter/material.dart';
import 'package:my_flutter_app/roadside_validation.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geocoding/geocoding.dart';
import 'package:my_flutter_app/demo_mode.dart';
import 'package:my_flutter_app/status_service.dart';
import 'workflow_shell.dart';

class RoadServicePage extends StatefulWidget {
  final String username;
  final VoidCallback? onRequestSubmitted;

  const RoadServicePage({
    super.key,
    required this.username,
    this.onRequestSubmitted,
  });

  @override
  State<RoadServicePage> createState() => _RoadServicePageState();
}

class _RoadServicePageState extends State<RoadServicePage> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _customMessageController = TextEditingController();
  final _contactNumberController = TextEditingController();

  String? _selectedVehicleType;
  String? _selectedProblemCategory;
  bool _isSubmitting = false;
  bool _isFetchingLocation = false;
  double? _latitude;
  double? _longitude;
  String? _fetchedLocationText;

  Future<void> _fetchLocation() async {
    setState(() {
      _isFetchingLocation = true;
    });
    try {
      final status = await Permission.location.request();

      if (status.isGranted) {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Location services are disabled. Please enable them.',
              ),
              action: SnackBarAction(
                label: 'Enable',
                onPressed: Geolocator.openLocationSettings,
              ),
            ),
          );
          return;
        }

        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        Placemark? first;
        try {
          final placemarks = await placemarkFromCoordinates(
            position.latitude,
            position.longitude,
          );
          first = placemarks.isNotEmpty ? placemarks.first : null;
        } catch (_) {
          first = null;
        }
        final coordinates =
            '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
        final addressParts = first == null
            ? <String>[]
            : [
                first.name,
                first.street,
                first.locality,
                first.administrativeArea,
                first.country,
              ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();
        final address = addressParts.isEmpty ? coordinates : addressParts.join(', ');

        if (!mounted) return;
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
          _locationController.text = address;
          _fetchedLocationText = address;
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Location permission denied. Enter the nearest landmark instead.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch location: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingLocation = false;
        });
      }
    }
  }

  Future<void> _moveToStatus() async {
    await Future.delayed(const Duration(milliseconds: 650));
    if (mounted) {
      widget.onRequestSubmitted?.call();
    }
  }

  void _dropEditedLocationCoordinates(String value) {
    if (_latitude == null && _longitude == null) return;
    if (RoadsideInputValidation.locationTextMatchesFetchedEvidence(
      currentLocationText: value,
      fetchedLocationText: _fetchedLocationText,
    )) {
      return;
    }

    setState(() {
      _latitude = null;
      _longitude = null;
      _fetchedLocationText = null;
    });
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _locationController.clear();
    _customMessageController.clear();
    _contactNumberController.clear();
    setState(() {
      _selectedVehicleType = null;
      _selectedProblemCategory = null;
      _latitude = null;
      _longitude = null;
      _fetchedLocationText = null;
    });
  }

  String? _validatePhone(String? value) =>
      RoadsideInputValidation.phoneNumber(value);

  Future<void> _sendRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final location = _locationController.text.trim();
    final contactDigits = _contactNumberController.text.replaceAll(RegExp(r'\D'), '');
    final contactEnding = contactDigits.length >= 4
        ? 'contact ••${contactDigits.substring(contactDigits.length - 4)}'
        : 'contact shared';
    final statusMessage =
        'Roadside assistance received · ${_selectedVehicleType!} · ${_selectedProblemCategory!} · $contactEnding · $location';

    if (kResquatoDemoMode) {
      await Future.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      recordDemoStatus(statusMessage, serviceType: 'roadside');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo roadside request recorded — opening status.'),
          backgroundColor: Colors.green,
        ),
      );
      _resetForm();
      setState(() => _isSubmitting = false);
      await _moveToStatus();
      return;
    }

    final supabase = Supabase.instance.client;

    try {
      await supabase.from('roadside_requests').insert({
        'username': widget.username,
        'location_text': location,
        'latitude': _latitude,
        'longitude': _longitude,
        'custom_message': _customMessageController.text.trim().isEmpty
            ? null
            : _customMessageController.text.trim(),
        'vehicle_type': _selectedVehicleType,
        'problem_category': _selectedProblemCategory,
        'contact_number': _contactNumberController.text.trim(),
      });
      await recordProductionStatus(
        supabase: supabase,
        username: widget.username,
        serviceType: 'roadside',
        message: statusMessage,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Roadside request submitted — opening status.'),
          backgroundColor: Colors.green,
        ),
      );
      _resetForm();
      setState(() => _isSubmitting = false);
      await _moveToStatus();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit request: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted && _isSubmitting) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _customMessageController.dispose();
    _contactNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summaryListenable = Listenable.merge([
      _locationController,
      _customMessageController,
      _contactNumberController,
    ]);

    return Scaffold(
      body: ResqWorkflowShell(
        eyebrow: 'roadside assistance',
        title: 'Get the right help to this vehicle.',
        subtitle:
            'Identify the vehicle and problem first so the responder arrives with the right equipment.',
        icon: Icons.car_repair,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ResqSafetyNotice(
                message:
                    'If you are in immediate danger, move away from traffic and contact local emergency services first.',
              ),
              const SizedBox(height: 16),
              ResqFormSection(
                title: 'Where is the vehicle?',
                description: 'Use live location when safe, or type the nearest visible landmark.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: 'Location or nearest landmark',
                        hintText: 'Example: service lane near shell petrol bunk',
                        prefixIcon: const Icon(Icons.location_on_outlined),
                      ),
                      onChanged: _dropEditedLocationCoordinates,
                      validator: (value) {
                        final clean = value?.trim() ?? '';
                        if (clean.isEmpty) {
                          return 'Enter or fetch the vehicle location';
                        }
                        if (clean.length < 6) {
                          return 'Add a clearer landmark or address';
                        }
                        return null;
                      },
                      minLines: 1,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 9),
                    OutlinedButton.icon(
                      onPressed: _isSubmitting || _isFetchingLocation ? null : _fetchLocation,
                      icon: _isFetchingLocation
                          ? const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location, size: 18),
                      label: Text(
                        _isFetchingLocation ? 'Fetching location' : 'Use current location',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ResqFormSection(
                title: 'What vehicle and problem is it?',
                description: 'These two choices decide what equipment the responder brings.',
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedVehicleType,
                      decoration: const InputDecoration(
                        labelText: 'Vehicle type',
                        prefixIcon: Icon(Icons.directions_car_outlined),
                      ),
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'Car', child: Text('Car')),
                        DropdownMenuItem(value: 'Bike', child: Text('Bike')),
                        DropdownMenuItem(value: 'Truck', child: Text('Truck')),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedVehicleType = value;
                        });
                      },
                      validator: (value) => value == null ? 'Select vehicle type' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedProblemCategory,
                      decoration: const InputDecoration(
                        labelText: 'Problem category',
                        prefixIcon: Icon(Icons.report_problem_outlined),
                      ),
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'Flat Tire', child: Text('Flat tire')),
                        DropdownMenuItem(value: 'Dead Battery', child: Text('Dead battery')),
                        DropdownMenuItem(value: 'Engine Issue', child: Text('Engine issue')),
                        DropdownMenuItem(value: 'Lockout', child: Text('Lockout')),
                        DropdownMenuItem(value: 'Towing', child: Text('Towing')),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedProblemCategory = value;
                        });
                      },
                      validator: (value) => value == null ? 'Select problem category' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ResqFormSection(
                title: 'How should the responder coordinate?',
                child: Column(
                  children: [
                    TextFormField(
                      controller: _contactNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Contact number',
                        hintText: 'Example: +91 98765 43210',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s()]+')),
                      ],
                      validator: _validatePhone,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _customMessageController,
                      decoration: const InputDecoration(
                        labelText: 'Notes for the responder (optional)',
                        hintText: 'Warning lights, whether the vehicle starts, access constraints',
                        prefixIcon: Icon(Icons.message_outlined),
                      ),
                      maxLines: 3,
                      maxLength: 180,
                      buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ResqReviewSummary(
                listenable: summaryListenable,
                entriesBuilder: () => [
                  MapEntry('Location', _locationController.text.trim()),
                  MapEntry('Vehicle', _selectedVehicleType ?? ''),
                  MapEntry('Problem', _selectedProblemCategory ?? ''),
                  MapEntry('Contact', _contactNumberController.text.trim()),
                  MapEntry('Notes', _customMessageController.text.trim()),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.white, size: 19),
                  onPressed: _isSubmitting || _isFetchingLocation ? null : _sendRequest,
                  label: Text(_isSubmitting ? 'Sending roadside request' : 'Send roadside request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
