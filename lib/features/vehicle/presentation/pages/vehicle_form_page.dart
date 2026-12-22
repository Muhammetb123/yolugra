import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/utils/safe_insets.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/counter_field.dart';
import '../../../../init/dependency_injection.dart';
import '../../domain/vehicle.dart';
import '../bloc/vehicle_cubits.dart';
import '../widgets/vehicle_labels.dart';
import '../widgets/vehicle_photo_picker.dart';

/// Adds or edits a car. Pops with the saved vehicle.
@RoutePage()
class VehicleFormPage extends StatelessWidget {
  const VehicleFormPage({super.key, this.vehicle});

  final Vehicle? vehicle;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => VehicleFormCubit(sl()),
    child: _Form(vehicle: vehicle),
  );
}

// Limits the backend enforces for a vehicle.
const _nameMax = 40;
const _colorMax = 30;
const _plateMax = 20;
const _yearMin = 1950;
const _yearMax = 2100;
const _seatsMax = 8;

class _Form extends StatefulWidget {
  const _Form({this.vehicle});
  final Vehicle? vehicle;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _key = GlobalKey<FormState>();
  late final _brand = TextEditingController(text: widget.vehicle?.brand);
  late final _model = TextEditingController(text: widget.vehicle?.model);
  late final _color = TextEditingController(text: widget.vehicle?.color);
  late final _plate = TextEditingController(text: widget.vehicle?.plate);
  late final _year = TextEditingController(text: widget.vehicle?.year?.toString());
  late VehicleType? _type = widget.vehicle?.type;
  late int _seats = widget.vehicle?.passengerSeats ?? 4;
  String? _photo;

  @override
  void dispose() {
    for (final c in [_brand, _model, _color, _plate, _year]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_key.currentState!.validate()) return;
    context.read<VehicleFormCubit>().save(
      Vehicle(
        id: widget.vehicle?.id,
        brand: _brand.text.trim(),
        model: _model.text.trim(),
        color: _color.text.trim(),
        plate: _plate.text.trim(),
        year: int.tryParse(_year.text.trim()),
        type: _type,
        passengerSeats: _seats,
      ),
      photoPath: _photo,
    );
  }

  /// Pops with the saved vehicle, or shows why saving failed.
  void _onState(BuildContext context, VehicleFormState s) {
    if (s.status == LoadStatus.success && s.saved != null) {
      showMessage(context, context.l10n.vehicleSaved);
      context.router.maybePop(s.saved);
    } else if (s.status == LoadStatus.failure) {
      showError(context, s.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final existingPhoto = widget.vehicle?.photoUrl;
    return BlocConsumer<VehicleFormCubit, VehicleFormState>(
      listener: _onState,
      builder: (context, s) => Scaffold(
        appBar: AppBar(title: Text(widget.vehicle == null ? l.vehicleAdd : l.vehicleEdit)),
        body: Form(
          key: _key,
          child: ListView(
            padding: withBottomInset(context, const EdgeInsets.all(16)),
            children: [
              VehiclePhotoPicker(
                path: _photo,
                existingUrl: existingPhoto,
                onPicked: (path) => setState(() => _photo = path),
              ),
              const SizedBox(height: 16),
              _RequiredField(
                controller: _brand,
                label: l.vehicleBrand,
                hint: l.vehicleBrandHint,
                max: _nameMax,
                capitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              _RequiredField(
                controller: _model,
                label: l.vehicleModel,
                hint: l.vehicleModelHint,
                max: _nameMax,
                capitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              _RequiredField(
                controller: _color,
                label: l.vehicleColor,
                max: _colorMax,
                capitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              _RequiredField(
                controller: _plate,
                label: l.vehiclePlate,
                helper: l.vehiclePlateNote,
                max: _plateMax,
                capitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 12),
              _YearField(controller: _year),
              const SizedBox(height: 12),
              _TypeField(value: _type, onChanged: (v) => setState(() => _type = v)),
              const SizedBox(height: 16),
              CounterField(
                label: l.vehicleSeats,
                value: _seats,
                min: 1,
                max: _seatsMax,
                onChanged: (v) => setState(() => _seats = v),
              ),
              Text(l.publishSeatsHint, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 24),
              PrimaryButton(label: l.commonSave, loading: s.status == LoadStatus.loading, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

/// The optional body type.
class _TypeField extends StatelessWidget {
  const _TypeField({required this.value, required this.onChanged});

  final VehicleType? value;
  final ValueChanged<VehicleType?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DropdownButtonFormField<VehicleType?>(
      initialValue: value,
      decoration: InputDecoration(labelText: '${l.vehicleType} (${l.commonOptional.toLowerCase()})'),
      items: [
        DropdownMenuItem(value: null, child: Text(l.commonNotSpecified)),
        for (final t in VehicleType.values) DropdownMenuItem(value: t, child: Text(l.vehicleTypeLabel(t))),
      ],
      onChanged: onChanged,
    );
  }
}

/// A required text field of at most [max] characters.
class _RequiredField extends StatelessWidget {
  const _RequiredField({
    required this.controller,
    required this.label,
    required this.max,
    required this.capitalization,
    this.hint,
    this.helper,
  });

  final TextEditingController controller;
  final String label;
  final int max;
  final TextCapitalization capitalization;
  final String? hint;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TextFormField(
      controller: controller,
      textCapitalization: capitalization,
      decoration: InputDecoration(labelText: label, hintText: hint, helperText: helper, helperMaxLines: 2),
      validator: (v) {
        final t = v?.trim() ?? '';
        if (t.isEmpty) return l.validationRequired;
        return t.length > max ? l.validationTooLong(max) : null;
      },
    );
  }
}

/// The optional model year, four digits within the backend's range.
class _YearField extends StatelessWidget {
  const _YearField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
      decoration: InputDecoration(labelText: '${l.vehicleYear} (${l.commonOptional.toLowerCase()})'),
      validator: (v) {
        if (v == null || v.isEmpty) return null;
        final y = int.tryParse(v);
        return y == null || y < _yearMin || y > _yearMax ? l.validationYear : null;
      },
    );
  }
}
