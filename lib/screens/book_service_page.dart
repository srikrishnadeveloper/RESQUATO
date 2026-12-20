import 'package:flutter/material.dart';
import 'package:my_flutter_app/roadside_validation.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geocoding/geocoding.dart';
import 'package:my_flutter_app/demo_mode.dart';
import 'package:my_flutter_app/status_service.dart';
import 'workflow_shell.dart';

class BookServicePage extends StatefulWidget {
  final String username;
  final VoidCallback? onRequestSubmitted;

  const BookServicePage({
    super.key,
    required this.username,
    this.onRequestSubmitted,
  });

  @override
  State<BookServicePage> createState() => _BookServicePageState();
}

class _BookServicePageState extends State<BookServicePage> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _customMessageController = TextEditingController();
  final _contactNumberController = TextEditingController();

  String? _selectedVehicleType;
  String? _selectedServiceType;
  String? _selectedTimeSlot;
  DateTime? _selectedDate;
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

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      field.didChange(picked);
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
      _selectedServiceType = null;
      _selectedTimeSlot = null;
      _selectedDate = null;
      _latitude = null;
      _longitude = null;
      _fetchedLocationText = null;
    });
  }

  String? _validatePhone(String? value) =>
      RoadsideInputValidation.phoneNumber(value);

  Future<void> _bookService() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final location = _locationController.text.trim();
    final notes = _customMessageController.text.trim();
    final dateLabel = DateFormat('d MMM yyyy').format(_selectedDate!);
    final structuredMessage = StringBuffer('Service type: $_selectedServiceType');
    if (notes.isNotEmpty) {
      structuredMessage.write('\nNotes: $notes');
    }
    final statusMessage =
        'Service booking received · $_selectedServiceType · $dateLabel · $_selectedTimeSlot · $_selectedVehicleType · $location';

    if (kResquatoDemoMode) {
      await Future.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      recordDemoStatus(statusMessage, serviceType: 'booking');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo service booking recorded — opening status.'),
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
      await supabase.from('service_bookings').insert({
        'username': widget.username,
        'location_text': location,
        'latitude': _latitude,
        'longitude': _longitude,
        'custom_message': structuredMessage.toString(),
        'vehicle_type': _selectedVehicleType,
        'preferred_date': DateFormat('yyyy-MM-dd').format(_selectedDate!),
        'preferred_time_slot': _selectedTimeSlot,
        'contact_number': _contactNumberController.text.trim(),
      });
      await recordProductionStatus(
        supabase: supabase,
        username: widget.username,
        serviceType: 'booking',
        message: statusMessage,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Service booking submitted — opening status.'),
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
            content: Text('Failed to book service: $error'),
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
        eyebrow: 'service booking',
        title: 'Book the right service window.',
        subtitle:
            'Choose the service, vehicle, time and pickup location before sending the booking request.',
        icon: Icons.book_online,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResqFormSection(
                title: 'What service does the vehicle need?',
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedServiceType,
                      decoration: const InputDecoration(
                        labelText: 'Service type',
                        prefixIcon: Icon(Icons.build_circle_outlined),
                      ),
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'General checkup', child: Text('General checkup')),
                        DropdownMenuItem(value: 'Brake inspection', child: Text('Brake inspection')),
                        DropdownMenuItem(value: 'Battery service', child: Text('Battery service')),
                        DropdownMenuItem(value: 'Oil and fluids', child: Text('Oil and fluids')),
                        DropdownMenuItem(value: 'Tyre service', child: Text('Tyre service')),
                        DropdownMenuItem(value: 'Other repair', child: Text('Other repair')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedServiceType = value;
                        });
                      },
                      validator: (value) => value == null ? 'Select service type' : null,
                    ),
                    const SizedBox(height: 12),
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
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ResqFormSection(
                title: 'When should the service happen?',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormField<DateTime>(
                      validator: (_) => _selectedDate == null ? 'Choose a preferred date' : null,
                      builder: (field) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _isSubmitting ? null : () => _pickDate(field),
                              icon: const Icon(Icons.calendar_month_outlined, size: 18),
                              label: Text(
                                _selectedDate == null
                                    ? 'Choose preferred date'
                                    : DateFormat('EEE, d MMM yyyy').format(_selectedDate!),
                              ),
                            ),
                            if (field.hasError)
                              Padding(
                                padding: const EdgeInsets.only(top: 7, left: 4),
                                child: Text(
                                  field.errorText!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTimeSlot,
                      decoration: const InputDecoration(
                        labelText: 'Preferred time slot',
                        prefixIcon: Icon(Icons.schedule_outlined),
                      ),
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(
                          value: '9:00 AM - 12:00 PM',
                          child: Text('9:00 AM – 12:00 PM'),
                        ),
                        DropdownMenuItem(
                          value: '12:00 PM - 3:00 PM',
                          child: Text('12:00 PM – 3:00 PM'),
                        ),
                        DropdownMenuItem(
                          value: '3:00 PM - 6:00 PM',
                          child: Text('3:00 PM – 6:00 PM'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedTimeSlot = value;
                        });
                      },
                      validator: (value) => value == null ? 'Select time slot' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ResqFormSection(
                title: 'Where should the service team come?',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: 'Service location or nearest landmark',
                        hintText: 'Example: home, office parking, nearest service lane',
                        prefixIcon: const Icon(Icons.location_on_outlined),
                      ),
                      onChanged: _dropEditedLocationCoordinates,
                      validator: (value) {
                        final clean = value?.trim() ?? '';
                        if (clean.isEmpty) {
                          return 'Enter or fetch the service location';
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
                title: 'How should the service team coordinate?',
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
                        labelText: 'Notes for the service team (optional)',
                        hintText: 'Vehicle model, symptoms, parking or access instructions',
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
                  MapEntry('Service', _selectedServiceType ?? ''),
                  MapEntry('Vehicle', _selectedVehicleType ?? ''),
                  MapEntry(
                    'Schedule',
                    [
                      if (_selectedDate != null) DateFormat('d MMM').format(_selectedDate!),
                      if (_selectedTimeSlot != null) _selectedTimeSlot!,
                    ].join(' · '),
                  ),
                  MapEntry('Location', _locationController.text.trim()),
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
                      : const Icon(Icons.event_available_outlined, color: Colors.white, size: 19),
                  onPressed: _isSubmitting || _isFetchingLocation ? null : _bookService,
                  label: Text(_isSubmitting ? 'Sending booking request' : 'Send booking request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
