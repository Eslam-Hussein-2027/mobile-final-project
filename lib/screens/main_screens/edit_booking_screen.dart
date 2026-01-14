import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../helpers/consts.dart';
import '../../helpers/functions_helper.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/clickables/main_button.dart';
import '../../widgets/inputs/text_field_widget.dart';
import '../../widgets/dialogs/confirm_dialog.dart';
import '../../widgets/statics/ticket_stepper.dart';

/// Admin booking edit screen
class EditBookingScreen extends StatefulWidget {
  final BookingModel booking;

  const EditBookingScreen({super.key, required this.booking});

  @override
  State<EditBookingScreen> createState() => _EditBookingScreenState();
}

class _EditBookingScreenState extends State<EditBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _attendeeNameController;
  late TextEditingController _phoneController;
  late TextEditingController _seatNumberController;
  late int _ticketCount;
  late String _status;

  @override
  void initState() {
    super.initState();
    _attendeeNameController = TextEditingController(
      text: widget.booking.attendeeName,
    );
    _phoneController = TextEditingController(text: widget.booking.phone);
    _seatNumberController = TextEditingController(
      text: widget.booking.seatNumber.toString(),
    );
    _ticketCount = widget.booking.ticketCount;
    _status = widget.booking.status;
  }

  @override
  void dispose() {
    _attendeeNameController.dispose();
    _phoneController.dispose();
    _seatNumberController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    final bookingProvider = context.read<BookingProvider>();
    final seatNumber = int.parse(_seatNumberController.text.trim());

    // Calculate new total
    final pricePerTicket =
        widget.booking.totalAmount / widget.booking.ticketCount;
    final newTotal = pricePerTicket * _ticketCount;

    final updatedBooking = widget.booking.copyWith(
      attendeeName: _attendeeNameController.text.trim(),
      phone: _phoneController.text.trim(),
      seatNumber: seatNumber,
      ticketCount: _ticketCount,
      totalAmount: newTotal,
      status: _status,
    );

    final success = await bookingProvider.updateBooking(updatedBooking);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.errorMessage ?? 'Update failed'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Delete Booking',
      message:
          'Are you sure you want to delete this booking? This action cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );

    if (!confirmed || !mounted) return;

    final bookingProvider = context.read<BookingProvider>();
    final success = await bookingProvider.deleteBooking(widget.booking.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dateFormat = DateFormat('MMMM dd, yyyy - hh:mm a');
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    // Calculate dynamic total
    final pricePerTicket =
        widget.booking.totalAmount / widget.booking.ticketCount;
    final currentTotal = pricePerTicket * _ticketCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Booking'),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: colorScheme.error),
            onPressed: _handleDelete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Booking header card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.confirmation_number,
                        size: 40,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.booking.eventName,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Booked: ${dateFormat.format(widget.booking.createdAt)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Form fields
              Text(
                'Booking Details',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFieldWidget(
                controller: _attendeeNameController,
                label: 'Attendee Name',
                prefixIcon: const Icon(Icons.person_outline),
                validator: (value) =>
                    FunctionsHelper.validateRequired(value, 'Attendee name'),
              ),
              const SizedBox(height: 16),
              TextFieldWidget(
                controller: _phoneController,
                label: 'Phone Number',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_outlined),
                validator: FunctionsHelper.validatePhone,
              ),
              const SizedBox(height: 16),
              TextFieldWidget(
                controller: _seatNumberController,
                label: 'Seat Number',
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.event_seat_outlined),
                validator: FunctionsHelper.validateSeatNumber,
              ),
              const SizedBox(height: 16),
              // Status dropdown
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Booking Status',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: BookingStatus.all.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _getStatusColor(status, colorScheme),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(status[0].toUpperCase() + status.substring(1)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _status = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              // Ticket count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Number of tickets', style: textTheme.bodyLarge),
                  TicketStepper(
                    value: _ticketCount,
                    onChanged: (value) {
                      setState(() {
                        _ticketCount = value;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Total amount display
              Card(
                color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Amount',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        currencyFormat.format(currentTotal),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Update button
              Consumer<BookingProvider>(
                builder: (context, provider, _) {
                  return MainButton(
                    label: 'Update Booking',
                    onPressed: _handleUpdate,
                    isLoading: provider.isLoading,
                    icon: Icons.save,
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

  Color _getStatusColor(String status, ColorScheme colorScheme) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return colorScheme.error;
      default:
        return colorScheme.primary;
    }
  }
}
