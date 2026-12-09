
import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';

import '../services/location_service.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() =>
      _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen>
    with WidgetsBindingObserver {

  static const Color blue = Color(0xFF168FC5);
  static const Color navy = Color(0xFF101C33);
  static const Color lightGrey = Color(0xFFF3F5F8);

  final TextEditingController searchController =
      TextEditingController();

  String selectedAddress = '';
  String errorMessage = '';

  List<String> searchResults = [];

  bool isLoading = false;
  bool isSearching = false;
  bool isSaving = false;
  bool hasSearched = false;

  bool waitingForSettings = false;
  bool settingsWasPaused = false;

  // ================= INITIALIZATION =================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    loadSavedLocation();
  }

  Future<void> loadSavedLocation() async {
    try {
      final address =
          await LocationService.getSavedLocation();

      if (!mounted) return;

      setState(() {
        selectedAddress = address ?? '';
      });
    } catch (_) {
      if (!mounted) return;

      showMessage('Unable to load saved location');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    searchController.dispose();

    super.dispose();
  }

  // ================= APP LIFECYCLE =================

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (!waitingForSettings) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      settingsWasPaused = true;
    }

    if (state == AppLifecycleState.resumed &&
        settingsWasPaused) {

      waitingForSettings = false;
      settingsWasPaused = false;

      checkLocationAfterSettings();
    }
  }

  // ================= RETURN FROM SETTINGS =================

  Future<void> checkLocationAfterSettings() async {
    if (!mounted) return;

    try {
      final enabled =
          await LocationService.isLocationEnabled();

      if (!mounted) return;

      if (!enabled) {
        showMessage(
          'Location is still turned off. '
          'You can select an address manually.',
        );

        return;
      }

      final permission =
          await LocationService.checkPermission();

      if (!mounted) return;

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {

        await detectCurrentLocation(
          requestIfNeeded: false,
        );

      } else {
        showMessage(
          'Tap Use Current Location to grant '
          'location permission.',
        );
      }

    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to check location settings.',
      );
    }
  }

  // ================= OPEN DEVICE SETTINGS =================

  Future<void> openSettings({
    bool appSettings = false,
  }) async {

    waitingForSettings = true;
    settingsWasPaused = false;

    try {
      final opened = appSettings
          ? await LocationService.openAppSettings()
          : await LocationService.openLocationSettings();

      if (!mounted) return;

      if (!opened) {
        waitingForSettings = false;
        settingsWasPaused = false;

        showMessage('Unable to open device settings');
      }

    } catch (_) {
      waitingForSettings = false;
      settingsWasPaused = false;

      if (!mounted) return;

      showMessage('Unable to open device settings');
    }
  }

  // ================= CURRENT LOCATION =================

  Future<void> detectCurrentLocation({
    bool requestIfNeeded = true,
  }) async {

    if (isLoading || isSearching || isSaving) return;

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      // CHECK GPS STATUS

      final enabled =
          await LocationService.isLocationEnabled();

      if (!mounted) return;

      if (!enabled) {
        setState(() {
          isLoading = false;
        });

        await showLocationOffDialog();

        return;
      }

      // CHECK LOCATION PERMISSION

      LocationPermission permission =
          await LocationService.checkPermission();

      if (!mounted) return;

      if (permission == LocationPermission.denied &&
          requestIfNeeded) {

        permission =
            await LocationService.requestPermission();
      }

      if (!mounted) return;

      // PERMISSION DENIED

      if (permission == LocationPermission.denied) {
        setState(() {
          isLoading = false;
        });

        await showPermissionDeniedDialog();

        return;
      }

      // PERMISSION PERMANENTLY DENIED

      if (permission ==
          LocationPermission.deniedForever) {

        setState(() {
          isLoading = false;
        });

        await showPermanentPermissionDialog();

        return;
      }

      // VALIDATE PERMISSION

      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {

        setState(() {
          errorMessage =
              'Location permission is unavailable.';
        });

        return;
      }

      // GET REAL GPS ADDRESS

      final address =
          await LocationService.getCurrentAddress();

      if (!mounted) return;

      setState(() {
        selectedAddress = address;
      });

      // SAVE AND RETURN TO HOME SCREEN

      await saveAndReturn(address);

    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            'Unable to detect your location. '
            'Please check your GPS and internet '
            'connection, or enter your address manually.';
      });

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ================= LOCATION OFF DIALOG =================

  Future<void> showLocationOffDialog() async {

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),

          contentPadding: const EdgeInsets.fromLTRB(
            24, 28, 24, 10,
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF6FC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_off_outlined,
                  color: blue,
                  size: 40,
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Location is turned off',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),

              const SizedBox(height: 14),

              const Text(
                'Please enable your device location '
                'to find nearby technician services.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 24),

              const Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: blue,
                  ),

                  SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Enable device location',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              const Row(
                children: [
                  Icon(
                    Icons.my_location,
                    color: blue,
                  ),

                  SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Improve location accuracy',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
          ),

          actionsPadding: const EdgeInsets.all(20),

          actions: [

            OutlinedButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: blue,
                side: const BorderSide(color: blue),
              ),
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Turn On Location'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      await openSettings();
    }
  }

  // ================= PERMISSION DENIED =================

  Future<void> showPermissionDeniedDialog() async {

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          icon: const Icon(
            Icons.location_searching,
            color: blue,
            size: 45,
          ),

          title: const Text(
            'Location permission required',
            textAlign: TextAlign.center,
          ),

          content: const Text(
            'AIG CARE needs location permission '
            'to detect your service address. '
            'You can also enter your address manually.',
            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Not Now'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Grant Permission'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      await detectCurrentLocation();
    }
  }

  // ================= PERMANENT PERMISSION DENIED =================

  Future<void> showPermanentPermissionDialog() async {

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          icon: const Icon(
            Icons.settings_outlined,
            color: blue,
            size: 45,
          ),

          title: const Text(
            'Enable location permission',
            textAlign: TextAlign.center,
          ),

          content: const Text(
            'Location permission has been blocked. '
            'Open your device app settings and allow '
            'location access for AIG CARE.',
            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      await openSettings(appSettings: true);
    }
  }

  // ================= SEARCH ADDRESS =================

  Future<void> searchLocation() async {

    if (isSearching || isLoading || isSaving) return;

    final query = searchController.text.trim();

    if (query.length < 3) {
      showMessage(
        'Enter at least 3 characters to search.',
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isSearching = true;
      hasSearched = true;
      searchResults = [];
      errorMessage = '';
    });

    try {
      final results =
          await LocationService.searchAddress(query);

      if (!mounted) return;

      setState(() {
        searchResults = results;
      });

    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            'Unable to find this address. '
            'Try a more detailed address or '
            'enter it manually.';
      });

    } finally {
      if (mounted) {
        setState(() {
          isSearching = false;
        });
      }
    }
  }

  // ================= MANUAL ADDRESS =================

  Future<void> enterManualAddress() async {

    String manualAddress = selectedAddress;

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text('Enter your address'),

          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: manualAddress,
              maxLines: 4,
              textCapitalization:
                  TextCapitalization.sentences,

              onChanged: (value) {
                manualAddress = value;
              },

              decoration: const InputDecoration(
                hintText:
                    'House number, society, area, '
                    'city and pincode',
                border: OutlineInputBorder(),
              ),

              validator: (value) {
                if (value == null ||
                    value.trim().length < 5) {
                  return 'Enter a complete address';
                }

                return null;
              },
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
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    dialogContext,
                    manualAddress.trim(),
                  );
                }
              },
              child: const Text('Select Address'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (result != null && result.isNotEmpty) {
      setState(() {
        selectedAddress = result;
        errorMessage = '';
      });
    }
  }

  // ================= SAVE LOCATION =================

  Future<void> saveAndReturn(String address) async {

    if (isSaving) return;

    if (address.trim().isEmpty) {
      showMessage('Please select your location');

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await LocationService.saveLocation(address);

      if (!mounted) return;

      Navigator.pop(context, address.trim());

    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to save location. Please try again.',
      );

    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // ================= MESSAGE =================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {

    final busy = isLoading || isSearching || isSaving;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: busy
              ? null
              : () {
                  Navigator.pop(context);
                },
        ),

        title: const Text(
          'Select location',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [

            buildSearchBar(),

            const SizedBox(height: 22),

            buildCurrentLocationCard(),

            const SizedBox(height: 14),

            buildManualAddressCard(),

            const SizedBox(height: 22),

            if (errorMessage.isNotEmpty)
              buildErrorMessage(),

            if (isSearching)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: CircularProgressIndicator(
                    color: blue,
                    strokeWidth: 2.5,
                  ),
                ),
              ),

            if (hasSearched && !isSearching)
              buildSearchResults(),

            const SizedBox(height: 12),

            const Divider(
              color: Color(0xFFE5E7EB),
            ),

            const SizedBox(height: 18),

            const Text(
              'Selected location',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: navy,
              ),
            ),

            const SizedBox(height: 14),

            buildSelectedAddress(),

            const SizedBox(height: 25),

            buildInformationCard(),
          ],
        ),
      ),

      // ================= CONFIRM BUTTON =================

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            18, 10, 18, 16,
          ),

          child: SizedBox(
            height: 54,
            width: double.infinity,

            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    const Color(0xFFDCE3E9),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),

              onPressed:
                  busy || selectedAddress.isEmpty
                      ? null
                      : () {
                          saveAndReturn(selectedAddress);
                        },

              child: isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Confirm Location',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= SEARCH BAR DESIGN =================

  Widget buildSearchBar() {
    return TextField(
      controller: searchController,

      enabled: !isLoading && !isSaving && !isSearching,

      textInputAction: TextInputAction.search,

      onSubmitted: (_) {
        searchLocation();
      },

      decoration: InputDecoration(
        hintText: 'Search area, street or address',

        hintStyle: const TextStyle(
          fontSize: 14,
          color: Colors.black45,
        ),

        prefixIcon: const Icon(
          Icons.search,
          color: Colors.black54,
        ),

        suffixIcon: IconButton(
          onPressed: isSearching ||
                  isLoading ||
                  isSaving
              ? null
              : searchLocation,

          icon: const Icon(
            Icons.arrow_forward,
            color: blue,
          ),
        ),

        filled: true,
        fillColor: lightGrey,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: blue),
        ),
      ),
    );
  }

  // ================= CURRENT LOCATION CARD =================

  Widget buildCurrentLocationCard() {
    return Material(
      color: const Color(0xFFEDF7FC),

      borderRadius: BorderRadius.circular(15),

      child: InkWell(
        borderRadius: BorderRadius.circular(15),

        onTap: isLoading || isSearching || isSaving
            ? null
            : () {
                detectCurrentLocation();
              },

        child: Padding(
          padding: const EdgeInsets.all(17),

          child: Row(
            children: [

              Container(
                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),

                child: const Icon(
                  Icons.my_location,
                  color: blue,
                  size: 27,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    Text(
                      isLoading
                          ? 'Detecting location...'
                          : 'Use Current Location',

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: blue,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Detect your address using GPS',

                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              if (isLoading)
                const SizedBox(
                  width: 23,
                  height: 23,

                  child: CircularProgressIndicator(
                    color: blue,
                    strokeWidth: 2.5,
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right,
                  color: blue,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= MANUAL ADDRESS CARD =================

  Widget buildManualAddressCard() {
    return Material(
      color: Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),

        side: const BorderSide(
          color: Color(0xFFE5E7EB),
        ),
      ),

      child: InkWell(
        borderRadius: BorderRadius.circular(14),

        onTap: isLoading || isSearching || isSaving
            ? null
            : enterManualAddress,

        child: const Padding(
          padding: EdgeInsets.all(17),

          child: Row(
            children: [
              Icon(
                Icons.add_location_alt_outlined,
                color: blue,
                size: 28,
              ),

              SizedBox(width: 14),

              Expanded(
                child: Text(
                  'Enter address manually',

                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: navy,
                  ),
                ),
              ),

              Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SEARCH RESULTS =================

  Widget buildSearchResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text(
          'Search results',

          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: navy,
          ),
        ),

        const SizedBox(height: 12),

        if (searchResults.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),

            child: Text(
              'No matching addresses found. '
              'Try another search or enter '
              'your address manually.',

              style: TextStyle(
                color: Colors.black54,
                height: 1.5,
              ),
            ),
          ),

        for (final address in searchResults)
          Container(
            margin: const EdgeInsets.only(bottom: 10),

            decoration: BoxDecoration(
              color: selectedAddress == address
                  ? const Color(0xFFEDF7FC)
                  : Colors.white,

              borderRadius: BorderRadius.circular(12),

              border: Border.all(
                color: selectedAddress == address
                    ? blue
                    : const Color(0xFFE5E7EB),
              ),
            ),

            child: ListTile(
              leading: const Icon(
                Icons.location_on_outlined,
                color: blue,
              ),

              title: Text(
                address,

                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                ),
              ),

              trailing: Icon(
                selectedAddress == address
                    ? Icons.check_circle
                    : Icons.chevron_right,

                color: selectedAddress == address
                    ? blue
                    : Colors.grey,
              ),

              onTap: isSaving || isLoading
                  ? null
                  : () {
                      setState(() {
                        selectedAddress = address;
                        errorMessage = '';
                      });
                    },
            ),
          ),
      ],
    );
  }

  // ================= SELECTED ADDRESS =================

  Widget buildSelectedAddress() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(17),

      decoration: BoxDecoration(
        color: lightGrey,

        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Icon(
            Icons.location_on_outlined,
            color: blue,
            size: 27,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  selectedAddress.isEmpty
                      ? 'No location selected'
                      : selectedAddress,

                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: navy,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                if (selectedAddress.isNotEmpty) ...[
                  const SizedBox(height: 8),

                  TextButton(
                    onPressed:
                        isLoading || isSearching || isSaving
                            ? null
                            : enterManualAddress,

                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: blue,
                    ),

                    child: const Text('Edit Address'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= ERROR MESSAGE =================

  Widget buildErrorMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF2F2),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Icon(
            Icons.error_outline,
            color: Colors.red,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              errorMessage,

              style: const TextStyle(
                color: Color(0xFFB42318),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= PRIVACY INFORMATION =================

  Widget buildInformationCard() {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Icon(
          Icons.shield_outlined,
          color: blue,
          size: 21,
        ),

        SizedBox(width: 10),

        Expanded(
          child: Text(
            'Your selected location helps AIG CARE '
            'identify your service address. '
            'You can change it at any time.',

            style: TextStyle(
              fontSize: 12,
              height: 1.6,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}
