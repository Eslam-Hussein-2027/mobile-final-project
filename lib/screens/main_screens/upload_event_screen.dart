import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../helpers/consts.dart';
import '../../helpers/functions_helper.dart';
import '../../providers/event_provider.dart';
import '../../widgets/clickables/main_button.dart';
import '../../widgets/inputs/text_field_widget.dart';

/// Admin screen for creating new events
class UploadEventScreen extends StatefulWidget {
  const UploadEventScreen({super.key});

  @override
  State<UploadEventScreen> createState() => _UploadEventScreenState();
}

class _UploadEventScreenState extends State<UploadEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _detailsController = TextEditingController();
  final _priceController = TextEditingController();
  final _timeController = TextEditingController();
  final _totalSeatsController = TextEditingController(text: '100');

  String? _selectedCategory;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _detailsController.dispose();
    _priceController.dispose();
    _timeController.dispose();
    _totalSeatsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        _timeController.text = time.format(context);
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an event date'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final eventProvider = context.read<EventProvider>();

    await eventProvider.addEvent(
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      category: _selectedCategory!,
      date: _selectedDate!,
      time: _timeController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      details: _detailsController.text.trim(),
      totalSeats: int.parse(_totalSeatsController.text.trim()),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Event created successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dateFormat = DateFormat('MMMM dd, yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Create Event')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Event poster placeholder
              Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.5),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 48,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add Event Poster',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '(Optional)',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Event name
              TextFieldWidget(
                controller: _nameController,
                label: 'Event Name',
                hint: 'Enter event name',
                prefixIcon: const Icon(Icons.event),
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    FunctionsHelper.validateRequired(value, 'Event name'),
              ),
              const SizedBox(height: 16),
              // Location
              TextFieldWidget(
                controller: _locationController,
                label: 'Location',
                hint: 'Enter event location',
                prefixIcon: const Icon(Icons.location_on_outlined),
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    FunctionsHelper.validateRequired(value, 'Location'),
              ),
              const SizedBox(height: 16),
              // Category dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: EventCategories.all.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Please select a category' : null,
              ),
              const SizedBox(height: 16),
              // Date picker
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Event Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(
                    _selectedDate != null
                        ? dateFormat.format(_selectedDate!)
                        : 'Select date',
                    style: TextStyle(
                      color: _selectedDate != null
                          ? null
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Time picker
              TextFieldWidget(
                controller: _timeController,
                label: 'Event Time',
                hint: 'Select time',
                prefixIcon: const Icon(Icons.access_time_outlined),
                readOnly: true,
                onTap: _selectTime,
                validator: (value) =>
                    FunctionsHelper.validateRequired(value, 'Event time'),
              ),
              const SizedBox(height: 16),
              // Price
              TextFieldWidget(
                controller: _priceController,
                label: 'Ticket Price (\$)',
                hint: 'Enter ticket price',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                prefixIcon: const Icon(Icons.attach_money),
                textInputAction: TextInputAction.next,
                validator: FunctionsHelper.validatePrice,
              ),
              const SizedBox(height: 16),
              // Total seats
              TextFieldWidget(
                controller: _totalSeatsController,
                label: 'Total Seats',
                hint: 'Enter number of available seats',
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.event_seat_outlined),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter number of seats';
                  }
                  final seats = int.tryParse(value);
                  if (seats == null || seats <= 0) {
                    return 'Please enter a valid number';
                  }
                  if (seats > 10000) {
                    return 'Maximum 10,000 seats allowed';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Details
              TextFieldWidget(
                controller: _detailsController,
                label: 'Event Details',
                hint: 'Enter event description',
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                validator: (value) =>
                    FunctionsHelper.validateRequired(value, 'Event details'),
              ),
              const SizedBox(height: 32),
              // Submit button
              Consumer<EventProvider>(
                builder: (context, provider, _) {
                  return MainButton(
                    label: 'Create Event',
                    onPressed: _handleSubmit,
                    isLoading: provider.isLoading,
                    icon: Icons.add,
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
