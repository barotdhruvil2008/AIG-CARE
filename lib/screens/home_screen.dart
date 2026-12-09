
import 'package:material_ui/material_ui.dart';
import 'profile_screen.dart';
import 'customer_features.dart';
import 'location_screen.dart';
import '../services/location_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color blue = Color(0xFF168FC5);
  static const Color navy = Color(0xFF101C33);
  static const Color lightBlue = Color(0xFFEDF7FC);
  static const Color lightGrey = Color(0xFFF4F6F8);
  static const Color borderColor = Color(0xFFE5E9EF);

  int selectedIndex = 0;
  int selectedDevice = 0;
  int selectedMode = 0;
  int bookingRevision = 0;

  String location = '';
  String searchQuery = '';

  bool loadingLocation = true;

  final TextEditingController searchController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  final GlobalKey deviceSectionKey = GlobalKey();

  final List<String> devices = [
    'Laptop',
    'Desktop',
    'All-in-One PC',
  ];

  final List<IconData> deviceIcons = [
    Icons.laptop_mac,
    Icons.desktop_windows,
    Icons.monitor,
  ];

  // ================= SERVICE CATEGORIES =================

  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Laptop Repair',
      'icon': Icons.laptop_mac,
      'device': 0,
    },
    {
      'name': 'Desktop Repair',
      'icon': Icons.desktop_windows,
      'device': 1,
    },
    {
      'name': 'CPU Repair',
      'icon': Icons.memory,
    },
    {
      'name': 'Software Issues',
      'icon': Icons.window,
    },
    {
      'name': 'PC Upgrade',
      'icon': Icons.settings,
    },
    {
      'name': 'Other Services',
      'icon': Icons.build_outlined,
    },
  ];

  // ================= DEVICE SERVICES =================

  final List<List<Map<String, dynamic>>> deviceServices = [
    [
      {
        'name': 'Laptop Repair',
        'icon': Icons.laptop_mac,
      },
      {
        'name': 'Laptop Servicing',
        'icon': Icons.cleaning_services_outlined,
      },
      {
        'name': 'Software Repair',
        'icon': Icons.window,
      },
      {
        'name': 'PC Upgrade',
        'icon': Icons.memory,
      },
      {
        'name': 'Technician Visit',
        'icon': Icons.engineering_outlined,
      },
      {
        'name': 'Other Services',
        'icon': Icons.build_outlined,
      },
    ],
    [
      {
        'name': 'Desktop Repair',
        'icon': Icons.desktop_windows,
      },
      {
        'name': 'Desktop Servicing',
        'icon': Icons.cleaning_services_outlined,
      },
      {
        'name': 'CPU Repair',
        'icon': Icons.memory,
      },
      {
        'name': 'Software Repair',
        'icon': Icons.window,
      },
      {
        'name': 'PC Upgrade',
        'icon': Icons.settings,
      },
      {
        'name': 'Technician Visit',
        'icon': Icons.engineering_outlined,
      },
    ],
    [
      {
        'name': 'All-in-One PC Repair',
        'icon': Icons.monitor,
      },
      {
        'name': 'Software Repair',
        'icon': Icons.window,
      },
      {
        'name': 'Technician Visit',
        'icon': Icons.engineering_outlined,
      },
      {
        'name': 'Other Services',
        'icon': Icons.build_outlined,
      },
    ],
  ];

  // ================= POPULAR SERVICES =================

  final List<Map<String, dynamic>> popularServices = [
    {
      'name': 'Laptop Servicing',
      'price': 499,
      'icon': Icons.laptop_mac,
    },
    {
      'name': 'Desktop Servicing',
      'price': 399,
      'icon': Icons.desktop_windows,
    },
    {
      'name': 'Technician Visit',
      'price': 199,
      'icon': Icons.engineering_outlined,
    },
    {
      'name': 'Software Repair',
      'price': 299,
      'icon': Icons.settings_outlined,
    },
  ];

  // ================= INITIALIZATION =================

  @override
  void initState() {
    super.initState();
    loadSavedLocation();
  }

  @override
  void dispose() {
    searchController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  // ================= LOAD SAVED LOCATION =================

  Future<void> loadSavedLocation() async {
    try {
      final address =
          await LocationService.getSavedLocation();

      if (!mounted) return;

      setState(() {
        location = address ?? '';
        loadingLocation = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loadingLocation = false;
      });
    }
  }

  // ================= OPEN LOCATION SCREEN =================

  Future<void> openLocationScreen() async {
    FocusScope.of(context).unfocus();

    final address = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const LocationScreen(),
      ),
    );

    if (!mounted) return;

    if (address != null && address.trim().isNotEmpty) {
      setState(() {
        location = address.trim();
        loadingLocation = false;
      });
    }
  }

  // ================= OPEN BOOKING FORM =================

  Future<void> openService(String serviceName) async {
    FocusScope.of(context).unfocus();

    String bookingDevice = devices[selectedDevice];

    final service = serviceName.toLowerCase();

    if (service.contains('laptop')) {
      bookingDevice = 'Laptop';
    } else if (service.contains('all-in-one')) {
      bookingDevice = 'All-in-One PC';
    } else if (service.contains('desktop')) {
      bookingDevice = 'Desktop';
    } else if (service.contains('cpu')) {
      bookingDevice = 'CPU';
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingForm(
          service: serviceName,
          initialDevice: bookingDevice,
          bookingMode: selectedMode == 0
              ? 'Instant'
              : 'Scheduled',
          initialAddress: location,
        ),
      ),
    );

    if (!mounted) return;

    setState(() {
      bookingRevision++;
    });
  }

  // ================= DEVICE SELECTION =================

  void selectDevice(int index) {
    setState(() {
      selectedDevice = index;
    });
  }

  void openDeviceCategory(int index) {
    setState(() {
      selectedDevice = index;
      searchQuery = '';
      searchController.clear();
    });

    FocusScope.of(context).unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final sectionContext =
          deviceSectionKey.currentContext;

      if (sectionContext != null) {
        Scrollable.ensureVisible(
          sectionContext,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          alignment: 0.05,
        );
      }
    });
  }

  // ================= MESSAGE =================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool matchesSearch(String name) {
    return name.toLowerCase().contains(
          searchQuery.trim().toLowerCase(),
        );
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: [
            buildHomePage(),

            CarePage(
              key: ValueKey(
                'bookings_$bookingRevision',
              ),
              title: 'My Bookings',
            ),

            const CarePage(
              title: 'Customer Support',
            ),

            ProfileScreen(
              onBack: () {
                setState(() {
                  selectedIndex = 0;
                });
              },
            ),
          ],
        ),
      ),

      bottomNavigationBar: buildBottomNavigation(),
    );
  }

  // ================= HOME PAGE =================

  Widget buildHomePage() {
    return Column(
      children: [
        buildHeader(),

        buildSearchBar(),

        const SizedBox(height: 12),

        Expanded(
          child: SingleChildScrollView(
            controller: scrollController,

            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 850,
                ),

                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16, 4, 16, 24,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      if (searchQuery.trim().isNotEmpty)
                        buildSearchResults()
                      else ...[
                        buildMainBanner(),

                        const SizedBox(height: 24),

                        buildServiceCategories(),

                        const SizedBox(height: 28),

                        buildPopularServices(),

                        const SizedBox(height: 28),

                        buildBookingMode(),

                        const SizedBox(height: 24),

                        buildDeviceSection(),

                        const SizedBox(height: 24),

                        buildRepairServices(),

                        const SizedBox(height: 24),

                        buildWhyChooseUs(),

                        const SizedBox(height: 26),

                        buildFooter(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ================= LOCATION HEADER =================

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16, 12, 16, 12,
      ),

      child: Row(
        children: [
          InkWell(
            onTap: openLocationScreen,

            borderRadius: BorderRadius.circular(12),

            child: Container(
              width: 42,
              height: 42,

              decoration: BoxDecoration(
                color: lightBlue,
                borderRadius: BorderRadius.circular(12),
              ),

              child: const Icon(
                Icons.location_on_outlined,
                color: blue,
                size: 27,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: InkWell(
              onTap: openLocationScreen,

              borderRadius: BorderRadius.circular(8),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          location.isEmpty
                              ? 'Select Location'
                              : 'Your Location',

                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 21,
                        color: navy,
                      ),
                    ],
                  ),

                  const SizedBox(height: 3),

                  Text(
                    loadingLocation
                        ? 'Loading location...'
                        : location.isEmpty
                            ? 'Detect current location'
                            : location,

                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 8),

          Container(
            decoration: BoxDecoration(
              color: lightGrey,
              borderRadius: BorderRadius.circular(13),
            ),

            child: IconButton(
              onPressed: () {
                showMessage('No new notifications');
              },

              icon: const Icon(
                Icons.notifications_none_rounded,
                color: navy,
                size: 25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= SEARCH BAR =================

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),

      child: TextField(
        controller: searchController,

        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },

        textInputAction: TextInputAction.search,

        onSubmitted: (_) {
          FocusScope.of(context).unfocus();
        },

        decoration: InputDecoration(
          hintText: 'Search laptop, PC repair...',

          hintStyle: const TextStyle(
            color: Colors.black45,
            fontSize: 14,
          ),

          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Colors.black54,
          ),

          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();

                    setState(() {
                      searchQuery = '';
                    });
                  },

                  icon: const Icon(Icons.close),
                )
              : null,

          filled: true,
          fillColor: lightGrey,

          contentPadding: const EdgeInsets.symmetric(
            vertical: 15,
            horizontal: 12,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: borderColor,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: blue,
            ),
          ),
        ),
      ),
    );
  }

  // ================= GLOBAL SEARCH RESULTS =================

  Widget buildSearchResults() {
    final uniqueServices =
        <String, Map<String, dynamic>>{};

    for (final item in [
      ...categories,
      ...deviceServices.expand((items) => items),
      ...popularServices,
    ]) {
      final name = item['name'] as String;

      uniqueServices.putIfAbsent(name, () => item);
    }

    final results = uniqueServices.values.where((item) {
      return matchesSearch(item['name'] as String);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle('Search Results'),

        const SizedBox(height: 8),

        Text(
          '${results.length} services found',

          style: const TextStyle(
            color: Colors.black54,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 16),

        if (results.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),

              child: Text(
                'No matching services found.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          buildResponsiveGrid(
            itemCount: results.length,

            itemBuilder: (context, index) {
              final item = results[index];

              return buildServiceCard(
                title: item['name'] as String,
                icon: item['icon'] as IconData,

                onTap: () {
                  openService(item['name'] as String);
                },
              );
            },
          ),
      ],
    );
  }

  // ================= INSTANT / SCHEDULED =================

  Widget buildBookingMode() {
    return Container(
      padding: const EdgeInsets.all(4),

      decoration: BoxDecoration(
        color: const Color(0xFFEAF0F5),
        borderRadius: BorderRadius.circular(13),
      ),

      child: Row(
        children: [
          bookingModeTab(
            index: 0,
            title: 'Instant',
            icon: Icons.bolt_rounded,
          ),

          const SizedBox(width: 4),

          bookingModeTab(
            index: 1,
            title: 'Scheduled',
            icon: Icons.calendar_month_outlined,
          ),
        ],
      ),
    );
  }

  Widget bookingModeTab({
    required int index,
    required String title,
    required IconData icon,
  }) {
    final active = selectedMode == index;

    return Expanded(
      child: Material(
        color: Colors.transparent,

        child: InkWell(
          borderRadius: BorderRadius.circular(10),

          onTap: () {
            setState(() {
              selectedMode = index;
            });
          },

          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),

            padding: const EdgeInsets.symmetric(
              vertical: 13,
            ),

            decoration: BoxDecoration(
              color: active
                  ? blue
                  : Colors.transparent,

              borderRadius: BorderRadius.circular(10),
            ),

            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              children: [
                Icon(
                  icon,
                  size: 20,
                  color: active
                      ? Colors.white
                      : navy,
                ),

                const SizedBox(width: 6),

                Flexible(
                  child: Text(
                    title,

                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: active
                          ? Colors.white
                          : navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= MAIN PROMOTIONAL BANNER =================

  Widget buildMainBanner() {
    final instant = selectedMode == 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4F8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AIG CARE', style: TextStyle(
                  color: blue, fontSize: 12, fontWeight: FontWeight.w700,
                  letterSpacing: 1.2)),
                const SizedBox(height: 10),
                Text(instant ? 'Computer care at your doorstep' : 'Repairs on your schedule',
                  style: const TextStyle(fontSize: 25, height: 1.15,
                    fontWeight: FontWeight.w800, color: navy)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => openService('Technician Visit'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy, foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: Text(instant ? 'Book now' : 'Schedule now'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.laptop_mac, size: 76, color: navy),
        ],
      ),
    );
  }

  // ================= SECTION TITLE =================

  Widget sectionTitle(
    String title, {
    String? subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          title,

          style: const TextStyle(
            fontSize: 20,
            color: navy,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.4,
          ),
        ),

        if (subtitle != null) ...[
          const SizedBox(height: 5),

          Text(
            subtitle,

            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }

  // ================= SERVICE CATEGORIES =================

  Widget buildServiceCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle('What are you looking for?'),

        const SizedBox(height: 14),

        buildResponsiveGrid(
          itemCount: categories.length,

          itemBuilder: (context, index) {
            final item = categories[index];

            return buildServiceCard(
              title: item['name'] as String,
              icon: item['icon'] as IconData,


              onTap: () {
                final device = item['device'];

                if (device is int) {
                  openDeviceCategory(device);
                } else {
                  openService(
                    item['name'] as String,
                  );
                }
              },
            );
          },
        ),
      ],
    );
  }

  // ================= SELECT YOUR DEVICES =================

  Widget buildDeviceSection() {
    return Column(
      key: deviceSectionKey,

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle(
          'Select Your Devices',
          subtitle: 'Choose the device you need help with',
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            for (int i = 0; i < devices.length; i++) ...[
              if (i > 0)
                const SizedBox(width: 8),

              Expanded(
                child: buildDeviceTab(i),
              ),
            ],
          ],
        ),

        const SizedBox(height: 16),

        buildSelectedDeviceCard(),
      ],
    );
  }

  // ================= DEVICE TAB =================

  Widget buildDeviceTab(int index) {
    final active = selectedDevice == index;

    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: () {
          selectDevice(index);
        },

        borderRadius: BorderRadius.circular(12),

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),

          constraints: const BoxConstraints(
            minHeight: 100,
          ),

          padding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 4,
          ),

          decoration: BoxDecoration(
            color: active
                ? lightBlue
                : Colors.white,

            borderRadius: BorderRadius.circular(12),

            border: Border.all(
              color: active ? blue : borderColor,
              width: active ? 1.5 : 1,
            ),
          ),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(
                deviceIcons[index],
                size: 31,
                color: active ? blue : navy,
              ),

              const SizedBox(height: 8),

              Text(
                devices[index],

                textAlign: TextAlign.center,
                maxLines: 2,

                style: TextStyle(
                  fontSize: 12,

                  fontWeight: active
                      ? FontWeight.bold
                      : FontWeight.w500,

                  color: active ? blue : navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SELECTED DEVICE CARD =================

  Widget buildSelectedDeviceCard() {
    return Material(
      color: lightBlue,

      borderRadius: BorderRadius.circular(15),

      child: InkWell(
        borderRadius: BorderRadius.circular(15),

        onTap: () {
          final service =
              deviceServices[selectedDevice].first;

          openService(service['name'] as String);
        },

        child: Padding(
          padding: const EdgeInsets.all(17),

          child: Row(
            children: [
              Container(
                width: 65,
                height: 65,

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(13),
                ),

                child: Icon(
                  deviceIcons[selectedDevice],
                  color: blue,
                  size: 39,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: AnimatedSwitcher(
                  duration:
                      const Duration(milliseconds: 180),

                  child: Column(
                    key: ValueKey(selectedDevice),

                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        '${devices[selectedDevice]} Repair',

                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Explore repair and support services',

                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: blue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= DEVICE REPAIR SERVICES =================

  Widget buildRepairServices() {
    final items = deviceServices[selectedDevice];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle(
          'What Are You Looking For?',
          subtitle:
              'Services for your ${devices[selectedDevice]}',
        ),

        const SizedBox(height: 14),

        buildResponsiveGrid(
          itemCount: items.length,

          itemBuilder: (context, index) {
            final item = items[index];

            return buildServiceCard(
              title: item['name'] as String,
              icon: item['icon'] as IconData,

              onTap: () {
                openService(
                  item['name'] as String,
                );
              },
            );
          },
        ),
      ],
    );
  }

  // ================= RESPONSIVE GRID =================

  Widget buildResponsiveGrid({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 700
            ? 5
            : width >= 480
                ? 4
                : width < 290
                    ? 2
                    : 3;

        return GridView.builder(
          shrinkWrap: true,
          primary: false,

          physics:
              const NeverScrollableScrollPhysics(),

          itemCount: itemCount,

          gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 112,
          ),

          itemBuilder: itemBuilder,
        );
      },
    );
  }

  // ================= SERVICE CARD =================

  Widget buildServiceCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 38, color: navy),
              ),
            ),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, height: 1.2,
                fontWeight: FontWeight.w600, color: navy)),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  // ================= POPULAR SERVICES =================

  Widget buildPopularServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle('Most booked services'),

        const SizedBox(height: 14),

        SizedBox(
          height: 248,

          child: ListView.separated(
            scrollDirection: Axis.horizontal,

            itemCount: popularServices.length,

            separatorBuilder: (_, index) {
              return const SizedBox(width: 12);
            },

            itemBuilder: (context, index) {
              final item = popularServices[index];

              return buildPopularCard(
                name: item['name'] as String,
                price: item['price'] as int,
                icon: item['icon'] as IconData,
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= POPULAR SERVICE CARD =================

  Widget buildPopularCard({
    required String name,
    required int price,
    required IconData icon,
  }) {
    return Container(
      width: 176,

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(14),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.all(10),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Container(
              width: double.infinity,
              height: 108,

              decoration: BoxDecoration(
                color: lightBlue,

                borderRadius:
                    BorderRadius.circular(10),
              ),

              child: Icon(
                icon,
                size: 45,
                color: blue,
              ),
            ),

            const SizedBox(height: 9),

            Text(
              name,

              maxLines: 2,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Estimated ₹$price',

              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: blue,
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 36,

              child: OutlinedButton(
                onPressed: () {
                  openService(name);
                },

                style: OutlinedButton.styleFrom(
                  foregroundColor: blue,

                  side: const BorderSide(
                    color: blue,
                  ),

                  padding: EdgeInsets.zero,

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(7),
                  ),
                ),

                child: const Text(
                  'Book Now',

                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= WHY AIG CARE =================

  Widget buildWhyChooseUs() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          const Text(
            'Why AIG CARE?',

            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              trustItem(
                Icons.engineering_outlined,
                'Technical\nSupport',
              ),

              trustItem(
                Icons.home_repair_service_outlined,
                'Doorstep\nService',
              ),

              trustItem(
                Icons.receipt_long_outlined,
                'Clear\nPricing',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget trustItem(
    IconData icon,
    String title,
  ) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,

            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),

            child: Icon(
              icon,
              color: blue,
              size: 25,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            title,

            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }

  // ================= FOOTER =================

  Widget buildFooter() {
    return Center(
      child: Column(
        children: [
          Image.asset(
            'assets/aig_care_logo.webp',
            width: 100,
            height: 100,
            fit: BoxFit.contain,
          ),

          const SizedBox(height: 6),

          const Text(
            'Your Device. Our Responsibility.',

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Powered by AIG TECHNOLOGY',

            style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // ================= BOTTOM NAVIGATION =================

  Widget buildBottomNavigation() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Material(
          color: Colors.white,
          elevation: 5,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: BottomNavigationBar(
        currentIndex: selectedIndex,

        type: BottomNavigationBarType.fixed,

        backgroundColor: Colors.white,

        selectedItemColor: blue,

        unselectedItemColor:
            const Color(0xFF758195),

        selectedFontSize: 12,
        unselectedFontSize: 11,

        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
        ),

        elevation: 0,

        onTap: (index) {
          FocusScope.of(context).unfocus();

          setState(() {
            selectedIndex = index;

            if (index == 1) {
              bookingRevision++;
            }
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(
              Icons.calendar_month_outlined,
            ),

            activeIcon: Icon(
              Icons.calendar_month,
            ),

            label: 'Bookings',
          ),

          BottomNavigationBarItem(
            icon: Icon(
              Icons.headset_mic_outlined,
            ),

            activeIcon: Icon(
              Icons.headset_mic,
            ),

            label: 'Support',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
          ),
        ),
      ),
    );
  }
}
