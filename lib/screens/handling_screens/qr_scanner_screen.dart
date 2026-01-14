import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../services/firebase_service.dart';
import '../../helpers/consts.dart';

/// QR Scanner screen for admin to validate tickets at events
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;
  String? _lastScannedCode;
  Map<String, dynamic>? _scannedBooking;
  String? _errorMessage;
  bool _isValid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _processQrCode(String code) async {
    if (_isProcessing || code == _lastScannedCode) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
      _scannedBooking = null;
      _isValid = false;
    });

    _lastScannedCode = code;

    try {
      // Parse QR code: TICKET:{bookingId}|EVENT:{eventId}|SEAT:{seatNumber}
      final parts = code.split('|');
      if (parts.length < 3) {
        throw Exception('Invalid QR code format');
      }

      final ticketPart = parts[0].split(':');
      if (ticketPart.length < 2 || ticketPart[0] != 'TICKET') {
        throw Exception('Invalid ticket format');
      }

      final bookingId = ticketPart[1];

      // Fetch booking from Firestore
      final bookingDoc = await FirebaseService.bookingDoc(bookingId).get();

      if (!bookingDoc.exists) {
        throw Exception('Booking not found');
      }

      final bookingData = bookingDoc.data()!;

      // Check if booking is confirmed
      final status = bookingData['status'] ?? '';
      final isConfirmed = status == BookingStatus.confirmed;

      setState(() {
        _scannedBooking = {'id': bookingId, ...bookingData};
        _isValid = isConfirmed;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isProcessing = false;
      });
    }
  }

  void _resetScanner() {
    setState(() {
      _lastScannedCode = null;
      _scannedBooking = null;
      _errorMessage = null;
      _isValid = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Ticket'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_android),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Scanner area
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    for (final barcode in barcodes) {
                      if (barcode.rawValue != null) {
                        _processQrCode(barcode.rawValue!);
                        break;
                      }
                    }
                  },
                ),
                // Scan frame overlay
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _isProcessing
                            ? Colors.orange
                            : (_scannedBooking != null
                                  ? (_isValid ? Colors.green : Colors.red)
                                  : Colors.white),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                if (_isProcessing)
                  const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
              ],
            ),
          ),
          // Result area
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: _buildResultContent(colorScheme, textTheme),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultContent(ColorScheme colorScheme, TextTheme textTheme) {
    if (_errorMessage != null) {
      return _buildErrorResult(colorScheme, textTheme);
    }

    if (_scannedBooking != null) {
      return _buildBookingResult(colorScheme, textTheme);
    }

    return _buildScanPrompt(colorScheme, textTheme);
  }

  Widget _buildScanPrompt(ColorScheme colorScheme, TextTheme textTheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.qr_code_scanner, size: 48, color: colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          'Point camera at ticket QR code',
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildErrorResult(ColorScheme colorScheme, TextTheme textTheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline, size: 48, color: colorScheme.error),
        const SizedBox(height: 16),
        Text(
          _errorMessage!,
          style: textTheme.titleMedium?.copyWith(color: colorScheme.error),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _resetScanner,
          icon: const Icon(Icons.refresh),
          label: const Text('Scan Again'),
        ),
      ],
    );
  }

  Widget _buildBookingResult(ColorScheme colorScheme, TextTheme textTheme) {
    final booking = _scannedBooking!;
    final status = booking['status'] ?? 'unknown';

    return SingleChildScrollView(
      child: Column(
        children: [
          // Status indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: _isValid ? Colors.green : colorScheme.error,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isValid ? Icons.check_circle : Icons.cancel,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  _isValid
                      ? 'VALID TICKET'
                      : 'INVALID: ${status.toUpperCase()}',
                  style: textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Booking details
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(
                    Icons.event,
                    'Event',
                    booking['eventName'] ?? 'Unknown',
                  ),
                  _buildDetailRow(
                    Icons.person,
                    'Attendee',
                    booking['attendeeName'] ?? 'Unknown',
                  ),
                  _buildDetailRow(
                    Icons.event_seat,
                    'Seat',
                    '${booking['seatNumber']}',
                  ),
                  _buildDetailRow(
                    Icons.confirmation_number,
                    'Tickets',
                    '${booking['ticketCount']}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _resetScanner,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan Next Ticket'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
