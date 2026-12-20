import 'package:flutter/material.dart';
import '../theme.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geocoding/geocoding.dart';
import 'package:my_flutter_app/demo_mode.dart';
import 'package:my_flutter_app/roadside_validation.dart';
import 'package:my_flutter_app/status_service.dart';
import 'workflow_shell.dart';

class FuelDeliveryPage extends StatefulWidget {
  final String username;
  final VoidCallback? onRequestSubmitted;

  const FuelDeliveryPage({
    super.key,
    required this.username,
    this.onRequestSubmitted,
  });

  @override
  State<FuelDeliveryPage> createState() => _FuelDeliveryPageState();
}

class _FuelDeliveryPageState extends State<FuelDeliveryPage> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _customMessageController = TextEditingController();
  final _fuelQuantityController = TextEditingController();
  final _paymentAmountController = TextEditingController();

  String? _selectedFuelType;
  bool _isSubmitting = false;
  bool _isFetchingLocation = false;
  bool _showPaymentEstimate = false;
  double? _latitude;
  double? _longitude;
  String? _fetchedLocationText;

  static final _decimalFormatter = FilteringTextInputFormatter.allow(
    RegExp(r'^\d*\.?\d{0,2}$'),
  );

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

  String _formatNumber(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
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
    _fuelQuantityController.clear();
    _paymentAmountController.clear();
    setState(() {
      _selectedFuelType = null;
      _showPaymentEstimate = false;
      _latitude = null;
      _longitude = null;
      _fetchedLocationText = null;
    });
  }

  Future<void> _sendRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedFuelType == null) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final location = _locationController.text.trim();
    final fuelQuantity = double.tryParse(_fuelQuantityController.text.trim());
    final paymentText = _paymentAmountController.text.trim();
    final paymentAmount = paymentText.isEmpty ? null : double.tryParse(paymentText);

    if (!RoadsideInputValidation.isFuelQuantityValid(
      _fuelQuantityController.text,
    )) {
      setState(() => _isSubmitting = false);
      return;
    }
    if (!RoadsideInputValidation.isPaymentEstimateValid(paymentText)) {
      setState(() => _isSubmitting = false);
      return;
    }

    final quantityLabel = '${_formatNumber(fuelQuantity!)} L';
    final paymentLabel = paymentAmount == null
        ? 'provider confirms price'
        : '₹${_formatNumber(paymentAmount)} estimate';
    final statusMessage =
        'Fuel delivery received · ${_selectedFuelType!} · $quantityLabel · $paymentLabel · $location';

    if (kResquatoDemoMode) {
      await Future.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      recordDemoStatus(statusMessage, serviceType: 'fuel');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo fuel request recorded — opening status.'),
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
      await supabase.from('fuel_requests').insert({
        'username': widget.username,
        'location_text': location,
        'latitude': _latitude,
        'longitude': _longitude,
        'custom_message': _customMessageController.text.trim().isEmpty
            ? null
            : _customMessageController.text.trim(),
        'fuel_quantity': fuelQuantity,
        'fuel_type': _selectedFuelType,
        'payment_amount': paymentAmount,
      });
      await recordProductionStatus(
        supabase: supabase,
        username: widget.username,
        serviceType: 'fuel',
        message: statusMessage,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fuel request submitted — opening status.'),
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

  String _fuelSummary() {
    final quantity = _fuelQuantityController.text.trim();
    if (quantity.isEmpty) return '';
    if (!RoadsideInputValidation.isFuelQuantityValid(quantity)) {
      return 'quantity needs correction';
    }
    return '$quantity L';
  }

  String _paymentSummary() {
    final amount = _paymentAmountController.text.trim();
    if (amount.isEmpty) return '';
    if (!RoadsideInputValidation.isPaymentEstimateValid(amount)) {
      return 'estimate needs correction';
    }
    return '₹$amount estimate';
  }

  @override
  void dispose() {
    _locationController.dispose();
    _customMessageController.dispose();
    _fuelQuantityController.dispose();
    _paymentAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summaryListenable = Listenable.merge([
      _locationController,
      _customMessageController,
      _fuelQuantityController,
      _paymentAmountController,
    ]);

    return Scaffold(
      body: ResqWorkflowShell(
        eyebrow: 'fuel dispatch',
        title: 'Send fuel to the right location.',
        subtitle:
            'Confirm where the vehicle is, how much fuel is needed, and what the responder should know before dispatch.',
        icon: Icons.local_gas_station,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ResqSafetyNotice(
                message:
                    'If the vehicle is in a dangerous position, move to safety before completing the request.',
              ),
              const SizedBox(height: 16),
              ResqFormSection(
                title: 'Where should the fuel reach?',
                description: 'Use live location when safe, or type the nearest landmark clearly.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: 'Location or nearest landmark',
                        hintText: 'Example: NH-48 near Hosur toll gate',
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
                title: 'What fuel does the vehicle need?',
                description: 'Choose the fuel type first, then enter the quantity in litres.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormField<String>(
                      validator: (_) => _selectedFuelType == null
                          ? 'Select petrol or diesel'
                          : null,
                      builder: (field) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                for (final type in const ['Petrol', 'Diesel'])
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: type == 'Petrol' ? 6 : 0,
                                        left: type == 'Diesel' ? 6 : 0,
                                      ),
                                      child: _FuelChoice(
                                        label: type,
                                        selected: _selectedFuelType == type,
                                        onTap: () {
                                          setState(() {
                                            _selectedFuelType = type;
                                          });
                                          field.didChange(type);
                                        },
                                      ),
                                    ),
                                  ),
                              ],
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
                    TextFormField(
                      controller: _fuelQuantityController,
                      decoration: const InputDecoration(
                        labelText: 'Fuel quantity',
                        hintText: 'Example: 5 or 5.5',
                        suffixText: 'litres',
                        prefixIcon: Icon(Icons.local_gas_station_outlined),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [_decimalFormatter],
                      validator: RoadsideInputValidation.fuelQuantity,
                    ),
                    const SizedBox(height: 12),
                    if (!_showPaymentEstimate)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _isSubmitting
                              ? null
                              : () => setState(() => _showPaymentEstimate = true),
                          icon: const Icon(Icons.currency_rupee_outlined, size: 17),
                          label: const Text('Add payment estimate (optional)'),
                        ),
                      )
                    else
                      TextFormField(
                        controller: _paymentAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Estimated payment (optional)',
                          hintText: 'Provider confirms final price',
                          prefixText: '₹ ',
                          prefixIcon: Icon(Icons.currency_rupee_outlined),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [_decimalFormatter],
                        validator: RoadsideInputValidation.paymentEstimate,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ResqFormSection(
                title: 'What should the responder know?',
                child: TextFormField(
                  controller: _customMessageController,
                  decoration: const InputDecoration(
                    labelText: 'Notes for the responder (optional)',
                    hintText: 'Vehicle model, exact side of road, access instructions',
                    prefixIcon: Icon(Icons.message_outlined),
                  ),
                  minLines: 2,
                  maxLines: 3,
                  maxLength: 180,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                ),
              ),
              const SizedBox(height: 16),
              ResqReviewSummary(
                listenable: summaryListenable,
                entriesBuilder: () => [
                  MapEntry('Location', _locationController.text.trim()),
                  MapEntry('Fuel', [
                    if (_selectedFuelType != null) _selectedFuelType!,
                    _fuelSummary(),
                  ].where((part) => part.isNotEmpty).join(' · ')),
                  MapEntry('Payment', _paymentSummary()),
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
                  label: Text(_isSubmitting ? 'Sending fuel request' : 'Send fuel request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuelChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FuelChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label fuel',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          height: 48,
          decoration: BoxDecoration(
            color: selected ? ResqColors.rescue : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected ? ResqColors.rescue : const Color(0xFFD5C8B4),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.local_gas_station_outlined,
                size: 17,
                color: selected ? Colors.white : ResqColors.asphalt,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : ResqColors.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
