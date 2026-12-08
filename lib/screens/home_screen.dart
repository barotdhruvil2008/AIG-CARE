
import 'package:material_ui/material_ui.dart';
import 'profile_screen.dart';
import 'customer_features.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color navy = Color(0xFF07162C);
  static const Color blue = Color(0xFF168BC5);

  int selectedIndex = 0;
  String location = 'Ahmedabad, Gujarat';
  String searchQuery = '';

  final List<Map<String, dynamic>> services = [
    {
      'name': 'Laptop Repair',
      'icon': Icons.laptop_mac,
    },
    {
      'name': 'Desktop Repair',
      'icon': Icons.desktop_windows,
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
      'icon': Icons.settings_suggest,
    },
    {
      'name': 'Other Services',
      'icon': Icons.grid_view_rounded,
    },
  ];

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

            const CarePage(title: 'My Bookings'),

            const CarePage(title: 'Customer Support'),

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

      // ================= BOTTOM NAVIGATION =================

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: blue,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.headset_mic_outlined),
            label: 'Support',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ================= HOME PAGE =================

  Widget buildHomePage() {
    final filteredServices = services.where((service) {
      return service['name']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());
    }).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          buildHeader(),

          buildSearchBar(),

          const SizedBox(height: 20),

          buildBanner(),

          const SizedBox(height: 28),

          sectionTitle('What are you looking for?'),

          const SizedBox(height: 16),

          // ================= SERVICE GRID =================

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredServices.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 16,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final service = filteredServices[index];

                return serviceCard(
                  service['name'],
                  service['icon'],
                );
              },
            ),
          ),

          if (filteredServices.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No services found'),
              ),
            ),

          const SizedBox(height: 24),

          const Divider(
            thickness: 7,
            color: Color(0xFFF4F5F7),
          ),

          const SizedBox(height: 20),

          sectionTitle('Most booked services'),

          const SizedBox(height: 16),

          // ================= POPULAR SERVICES =================

          SizedBox(
            height: 210,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              children: [
                popularCard(
                  'Laptop Servicing',
                  '₹499',
                  Icons.laptop_mac,
                ),
                popularCard(
                  'Desktop Servicing',
                  '₹399',
                  Icons.desktop_windows,
                ),
                popularCard(
                  'Technician Visit',
                  '₹199',
                  Icons.engineering,
                ),
                popularCard(
                  'Software Repair',
                  '₹299',
                  Icons.settings,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          buildWhyChooseUs(),

          const SizedBox(height: 25),

          // ================= FOOTER =================

          const Center(
            child: Text(
              'Your Device. Our Responsibility.',
              style: TextStyle(
                color: navy,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          const Center(
            child: Text(
              'Powered by AIG TECHNOLOGY',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // ================= HEADER =================

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [

          const Icon(
            Icons.location_on_outlined,
            color: blue,
            size: 30,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: GestureDetector(
              onTap: changeLocation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'Home',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down),
                    ],
                  ),
                  Text(
                    location,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),

          IconButton(
            onPressed: () {
              showMessage('No new notifications');
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              size: 27,
            ),
          ),

          IconButton(
            onPressed: () {
              setState(() {
                selectedIndex = 3;
              });
            },
            icon: const Icon(
              Icons.account_circle_outlined,
              size: 29,
            ),
          ),
        ],
      ),
    );
  }

  // ================= SEARCH BAR =================

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: "Search for 'Laptop Repair'",
          hintStyle: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: const Color(0xFFF8F9FA),
          contentPadding: const EdgeInsets.all(14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE2E5E9),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE2E5E9),
            ),
          ),
        ),
      ),
    );
  }

  // ================= MAIN BANNER =================

  Widget buildBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE6F4FF),
            Color(0xFFCCE8FF),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  'AIG CARE',
                  style: TextStyle(
                    color: blue,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Expert computer repair at your doorstep.',
                  style: TextStyle(
                    color: navy,
                    fontSize: 23,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Professional. Reliable. Convenient.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 16),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    openService('Technician Visit');
                  },
                  child: const Text('Book Now'),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/aig_care_logo.webp',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= SECTION TITLE =================

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
      ),
    );
  }

  // ================= SERVICE CARD =================

  Widget serviceCard(String name, IconData icon) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        openService(name);
      },
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF3F9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 40,
                color: blue,
              ),
            ),
          ),

          const SizedBox(height: 9),

          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ================= POPULAR CARD =================

  Widget popularCard(
    String name,
    String price,
    IconData icon,
  ) {
    return GestureDetector(
      onTap: () {
        openService(name);
      },
      child: Container(
        width: 165,
        margin: const EdgeInsets.only(right: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              height: 125,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 60,
                color: navy,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Starts at $price',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= WHY CHOOSE US =================

  Widget buildWhyChooseUs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6FC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Why choose AIG CARE?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              trustItem(
                Icons.verified_user_outlined,
                'Verified\nExperts',
              ),
              trustItem(
                Icons.home_repair_service_outlined,
                'Doorstep\nService',
              ),
              trustItem(
                Icons.verified_outlined,
                'Service\nWarranty',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget trustItem(IconData icon, String title) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            size: 32,
            color: blue,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ================= LOCATION SELECTION =================

  Future<void> changeLocation() async {
    String newLocation = location;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Select Location'),
          content: TextFormField(
            initialValue: location,
            onChanged: (value) {
              newLocation = value;
            },
            decoration: const InputDecoration(
              hintText: 'Enter your city or area',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  newLocation.trim(),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (result != null && result.isNotEmpty) {
      setState(() {
        location = result;
      });
    }
  }

  // ================= SERVICE BOOKING =================

  void openService(String serviceName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingForm(
          service: serviceName,
        ),
      ),
    );
  }

  // ================= MESSAGE =================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
