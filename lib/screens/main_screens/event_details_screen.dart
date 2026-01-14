import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../helpers/functions_helper.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/clickables/main_button.dart';
import '../../widgets/inputs/text_field_widget.dart';
import '../../widgets/statics/info_tile.dart';
import '../../widgets/statics/ticket_stepper.dart';

/// Event details screen with booking functionality
class EventDetailsScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailsScreen({super.key, required this.event});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _attendeeNameController = TextEditingController();
  final _phoneController = TextEditingController();
  int _ticketCount = 1;

  double get _totalAmount => widget.event.price * _ticketCount;

  @override
  void dispose() {
    _attendeeNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleBooking() async {
    if (!_formKey.currentState!.validate()) return;

    // Check if event is sold out before booking
    if (widget.event.isSoldOut) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sorry, this event is sold out!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (widget.event.availableSeats < _ticketCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Only ${widget.event.availableSeats} seats available!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final bookingProvider = context.read<BookingProvider>();

    final success = await bookingProvider.createBooking(
      eventId: widget.event.id,
      eventName: widget.event.name,
      userId: authProvider.currentUser!.id,
      attendeeName: _attendeeNameController.text.trim(),
      phone: _phoneController.text.trim(),
      ticketCount: _ticketCount,
      totalAmount: _totalAmount,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking confirmed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.errorMessage ?? 'Booking failed'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dateFormat = DateFormat('EEEE, MMMM dd, yyyy');
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero image
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primaryContainer,
                      colorScheme.secondaryContainer,
                    ],
                  ),
                ),
                child: widget.event.posterPathOrUrl != null
                    ? Image.network(
                        widget.event.posterPathOrUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Center(
                          child: Icon(
                            Icons.event,
                            size: 64,
                            color: colorScheme.onPrimaryContainer.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: Icon(
                          Icons.event,
                          size: 64,
                          color: colorScheme.onPrimaryContainer.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
              ),
            ),
          ),
          // Event details
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      widget.event.category,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Event name
                  Text(
                    widget.event.name,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Event info tiles
                  InfoTile(
                    icon: Icons.calendar_today,
                    label: 'Date',
                    value: dateFormat.format(widget.event.date),
                  ),
                  const SizedBox(height: 12),
                  InfoTile(
                    icon: Icons.access_time,
                    label: 'Time',
                    value: widget.event.time,
                  ),
                  const SizedBox(height: 12),
                  InfoTile(
                    icon: Icons.location_on,
                    label: 'Location',
                    value: widget.event.location,
                  ),
                  const SizedBox(height: 12),
                  InfoTile(
                    icon: Icons.attach_money,
                    label: 'Price per ticket',
                    value: currencyFormat.format(widget.event.price),
                    iconColor: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  // Available seats info
                  InfoTile(
                    icon: Icons.event_seat,
                    label: 'Available Seats',
                    value: widget.event.isSoldOut
                        ? 'SOLD OUT'
                        : '${widget.event.availableSeats} / ${widget.event.totalSeats}',
                    iconColor: widget.event.isSoldOut
                        ? Colors.red
                        : Colors.blue,
                  ),
                  const SizedBox(height: 20),
                  // Description
                  Text(
                    'About Event',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.event.details,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                  // Booking form
                  Text(
                    'Book Tickets',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFieldWidget(
                          controller: _attendeeNameController,
                          label: 'Attendee Name',
                          hint: 'Enter full name',
                          prefixIcon: const Icon(Icons.person_outline),
                          textInputAction: TextInputAction.next,
                          validator: (value) => FunctionsHelper.validateRequired(
                            value,
                            'Attendee name',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFieldWidget(
                          controller: _phoneController,
                          label: 'Phone Number',
                          hint: 'Enter phone number',
                          keyboardType: TextInputType.phone,
                          prefixIcon: const Icon(Icons.phone_outlined),
                          textInputAction: TextInputAction.done,
                          validator: FunctionsHelper.validatePhone,
                        ),
                        const SizedBox(height: 16),
                        // Ticket count stepper
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Number of tickets',
                              style: textTheme.bodyLarge,
                            ),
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
                        const SizedBox(height: 16),
                        // Total amount
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                                currencyFormat.format(_totalAmount),
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Book button
                        Consumer<BookingProvider>(
                          builder: (context, provider, _) {
                            return MainButton(
                              label: 'Book Now',
                              onPressed: _handleBooking,
                              isLoading: provider.isLoading,
                              icon: Icons.confirmation_number,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


