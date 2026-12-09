
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'location_screen.dart';

const Color careBlue = Color(0xFF168BC5);
const Color careNavy = Color(0xFF07162C);

// ================= CUSTOMER DATA =================

class CareData {
  static final List<Map<String, String>> bookings = [];
  static final List<Map<String, String>> devices = [];
  static final List<Map<String, String>> addresses = [];
  static final List<Map<String, String>> tickets = [];
  static final List<Map<String, String>> reviews = [];

  static final List<Map<String, String>> planRequests = [];
  static final List<Map<String, String>> giftRequests = [];
  static const storageKey = 'aig_care_local_features_v1';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final lists = <String, List<Map<String, String>>>{
        'bookings': bookings, 'devices': devices, 'addresses': addresses,
        'tickets': tickets, 'reviews': reviews, 'plans': planRequests,
        'gifts': giftRequests,
      };
      for (final entry in lists.entries) {
        final rows = data[entry.key];
        if (rows is List) {
          entry.value
            ..clear()
            ..addAll(rows.whereType<Map>().map((row) =>
                row.map((k, v) => MapEntry(k.toString(), v.toString()))));
        }
      }
      notifications = data['notifications'] != false;
      bookingUpdates = data['bookingUpdates'] != false;
      promotionalOffers = data['promotionalOffers'] == true;
    } catch (_) {
      // Ignore unreadable local data.
    }
  }

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode({
      'bookings': bookings, 'devices': devices, 'addresses': addresses,
      'tickets': tickets, 'reviews': reviews, 'plans': planRequests,
      'gifts': giftRequests, 'notifications': notifications,
      'bookingUpdates': bookingUpdates, 'promotionalOffers': promotionalOffers,
    }));
  }

  static bool notifications = true;
  static bool promotionalOffers = false;
  static bool bookingUpdates = true;
}

// ================= BOOKING FORM =================


class BookingForm extends StatefulWidget {
  final String service;
  final String initialDevice;
  final String bookingMode;
  final String initialAddress;

  const BookingForm({
    super.key,
    required this.service,
    this.initialDevice = 'Laptop',
    this.bookingMode = 'Scheduled',
    this.initialAddress = '',
  });

  @override
  State<BookingForm> createState() => _BookingFormState();
}


class _BookingFormState extends State<BookingForm> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final problemController = TextEditingController();

  late String device;
  late String bookingMode;
  bool get isInstant => bookingMode == 'Instant';

  @override
  void initState() {
    super.initState();
    device = widget.initialDevice;
    bookingMode = widget.bookingMode == 'Instant' ? 'Instant' : 'Scheduled';
    addressController.text = widget.initialAddress;
  }
  String timeSlot = '10:00 AM - 12:00 PM';
  String payment = 'Cash after service';

  DateTime selectedDate = DateTime.now();

  final List<String> slots = [
    '09:00 AM - 10:00 AM',
    '10:00 AM - 12:00 PM',
    '12:00 PM - 02:00 PM',
    '02:00 PM - 04:00 PM',
    '04:00 PM - 06:00 PM',
    '06:00 PM - 08:00 PM',
  ];

  String get dateText =>
      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';

  int get price {
    switch (widget.service) {
      case 'Laptop Servicing':
        return 499;
      case 'Desktop Servicing':
        return 399;
      case 'Technician Visit':
        return 199;
      default:
        return 299;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    problemController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate.isBefore(today) ? today : selectedDate,
      firstDate: today,
      lastDate: DateTime.now().add(
        const Duration(days: 90),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        selectedDate = result;
      });
    }
  }

  Widget field(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool phone = false,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        keyboardType: phone
            ? TextInputType.phone
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (phone &&
              !RegExp(r'^[6-9][0-9]{9}$')
                  .hasMatch(value.trim())) {
            return 'Enter a valid 10 digit mobile number';
          }

          return null;
        },
      ),
    );
  }

  Widget choice(
    String value,
    String selected,
    VoidCallback onTap,
  ) {
    final active = value == selected;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFE6F4FF)
              : Colors.white,
          border: Border.all(
            color: active ? careBlue : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: active ? careBlue : careNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> confirmBooking() async {
    if (!formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (isInstant) {
      selectedDate = today;
    } else if (selectedDate.isBefore(today)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a current or future date")),
      );
      return;
    }
    FocusScope.of(context).unfocus();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Review Booking'),
          content: SingleChildScrollView(child: Text(
            'Service: ${widget.service}\n\n'
            'Device: $device\n\n'
            'Date: $dateText\n\n'
            'Mode: $bookingMode\n\n'
            'Time: ${isInstant ? "As soon as available" : timeSlot}\n\n'
            'Estimated fee: ₹$price\n\n'
            'Payment: $payment\n\n'
            'This is a local demo booking.',
          )),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Edit'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    CareData.bookings.add({
      'id': 'AIG${DateTime.now().millisecondsSinceEpoch}',
      'service': widget.service,
      'bookingMode': bookingMode,
      'device': device,
      'name': nameController.text.trim(),
      'phone': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'problem': problemController.text.trim(),
      'date': dateText,
      'time': isInstant ? 'As soon as available' : timeSlot,
      'price': price.toString(),
      'payment': payment,
      'status': 'Demo Booking',
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const CarePage(title: 'My Bookings'),
      ),
    );
  }

  Widget section(String title, IconData icon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: careBlue),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: const TextStyle(
              fontSize: 17, fontWeight: FontWeight.bold, color: careNavy,
            ))),
          ]),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Future<void> chooseSavedAddress() async {
    final address = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final item in CareData.addresses)
              ListTile(
                leading: const Icon(Icons.location_on_outlined, color: careBlue),
                title: Text(item['label'] ?? ''),
                subtitle: Text(item['address'] ?? ''),
                onTap: () => Navigator.pop(sheetContext, item['address']),
              ),
          ],
        ),
      ),
    );
    if (!mounted || address == null || address.trim().isEmpty) return;
    addressController.text = address.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: careNavy,
        elevation: 0,
        centerTitle: true,
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.shield_outlined, color: careBlue)),
        ],
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: careNavy, borderRadius: BorderRadius.circular(20),
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.home_repair_service, color: careBlue, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.service, style: const TextStyle(
                      color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    const Text('Doorstep technician service', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    Text('Estimated fee: ₹$price', style: const TextStyle(
                      color: Color(0xFF9DDAF5), fontWeight: FontWeight.bold)),
                  ],
                )),
              ]),
            ),
            section('Service address', Icons.location_on_outlined, [
              OutlinedButton.icon(
                icon: const Icon(Icons.my_location),
                label: const Text('Select GPS / Saved Location'),
                onPressed: () async {
                  final address = await Navigator.push<String>(context,
                    MaterialPageRoute(builder: (_) => const LocationScreen()));
                  if (!mounted || address == null || address.trim().isEmpty) return;
                  addressController.text = address.trim();
                },
              ),
              const SizedBox(height: 12),
              field('Complete address', addressController, Icons.location_on_outlined, lines: 3),
              if (CareData.addresses.isNotEmpty)
                OutlinedButton(onPressed: chooseSavedAddress, child: const Text('Use Saved Address')),
            ]),
            section('When do you need service?', Icons.calendar_month, [
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final mode in ['Instant', 'Scheduled'])
                  choice(mode, bookingMode, () => setState(() => bookingMode = mode)),
              ]),
              const SizedBox(height: 12),
              if (isInstant)
                const Text('Request the next available technician. Availability subject to confirmation.')
              else ...[
                OutlinedButton.icon(onPressed: selectDate,
                  icon: const Icon(Icons.calendar_month), label: Text(dateText)),
                const SizedBox(height: 12),
                const Text('Preferred time slot', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final slot in slots)
                    choice(slot, timeSlot, () => setState(() => timeSlot = slot)),
                ]),
              ],
            ]),
            section('Device & problem', Icons.computer, [
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final item in <String>{'Laptop', 'Desktop', 'CPU', 'All-in-One PC', 'Other', device})
                  choice(item, device, () => setState(() => device = item)),
              ]),
              const SizedBox(height: 16),
              field('Computer problem', problemController, Icons.build_outlined, lines: 3),
            ]),
            section('Contact details', Icons.person_outline, [
              field('Full name', nameController, Icons.person_outline),
              field('Mobile number', phoneController, Icons.phone_outlined, phone: true),
            ]),
            section('Payment method', Icons.payments_outlined, [
              choice('Cash after service', payment, () => setState(() => payment = 'Cash after service')),
              const SizedBox(height: 12),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: false,
                leading: Icon(Icons.qr_code),
                title: Text('UPI / Card'),
                subtitle: Text('Online payments not connected yet'),
              ),
            ]),
            section('Bill summary', Icons.receipt_long_outlined, [
              Row(children: [
                const Expanded(child: Text('Estimated service fee')),
                Text('₹$price'),
              ]),
              const SizedBox(height: 12),
              const Divider(),
              Row(children: [
                const Expanded(child: Text('Estimated total', style: TextStyle(fontWeight: FontWeight.bold))),
                Text('₹$price', style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: careBlue)),
              ]),
              const SizedBox(height: 12),
              const Text('Final repair and parts charges depend on diagnosis and customer approval.',
                style: TextStyle(color: Colors.grey)),
            ]),
            const Text('Demo checkout • No technician is dispatched or payment collected.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estimated total', style: TextStyle(fontSize: 12)),
                  Text('₹$price', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: careNavy)),
                ]),
              const SizedBox(width: 16),
              Expanded(child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: careBlue, foregroundColor: Colors.white,
                  minimumSize: const Size(0, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: confirmBooking,
                child: const Text('Confirm Demo Booking', textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold)),
              )),
            ]),
          ),
        ),
      ),
    );
  }
}

// ================= CUSTOMER FEATURE PAGES =================

class CarePage extends StatefulWidget {
  final String title;

  const CarePage({
    super.key,
    required this.title,
  });

  @override
  State<CarePage> createState() => _CarePageState();
}

class _CarePageState extends State<CarePage> {
  void updateLocal(VoidCallback change) {
    setState(change);
    CareData.save().catchError((Object error) {
      if (mounted) message('Unable to save local changes');
    });
  }
  void enquire(String text) {
    openLink('https://wa.me/918511693405?text=${Uri.encodeComponent(text)}');
  }

  String bookingFilter = 'Upcoming';
  int rating = 5;

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> openLink(String url) async {
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (!opened) {
        message('Unable to open link');
      }
    } catch (_) {
      if (mounted) {
        message('Unable to open link');
      }
    }
  }

  Widget actionButton(
    String title,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: careBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(
            double.infinity,
            50,
          ),
        ),
        onPressed: onTap,
        child: Text(title),
      ),
    );
  }

  Widget emptyState(
    IconData icon,
    String title,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 50,
        horizontal: 15,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 75,
            color: careBlue,
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: careNavy,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget menuCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF5FF),
          child: Icon(icon, color: careBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Future<void> inputDialog({
    required String title,
    required List<String> labels,
    required void Function(List<String>) onSave,
    List<String> initialValues = const [],
  }) async {
    final values = List<String>.generate(
      labels.length,
      (i) => i < initialValues.length ? initialValues[i].trim() : '',
    );

    final key = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Form(
              key: key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < labels.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: TextFormField(
                        initialValue: values[i],
                        onChanged: (value) {
                          values[i] = value.trim();
                        },
                        decoration: InputDecoration(
                          labelText: labels[i],
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Required';
                          }

                          return null;
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (key.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted || result != true) return;

    updateLocal(() {
      onSave(values);
    });
  }

  // ================= MY BOOKINGS =================

  Widget buildBookings() {
    final bookings = CareData.bookings.where((item) {
      if (bookingFilter == 'Cancelled') {
        return item['status'] == 'Cancelled';
      }

      if (bookingFilter == 'Completed') {
        return item['status'] == 'Completed';
      }

      return item['status'] != 'Cancelled' &&
          item['status'] != 'Completed';
    }).toList();

    return Column(
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final filter in [
              'Upcoming',
              'Completed',
              'Cancelled',
            ])
              ChoiceChip(
                label: Text(filter),
                selected: bookingFilter == filter,
                onSelected: (_) {
                  updateLocal(() {
                    bookingFilter = filter;
                  });
                },
              ),
          ],
        ),

        const SizedBox(height: 20),

        if (bookings.isEmpty)
          emptyState(
            Icons.calendar_month_outlined,
            'No $bookingFilter Bookings',
            'Your service bookings will appear here.',
          ),

        for (final booking in bookings.reversed)
          Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking['service'] ?? '',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: careNavy,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text('Booking ID: ${booking['id']}'),
                  Text('Device: ${booking['device']}'),
                  Text('Mode: ${booking['bookingMode'] ?? 'Scheduled'}'),
                  Text('Date: ${booking['date']}'),
                  Text('Time: ${booking['time']}'),
                  Text('Address: ${booking['address']}'),

                  const SizedBox(height: 12),

                  Text(
                    'Status: ${booking['status']}',
                    style: const TextStyle(
                      color: careBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Estimated fee: ₹${booking['price']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  if (booking['status'] != 'Cancelled' &&
                      booking['status'] != 'Completed') ...[
                    const Divider(),

                    OutlinedButton.icon(
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 90),
                          ),
                        );

                        if (!mounted || date == null) return;

                        updateLocal(() {
                          booking['date'] =
                              '${date.day}/${date.month}/${date.year}';
                        });

                        message('Demo booking rescheduled');
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: const Text('Reschedule'),
                    ),

                    TextButton(
                      onPressed: () async {
                        final confirmed =
                            await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              title: const Text(
                                'Cancel Booking?',
                              ),
                              content: const Text(
                                'Do you want to cancel this booking?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      dialogContext,
                                      false,
                                    );
                                  },
                                  child: const Text('No'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      dialogContext,
                                      true,
                                    );
                                  },
                                  child: const Text('Yes'),
                                ),
                              ],
                            );
                          },
                        );

                        if (!mounted ||
                            confirmed != true) {
                          return;
                        }

                        updateLocal(() {
                          booking['status'] = 'Cancelled';
                        });

                        message('Booking cancelled');
                      },
                      child: const Text(
                        'Cancel Booking',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),

                    const Text(
                      'Live technician tracking requires backend connection.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ================= MY DEVICES =================

  Widget buildDevices() {
    return Column(
      children: [
        if (CareData.devices.isEmpty)
          emptyState(
            Icons.devices,
            'No Devices Added',
            'Save your laptop or desktop details for easy booking.',
          ),

        for (final device in CareData.devices)
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.computer,
                color: careBlue,
              ),
              title: Text(device['name'] ?? ''),
              subtitle: Text(
                '${device['brand']} • ${device['model']}',
              ),
              onTap: () => inputDialog(
                title: 'Edit device',
                labels: ['Device type', 'Brand', 'Model'],
                initialValues: [device['name'] ?? '', device['brand'] ?? '', device['model'] ?? ''],
                onSave: (values) { device['name'] = values[0]; device['brand'] = values[1]; device['model'] = values[2]; },
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                onPressed: () {
                  updateLocal(() {
                    CareData.devices.remove(device);
                  });
                },
              ),
            ),
          ),

        const SizedBox(height: 20),

        actionButton('Add New Device', () {
          inputDialog(
            title: 'Add Device',
            labels: [
              'Device type',
              'Brand',
              'Model',
            ],
            onSave: (values) {
              CareData.devices.add({
                'name': values[0],
                'brand': values[1],
                'model': values[2],
              });
            },
          );
        }),
      ],
    );
  }

  // ================= MANAGE ADDRESSES =================

  Widget buildAddresses() {
    return Column(
      children: [
        if (CareData.addresses.isEmpty)
          emptyState(
            Icons.location_on_outlined,
            'No Saved Addresses',
            'Add your home or office service address.',
          ),

        for (final address in CareData.addresses)
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.location_on,
                color: careBlue,
              ),
              title: Text(address['label'] ?? ''),
              subtitle: Text(address['address'] ?? ''),
              onTap: () => inputDialog(
                title: 'Edit address',
                labels: ['Label', 'Complete address'],
                initialValues: [address['label'] ?? '', address['address'] ?? ''],
                onSave: (values) { address['label'] = values[0]; address['address'] = values[1]; },
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                onPressed: () {
                  updateLocal(() {
                    CareData.addresses.remove(address);
                  });
                },
              ),
            ),
          ),

        const SizedBox(height: 20),

        actionButton('Add New Address', () {
          inputDialog(
            title: 'Add Address',
            labels: [
              'Home / Office / Other',
              'Complete address',
              'Pincode',
            ],
            onSave: (values) {
              CareData.addresses.add({
                'label': values[0],
                'address': '${values[1]}, ${values[2]}',
              });
            },
          );
        }),
      ],
    );
  }

  // ================= CUSTOMER SUPPORT =================

  Widget buildSupport() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5FF),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.support_agent,
                size: 65,
                color: careBlue,
              ),
              SizedBox(height: 12),
              Text(
                'How can we help you?',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: careNavy,
                ),
              ),
              SizedBox(height: 8),
              Text('AIG CARE Customer Support'),
            ],
          ),
        ),

        const SizedBox(height: 22),

        menuCard(
          Icons.chat_outlined,
          'WhatsApp Support',
          'Chat with AIG CARE',
          () {
            openLink(
              'https://wa.me/918511693405',
            );
          },
        ),

        menuCard(
          Icons.phone_outlined,
          'Call Customer Care',
          '+91 85116 93405',
          () {
            openLink('tel:+918511693405');
          },
        ),

        menuCard(
          Icons.confirmation_number_outlined,
          'Raise Support Ticket',
          'Describe your issue',
          () {
            inputDialog(
              title: 'Create Ticket Draft',
              labels: [
                'Subject',
                'Describe your issue',
              ],
              onSave: (values) {
                CareData.tickets.add({
                  'subject': values[0],
                  'issue': values[1],
                  'status': 'Draft - Not Submitted',
                });
              },
            );
          },
        ),

        const SizedBox(height: 15),

        const Text(
          'Frequently Asked Questions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: careNavy,
          ),
        ),

        const ExpansionTile(
          title: Text('How do I book a service?'),
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Select a service, enter your address and choose a suitable date and time.',
              ),
            ),
          ],
        ),

        const ExpansionTile(
          title: Text('How much does repair cost?'),
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'The final repair cost depends on diagnosis, labour and replacement parts.',
              ),
            ),
          ],
        ),

        const ExpansionTile(
          title: Text('Can I cancel my booking?'),
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'You can cancel your demo booking from My Bookings.',
              ),
            ),
          ],
        ),

        const ExpansionTile(
          title: Text('Is there a service warranty?'),
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Contact AIG CARE to confirm warranty eligibility and applicable terms.',
              ),
            ),
          ],
        ),

        if (CareData.tickets.isNotEmpty) ...[
          const SizedBox(height: 20),

          const Text(
            'Your Support Ticket Drafts',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          for (final ticket in CareData.tickets)
            Card(
              child: ListTile(
                title: Text(ticket['subject'] ?? ''),
                onTap: () => enquire('Support: ${ticket['subject']} - ${ticket['issue']}'),
                trailing: const Icon(Icons.chat_outlined),
                subtitle: Text(
                  '${ticket['issue']}\n${ticket['status']}',
                ),
              ),
            ),
        ],
      ],
    );
  }

  // ================= WALLET =================

  Widget buildWallet() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: careNavy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 35,
              ),
              SizedBox(height: 20),
              Text(
                'Wallet balance',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 8),
              Text(
                'Unavailable',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        emptyState(
          Icons.receipt_long_outlined,
          'No Transactions',
          'Contact support for payment or refund enquiries.',
        ),
      ],
    );
  }

  // ================= MEMBERSHIP =================

  Widget buildMembership() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: careNavy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.workspace_premium,
                color: Color(0xFFFFD780),
                size: 65,
              ),
              SizedBox(height: 15),
              Text(
                'AIG CARE PLUS',
                style: TextStyle(
                  color: Color(0xFFFFD780),
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Premium Computer Care',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 15),
              Text(
                'Proposed membership',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        for (final benefit in [
          'Priority service booking',
          'Computer health check',
          'Exclusive service offers',
          'Priority customer support',
          'Regular maintenance assistance',
        ])
          ListTile(
            leading: const Icon(
              Icons.check_circle,
              color: careBlue,
            ),
            title: Text(benefit),
          ),

        const SizedBox(height: 20),

        actionButton('Enquire About Membership', () {
          openLink(
            'https://wa.me/918511693405?text=I%20want%20to%20know%20about%20AIG%20CARE%20Plus',
          );
        }),
      ],
    );
  }

  // ================= MY PLANS =================

  Widget buildPlans() {
    return Column(children: [
      const Text('Maintenance plan enquiries', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const Text('Choose a maintenance option and request a quote. No subscription or payment is created here.'),
      const SizedBox(height: 16),
      for (final plan in ['Home PC maintenance', 'Laptop preventive care', 'Office computer maintenance'])
        menuCard(Icons.computer, plan, 'Request a custom quote', () {
          inputDialog(title: plan, labels: ['Device / quantity', 'Maintenance requirements'],
            onSave: (values) => CareData.planRequests.add({
              'plan': plan, 'device': values[0], 'details': values[1],
            }));
        }),
      for (final request in CareData.planRequests)
        Card(child: ListTile(
          title: Text(request['plan'] ?? ''),
          subtitle: Text('${request['device']} • ${request['details']}\nLocal enquiry draft'),
          onTap: () => enquire('Maintenance enquiry: ${request['plan']} - ${request['device']} - ${request['details']}'),
          trailing: IconButton(icon: const Icon(Icons.delete_outline),
            onPressed: () => updateLocal(() { CareData.planRequests.remove(request); })),
        )),
      actionButton('Explore Membership', () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => const CarePage(title: 'Passes & Membership')))),
    ]);
  }

  // ================= GIFT CARDS =================

  Widget buildGiftCards() {
    return Column(children: [
      emptyState(Icons.card_giftcard, 'Gift computer care',
        'Prepare a gift enquiry and send it to AIG CARE for availability and pricing. No gift card is issued here.'),
      actionButton('Create Gift Enquiry', () => inputDialog(
        title: 'Gift enquiry', labels: ['Recipient name', 'Preferred service', 'Message'],
        onSave: (values) => CareData.giftRequests.add({
          'recipient': values[0], 'service': values[1], 'message': values[2],
        }))),
      for (final gift in CareData.giftRequests)
        Card(child: ListTile(
          title: Text(gift['recipient'] ?? ''),
          subtitle: Text('${gift['service']} • Enquiry draft'),
          onTap: () => enquire('Gift enquiry: ${gift['recipient']} - ${gift['service']} - ${gift['message']}'),
          trailing: IconButton(icon: const Icon(Icons.delete_outline),
            onPressed: () => updateLocal(() { CareData.giftRequests.remove(gift); })),
        )),
    ]);
  }

  // ================= PAYMENT METHODS =================

  Widget buildPayments() {
    return Column(
      children: [
        const Card(
          child: ListTile(
            leading: Icon(
              Icons.payments_outlined,
              color: careBlue,
            ),
            title: Text('Cash after service'),
            subtitle: Text('Available for demo bookings'),
            trailing: Icon(
              Icons.check_circle,
              color: Colors.green,
            ),
          ),
        ),

        menuCard(
          Icons.qr_code,
          'UPI Payment',
          'Ask support about availability',
          () {
            enquire('I want to ask about UPI payment options.');
          },
        ),

        menuCard(
          Icons.credit_card,
          'Debit / Credit Card',
          'Ask support about availability',
          () {
            enquire('I want to ask about card payment options.');
          },
        ),

        menuCard(
          Icons.account_balance_wallet_outlined,
          'AIG CARE Wallet',
          'View wallet balance',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const CarePage(title: 'Wallet'),
              ),
            );
          },
        ),
      ],
    );
  }

  // ================= MY RATING =================

  Widget buildRatings() {
    return Column(
      children: [
        const Text(
          'Rate Your Experience',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: careNavy,
          ),
        ),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 1; i <= 5; i++)
              IconButton(
                onPressed: () {
                  updateLocal(() {
                    rating = i;
                  });
                },
                icon: Icon(
                  i <= rating
                      ? Icons.star
                      : Icons.star_border,
                  color: Colors.amber,
                  size: 30,
                ),
              ),
          ],
        ),

        const SizedBox(height: 20),

        actionButton('Write Review', () {
          inputDialog(
            title: 'Write Review Draft',
            labels: ['Your feedback'],
            onSave: (values) {
              CareData.reviews.add({
                'rating': rating.toString(),
                'review': values[0],
              });
            },
          );
        }),

        const SizedBox(height: 20),

        for (final review in CareData.reviews)
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.star,
                color: Colors.amber,
              ),
              title: Text(
                '${review['rating']} / 5 Stars',
              ),
              subtitle: Text(
                '${review['review']}\nDraft - Not Published',
              ),
            ),
          ),
      ],
    );
  }

  // ================= SETTINGS =================

  Widget buildSettings() {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Notifications'),
          subtitle: const Text('Notification preference'),
          value: CareData.notifications,
          onChanged: (value) {
            updateLocal(() {
              CareData.notifications = value;
            });
          },
        ),

        const Divider(),

        SwitchListTile(
          title: const Text('Booking Updates'),
          subtitle: const Text('Service status preference'),
          value: CareData.bookingUpdates,
          onChanged: (value) {
            updateLocal(() {
              CareData.bookingUpdates = value;
            });
          },
        ),

        const Divider(),

        SwitchListTile(
          title: const Text('Promotional Offers'),
          subtitle: const Text('Offers and discounts preference'),
          value: CareData.promotionalOffers,
          onChanged: (value) {
            updateLocal(() {
              CareData.promotionalOffers = value;
            });
          },
        ),

        const Divider(),

        const ListTile(
          leading: Icon(Icons.language),
          title: Text('Language'),
          subtitle: Text('English'),
        ),

        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('App Version'),
          subtitle: Text('1.0.0'),
        ),
      ],
    );
  }

  // ================= REFER AND EARN =================

  Widget buildReferral() {
    return Column(
      children: [
        const Icon(
          Icons.card_giftcard,
          size: 85,
          color: careBlue,
        ),

        const SizedBox(height: 20),

        const Text(
          'Refer & Earn',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: careNavy,
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Invite your friends to discover AIG CARE.',
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 25),

        actionButton('Invite via WhatsApp', () {
          openLink(
            'https://wa.me/?text=Discover%20AIG%20CARE%20for%20doorstep%20computer%20repair%20services.',
          );
        }),

        const SizedBox(height: 20),

        const Text(
          'Share AIG CARE with friends. No reward is promised for invitations.',
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  // ================= PAGE ROUTING =================

  Widget buildPageContent() {
    switch (widget.title.toLowerCase().trim()) {
      case 'my bookings':
      case 'bookings':
        return buildBookings();

      case 'my devices':
        return buildDevices();

      case 'manage addresses':
      case 'addresses':
        return buildAddresses();

      case 'customer support':
      case 'help & support':
      case 'support':
        return buildSupport();

      case 'wallet':
      case 'my wallet':
        return buildWallet();

      case 'passes & membership':
      case 'passes & memberships':
      case 'membership':
      case 'aig care plus':
        return buildMembership();

      case 'my plans':
        return buildPlans();

      case 'gift cards':
      case 'gift card':
        return buildGiftCards();

      case 'manage payment methods':
      case 'payment methods':
        return buildPayments();

      case 'my rating':
      case 'my ratings':
        return buildRatings();

      case 'settings':
        return buildSettings();

      case 'refer & earn':
      case 'refer and earn':
        return buildReferral();

      default:
        return emptyState(
          Icons.info_outline,
          widget.title,
          'Contact AIG CARE for more information.',
        );
    }
  }

  // ================= MAIN PAGE DESIGN =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: careNavy,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          buildPageContent(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
