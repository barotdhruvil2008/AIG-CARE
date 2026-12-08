
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

const Color careBlue = Color(0xFF168BC5);
const Color careNavy = Color(0xFF07162C);

// ================= CUSTOMER DATA =================

class CareData {
  static final List<Map<String, String>> bookings = [];
  static final List<Map<String, String>> devices = [];
  static final List<Map<String, String>> addresses = [];
  static final List<Map<String, String>> tickets = [];
  static final List<Map<String, String>> reviews = [];

  static bool notifications = true;
  static bool promotionalOffers = false;
  static bool bookingUpdates = true;
}

// ================= BOOKING FORM =================

class BookingForm extends StatefulWidget {
  final String service;

  const BookingForm({
    super.key,
    required this.service,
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

  String device = 'Laptop';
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
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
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

  Widget heading(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 12,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: careNavy,
        ),
      ),
    );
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

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Review Booking'),
          content: Text(
            'Service: ${widget.service}\n\n'
            'Device: $device\n\n'
            'Date: $dateText\n\n'
            'Time: $timeSlot\n\n'
            'Estimated fee: ₹$price\n\n'
            'Payment: $payment\n\n'
            'This is a local demo booking.',
          ),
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
      'device': device,
      'name': nameController.text.trim(),
      'phone': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'problem': problemController.text.trim(),
      'date': dateText,
      'time': timeSlot,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Book a Service'),
        backgroundColor: Colors.white,
      ),

      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [

            // SERVICE DETAILS

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.home_repair_service,
                    color: careBlue,
                    size: 55,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.service,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: careNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Estimated service fee: ₹$price',
                    style: const TextStyle(
                      fontSize: 16,
                      color: careBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Final repair charges depend on diagnosis.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            heading('Select your device'),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final item in [
                  'Laptop',
                  'Desktop',
                  'CPU',
                  'Other',
                ])
                  choice(
                    item,
                    device,
                    () {
                      setState(() {
                        device = item;
                      });
                    },
                  ),
              ],
            ),

            heading('Describe your problem'),

            field(
              'Computer problem',
              problemController,
              Icons.build_outlined,
              lines: 3,
            ),

            heading('Contact details'),

            field(
              'Full name',
              nameController,
              Icons.person_outline,
            ),

            field(
              'Mobile number',
              phoneController,
              Icons.phone_outlined,
              phone: true,
            ),

            heading('Service address'),

            field(
              'Complete address',
              addressController,
              Icons.location_on_outlined,
              lines: 3,
            ),

            if (CareData.addresses.isNotEmpty)
              OutlinedButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (sheetContext) {
                      return SafeArea(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            for (final address
                                in CareData.addresses)
                              ListTile(
                                leading: const Icon(
                                  Icons.location_on_outlined,
                                ),
                                title: Text(
                                  address['label'] ?? '',
                                ),
                                subtitle: Text(
                                  address['address'] ?? '',
                                ),
                                onTap: () {
                                  addressController.text =
                                      address['address'] ?? '';

                                  Navigator.pop(sheetContext);
                                },
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
                child: const Text('Use Saved Address'),
              ),

            heading('Select service date'),

            OutlinedButton.icon(
              onPressed: selectDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(dateText),
            ),

            heading('Select time slot'),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final slot in slots)
                  choice(
                    slot,
                    timeSlot,
                    () {
                      setState(() {
                        timeSlot = slot;
                      });
                    },
                  ),
              ],
            ),

            heading('Payment method'),

            choice(
              'Cash after service',
              payment,
              () {
                setState(() {
                  payment = 'Cash after service';
                });
              },
            ),

            const SizedBox(height: 10),

            const Text(
              'Online payments are not connected yet.',
              style: TextStyle(color: Colors.grey),
            ),

            heading('Price summary'),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Estimated service fee'),
              trailing: Text('₹$price'),
            ),

            const Divider(),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Estimated Total',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: Text(
                '₹$price',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: careBlue,
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: careBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size(
                double.infinity,
                54,
              ),
            ),
            onPressed: confirmBooking,
            child: const Text(
              'Confirm Demo Booking',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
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
  }) async {
    final values = List<String>.filled(
      labels.length,
      '',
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

    setState(() {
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
                  setState(() {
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

                        setState(() {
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

                        setState(() {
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
              trailing: IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                onPressed: () {
                  setState(() {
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
              trailing: IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                onPressed: () {
                  setState(() {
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
                'Available Balance',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 8),
              Text(
                '₹0.00',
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
          'Wallet payments and rewards are not activated yet.',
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
    return Column(
      children: [
        emptyState(
          Icons.assignment_outlined,
          'No Active Plans',
          'Explore computer maintenance plans for your devices.',
        ),

        actionButton('Explore Maintenance Plans', () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CarePage(
                title: 'Passes & Membership',
              ),
            ),
          );
        }),
      ],
    );
  }

  // ================= GIFT CARDS =================

  Widget buildGiftCards() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                careNavy,
                careBlue,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.card_giftcard,
                size: 60,
                color: Colors.white,
              ),
              SizedBox(height: 15),
              Text(
                'AIG CARE GIFT CARD',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Gift professional computer care',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        actionButton('Enquire About Gift Cards', () {
          openLink(
            'https://wa.me/918511693405?text=I%20want%20to%20know%20about%20gift%20cards',
          );
        }),

        const SizedBox(height: 15),

        const Text(
          'Gift card purchase and redemption are not activated yet.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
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
          'Not activated',
          () {
            message('UPI gateway is not connected yet');
          },
        ),

        menuCard(
          Icons.credit_card,
          'Debit / Credit Card',
          'Not activated',
          () {
            message('Payment gateway is not connected yet');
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
                  setState(() {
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
            setState(() {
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
            setState(() {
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
            setState(() {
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
          'Referral rewards are not activated yet.',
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
