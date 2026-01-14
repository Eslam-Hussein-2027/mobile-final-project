import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../helpers/functions_helper.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/clickables/main_button.dart';
import '../../widgets/inputs/text_field_widget.dart';
import '../../widgets/dialogs/confirm_dialog.dart';
import '../../widgets/statics/info_tile.dart';
import '../../widgets/statics/ticket_stepper.dart';

/// Booking details screen with edit/delete functionality
class BookingDetailsScreen extends StatefulWidget {
  final BookingModel booking;

  const BookingDetailsScreen({super.key, required this.booking});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  bool _isEditing = false;
  late TextEditingController _attendeeNameController;
  late TextEditingController _phoneController;
  late TextEditingController _seatNumberController;
  late int _ticketCount;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    _attendeeNameController = TextEditingController(
      text: widget.booking.attendeeName,
    );
    _phoneController = TextEditingController(text: widget.booking.phone);
    _seatNumberController = TextEditingController(
      text: widget.booking.seatNumber.toString(),
    );
    _ticketCount = widget.booking.ticketCount;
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

    // Calculate new total (get price from original total / original ticket count)
    final pricePerTicket =
        widget.booking.totalAmount / widget.booking.ticketCount;
    final newTotal = pricePerTicket * _ticketCount;

    final updatedBooking = widget.booking.copyWith(
      attendeeName: _attendeeNameController.text.trim(),
      phone: _phoneController.text.trim(),
      seatNumber: seatNumber,
      ticketCount: _ticketCount,
      totalAmount: newTotal,
    );

    final success = await bookingProvider.updateBooking(updatedBooking);

    if (!mounted) return;

    if (success) {
      setState(() {
        _isEditing = false;
      });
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

  Future<void> _handleShare() async {
    final booking = widget.booking;
    final ticketInfo =
        '''
🎫 Event Ticket

📍 Event: ${booking.eventName}
👤 Attendee: ${booking.attendeeName}
💺 Seat: ${booking.seatNumber}
🎟️ Tickets: ${booking.ticketCount}
💰 Total: \$${booking.totalAmount.toStringAsFixed(2)}
📋 Booking ID: ${booking.id}
✅ Status: ${booking.status.toUpperCase()}

Show this ticket at the event entrance!
''';

    await Share.share(ticketInfo, subject: 'Ticket for ${booking.eventName}');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dateFormat = DateFormat('MMMM dd, yyyy - hh:mm a');
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: _handleShare,
            ),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
          if (!_isEditing)
            IconButton(
              icon: Icon(Icons.delete_outline, color: colorScheme.error),
              onPressed: _handleDelete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _isEditing
            ? _buildEditForm(textTheme)
            : _buildDetails(colorScheme, textTheme, dateFormat, currencyFormat),
      ),
    );
  }

  Widget _buildDetails(
    ColorScheme colorScheme,
    TextTheme textTheme,
    DateFormat dateFormat,
    NumberFormat currencyFormat,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ticket header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colorScheme.primaryContainer,
                colorScheme.secondaryContainer,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(
                Icons.confirmation_number,
                size: 48,
                color: colorScheme.onPrimaryContainer,
              ),
              const SizedBox(height: 12),
              Text(
                widget.booking.eventName,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(colorScheme),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  widget.booking.status.toUpperCase(),
                  style: textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // QR Code Section
        Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Ticket QR Code',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: QrImageView(
                      data:
                          'TICKET:${widget.booking.id}|EVENT:${widget.booking.eventId}|SEAT:${widget.booking.seatNumber}',
                      version: QrVersions.auto,
                      size: 180,
                      backgroundColor: Colors.white,
                      errorCorrectionLevel: QrErrorCorrectLevel.M,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Booking ID: ${widget.booking.id.substring(0, 8)}...',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Booking details
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Booking Information',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                InfoTile(
                  icon: Icons.person,
                  label: 'Attendee',
                  value: widget.booking.attendeeName,
                ),
                const SizedBox(height: 12),
                InfoTile(
                  icon: Icons.phone,
                  label: 'Phone',
                  value: widget.booking.phone,
                ),
                const SizedBox(height: 12),
                InfoTile(
                  icon: Icons.event_seat,
                  label: 'Seat Number',
                  value: widget.booking.seatNumber.toString(),
                ),
                const SizedBox(height: 12),
                InfoTile(
                  icon: Icons.confirmation_number,
                  label: 'Tickets',
                  value: '${widget.booking.ticketCount} ticket(s)',
                ),
                const SizedBox(height: 12),
                InfoTile(
                  icon: Icons.attach_money,
                  label: 'Total Amount',
                  value: currencyFormat.format(widget.booking.totalAmount),
                  iconColor: Colors.green,
                ),
                const SizedBox(height: 12),
                InfoTile(
                  icon: Icons.calendar_today,
                  label: 'Booked On',
                  value: dateFormat.format(widget.booking.createdAt),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditForm(TextTheme textTheme) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edit Booking',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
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
          const SizedBox(height: 32),
          Consumer<BookingProvider>(
            builder: (context, provider, _) {
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: provider.isLoading
                          ? null
                          : () {
                              setState(() {
                                _isEditing = false;
                                _initControllers();
                              });
                            },
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: MainButton(
                      label: 'Save',
                      onPressed: _handleUpdate,
                      isLoading: provider.isLoading,
                      fullWidth: true,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(ColorScheme colorScheme) {
    switch (widget.booking.status) {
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


