
import 'package:material_ui/material_ui.dart';
import 'login_screen.dart';
import 'customer_features.dart';
import 'about_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const ProfileScreen({
    super.key,
    this.onBack,
  });

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String customerName = 'Guest Customer';
  String mobileNumber = '';
  String email = '';

  bool get isProfileComplete =>
      customerName != 'Guest Customer' &&
      mobileNumber.isNotEmpty &&
      email.isNotEmpty;

  static const Color textColor = Color(0xFF171717);
  static const Color blue = Color(0xFF168BC5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ================= APP BAR =================

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        foregroundColor: textColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            } else {
              Navigator.maybePop(context);
            }
          },
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          16, 18, 16, 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ================= PROFILE DETAILS =================

            buildProfileHeader(),

            const SizedBox(height: 28),

            // ================= QUICK ACTIONS =================

            Row(
              children: [
                quickCard(
                  'My\nbookings',
                  Icons.assignment_outlined,
                  const Color(0xFFAC8457),
                ),

                const SizedBox(width: 10),

                quickCard(
                  'My\ndevices',
                  Icons.laptop_mac,
                  blue,
                ),

                const SizedBox(width: 10),

                quickCard(
                  'Help &\nsupport',
                  Icons.headset_mic_outlined,
                  const Color(0xFF34765B),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ================= REFER AND EARN =================

            buildReferralCard(),

            const SizedBox(height: 26),

            // ================= PROFILE MENU =================

            menuItem(
              Icons.assignment_return_outlined,
              'My Plans',
            ),

            menuItem(
              Icons.account_balance_wallet_outlined,
              'Wallet',
            ),

            menuItem(
              Icons.card_giftcard_outlined,
              'Gift cards',
            ),

            menuItem(
              Icons.workspace_premium_outlined,
              'Passes & membership',
            ),

            menuItem(
              Icons.star_border_rounded,
              'My rating',
            ),

            menuItem(
              Icons.location_on_outlined,
              'Manage addresses',
            ),

            menuItem(
              Icons.credit_card_outlined,
              'Manage payment methods',
            ),

            menuItem(
              Icons.settings_outlined,
              'Settings',
            ),

            menuItem(
              Icons.verified_user_outlined,
              'About AIG CARE',
            ),

            const SizedBox(height: 24),

            // ================= LOGOUT BUTTON =================

            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB52B13),
                  side: const BorderSide(
                    color: Color(0xFFDDDDDD),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: logoutDialog,
                child: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 26),

            // ================= APP VERSION =================

            const Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: Color(0xFFBDBDBD),
                  fontSize: 13,
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Center(
              child: Text(
                'Powered by AIG Technology',
                style: TextStyle(
                  color: Color(0xFFAAAAAA),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PROFILE HEADER =================

  Widget buildProfileHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [

            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isProfileComplete
                      ? const Color(0xFFEAF7EE)
                      : const Color(0xFFFFF1ED),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isProfileComplete
                          ? Icons.check_circle
                          : Icons.error,
                      size: 13,
                      color: isProfileComplete
                          ? Colors.green
                          : const Color(0xFFB52B13),
                    ),

                    const SizedBox(width: 5),

                    Flexible(
                      child: Text(
                        isProfileComplete
                            ? 'Profile complete'
                            : 'Incomplete profile',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isProfileComplete
                              ? Colors.green
                              : const Color(0xFFB52B13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 8),

            const Spacer(),

            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: textColor,
                side: const BorderSide(
                  color: textColor,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                ),
              ),
              child: const Text(
                'Login / Sign Up',
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Text(
          customerName,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          mobileNumber.isEmpty
              ? '+91 XXXXX XXXXX'
              : '+91 $mobileNumber',
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black54,
          ),
        ),

        if (email.isNotEmpty) ...[
          const SizedBox(height: 5),

          Text(
            email,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],

        const SizedBox(height: 10),

        TextButton.icon(
          onPressed: editProfile,
          icon: const Icon(
            Icons.edit_outlined,
            size: 17,
            color: blue,
          ),
          label: const Text(
            'Edit Profile',
            style: TextStyle(
              color: blue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ================= QUICK ACTION CARD =================

  Widget quickCard(
    String title,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          openPage(title.replaceAll('\n', ' '));
        },
        child: Container(
          height: 132,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFF1F1F1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                size: 36,
                color: color,
              ),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= REFER AND EARN CARD =================

  Widget buildReferralCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        openPage('Refer & earn');
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFF1F1F1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Row(
          children: [

            Icon(
              Icons.mark_email_unread_rounded,
              color: Color(0xFF7853A8),
              size: 48,
            ),

            SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Refer & Earn',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 6),

                  Text(
                    'Invite your friends to AIG CARE. '
                    'Share our doorstep computer care services.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.chevron_right,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  // ================= MENU ITEM =================

  Widget menuItem(
    IconData icon,
    String title,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minLeadingWidth: 22,
      visualDensity: VisualDensity.standard,
      leading: Icon(
        icon,
        size: 24,
        color: textColor,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          color: textColor,
          fontWeight: FontWeight.w400,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        size: 22,
        color: Colors.grey,
      ),
      onTap: () {
        openPage(title);
      },
    );
  }

  // ================= EDIT PROFILE =================

  Future<void> editProfile() async {
    final formKey = GlobalKey<FormState>();

    String newName =
        customerName == 'Guest Customer'
            ? ''
            : customerName;

    String newMobile = mobileNumber;
    String newEmail = email;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Complete Profile'),

          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // FULL NAME

                  TextFormField(
                    initialValue: newName,
                    onChanged: (value) {
                      newName = value;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(
                        Icons.person_outline,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Enter your name';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  // MOBILE NUMBER

                  TextFormField(
                    initialValue: newMobile,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    onChanged: (value) {
                      newMobile = value;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Mobile Number',
                      prefixText: '+91 ',
                      prefixIcon: Icon(
                        Icons.phone_outlined,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (!RegExp(r'^[6-9][0-9]{9}$')
                          .hasMatch(value ?? '')) {
                        return 'Enter a valid mobile number';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 10),

                  // EMAIL ADDRESS

                  TextFormField(
                    initialValue: newEmail,
                    keyboardType:
                        TextInputType.emailAddress,
                    onChanged: (value) {
                      newEmail = value;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(
                        Icons.email_outlined,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (!RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(value ?? '')) {
                        return 'Enter a valid email';
                      }

                      return null;
                    },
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
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save Profile'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      setState(() {
        customerName = newName.trim();
        mobileNumber = newMobile.trim();
        email = newEmail.trim();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile updated successfully',
          ),
        ),
      );
    }
  }
  // ================= OPEN MENU PAGE =================

  void openPage(String title) {
    if (title == 'About AIG CARE') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AboutScreen(),
        ),
      );

      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CarePage(
          title: title,
        ),
      ),
    );
  }

  // ================= LOGOUT CONFIRMATION =================

  Future<void> logoutDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Logout'),
          content: const Text(
            'Login and logout functionality will be '
            'available after authentication is connected.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
