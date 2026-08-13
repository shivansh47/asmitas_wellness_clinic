import 'package:diet_cure/core/providers/auth_provider.dart';
import 'package:diet_cure/core/services/auth_service.dart';
import 'package:diet_cure/core/services/user_service.dart';
import 'package:diet_cure/utils/app_styles.dart';

import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:provider/provider.dart';

class ClientOnboardingPage extends StatefulWidget {
  const ClientOnboardingPage({super.key});

  @override
  State<ClientOnboardingPage> createState() => _ClientOnboardingPageState();
}

class _ClientOnboardingPageState extends State<ClientOnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  // Local controllers — UI only, not wired to backend
  late final String _clientID;
  late final TextEditingController _fullName;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _profession;
  late final TextEditingController _weight;
  late final TextEditingController _height;
  late final TextEditingController _eatingPrefs;
  late final TextEditingController _lastPeriod;
  late final TextEditingController _medication;
  late final TextEditingController _medicalRecords;
  late final TextEditingController _smokerFreq;
  late final TextEditingController _drinkerFreq;
  late final TextEditingController _foodPrefs;
  late final TextEditingController _foodExclusions;
  late final TextEditingController _walkFreq;
  late final TextEditingController _walkDuration;
  late final TextEditingController _exerciseFreq;
  late final TextEditingController _exerciseType;

  String? _gender = 'Female';
  String? _dob = '06/14/1984';
  String? _bloodGroup = 'O Positive';
  String? _smoker = 'No';
  String? _drinker = 'Yes';
  int _activeStep = 0; // 0 Profile Setup, 1 Health History, 2 Consent

  @override
  void initState() {
    super.initState();
    // context.read = sync lookup, no listen, safe in initState.
    final client = context.read<AuthProvider>().currentUser;
    _clientID      = client?.clientID ?? '';
    _fullName      = TextEditingController(text: client?.displayName ?? '');
    _phone         = TextEditingController(text: client?.phoneNumber ?? '');
    _email         = TextEditingController(text: client?.email ?? '');
    _address       = TextEditingController();
    _profession    = TextEditingController();
    _weight        = TextEditingController();
    _height        = TextEditingController();
    _eatingPrefs   = TextEditingController();
    _lastPeriod    = TextEditingController();
    _medication    = TextEditingController();
    _medicalRecords = TextEditingController();
    _smokerFreq    = TextEditingController();
    _drinkerFreq   = TextEditingController();
    _foodPrefs     = TextEditingController();
    _foodExclusions = TextEditingController();
    _walkFreq      = TextEditingController();
    _walkDuration  = TextEditingController();
    _exerciseFreq  = TextEditingController();
    _exerciseType  = TextEditingController();
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _profession.dispose();
    _weight.dispose();
    _height.dispose();
    _eatingPrefs.dispose();
    _lastPeriod.dispose();
    _medication.dispose();
    _medicalRecords.dispose();
    _smokerFreq.dispose();
    _drinkerFreq.dispose();
    _foodPrefs.dispose();
    _foodExclusions.dispose();
    _walkFreq.dispose();
    _walkDuration.dispose();
    _exerciseFreq.dispose();
    _exerciseType.dispose();
    super.dispose();
  }

  // --- Top AppBar (mirrors client_screen) ---
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.primary,
      elevation: 4,
      shadowColor: AppTheme.onSurface.withValues(alpha: 0.1),
      title: Row(
        children: [
          Image(
            image: const AssetImage('assets/images/lockups/19.png'),
            height: 80,
          ),
          const SizedBox(width: 48),
          _buildNavTab('Dashboard', false),
          _buildNavTab('Clients', true),
          _buildNavTab('Meal Plans', false),
          _buildNavTab('Analytics', false),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Colors.white),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
          onPressed: () {},
        ),
        const SizedBox(width: 16),
        _buildProfileDropdown(),
        const SizedBox(width: 24),
      ],
    );
  }

  Widget _buildNavTab(String title, bool isActive) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.7),
            ),
          ),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 3,
              width: 32,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildProfileDropdown() {
    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const CircleAvatar(
          radius: 16,
          backgroundColor: AppTheme.surfaceContainerLowest,
          child: Icon(Icons.person, color: AppTheme.darkAzure, size: 20),
        ),
      ),
      onSelected: (value) async {
        switch (value) {
          case 'profile':
            break;
          case 'clients_list':
            break;
          case 'diets_list':
            break;
          case 'sign_out':
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            await authProvider.signOut();
            break;
        }
      },
      itemBuilder: (context) => [
        _buildMenuItem('profile', 'Profile', Icons.account_circle_outlined),
        _buildMenuItem('clients_list', 'Clients List', Icons.people_outline),
        _buildMenuItem('diets_list', 'Diets List', Icons.restaurant_menu),
        const PopupMenuDivider(),
        _buildMenuItem('sign_out', 'Sign Out', Icons.logout, isDestructive: true),
      ],
    );
  }

  PopupMenuItem<String> _buildMenuItem(String value, String label, IconData icon,
      {bool isDestructive = false}) {
    final color = isDestructive ? AppTheme.dustyRose : AppTheme.darkAzure;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.roboto(
              color: color,
              fontWeight: isDestructive ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // --- Left rail step nav ---
  Widget _buildStepRail() {
    final steps = const [
      ('Profile Setup', Icons.tune),
      ('Health History', Icons.medical_services_outlined),
      ('Consent', Icons.verified_user_outlined),
    ];
    return SizedBox(
      width: 220,
      child: Padding(
        padding: const EdgeInsets.only(top: 16, right: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Onboarding',
              style: GoogleFonts.quicksand(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Step ${_activeStep + 1} of ${steps.length}',
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: AppTheme.darkAzure.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < steps.length; i++) ...[
              _buildStepItem(steps[i].$1, steps[i].$2, i == _activeStep),
              if (i < steps.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(String label, IconData icon, bool isActive) {
    return InkWell(
      onTap: () => setState(() => _activeStep = stepsIndex(label)),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon,
                size: 20,
                color: isActive
                    ? AppTheme.primary
                    : AppTheme.darkAzure.withValues(alpha: 0.5)),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.quicksand(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? AppTheme.primary
                    : AppTheme.darkAzure.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int stepsIndex(String label) {
    switch (label) {
      case 'Profile Setup':
        return 0;
      case 'Health History':
        return 1;
      case 'Consent':
        return 2;
    }
    return 0;
  }

  // --- Profile header (avatar + name + IDs) ---
  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 96,
              height: 96,
              color: AppTheme.surfaceContainerLowest,
              child: const Icon(Icons.person, size: 56, color: AppTheme.darkAzure),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _fullName.text,
                  style: GoogleFonts.quicksand(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildHeaderField('CLIENT ID', '$_clientID'),
                    const SizedBox(width: 32),
                    _buildHeaderField('ENROLLMENT STATUS', '● Active Protocol',
                        statusColor: AppTheme.primary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderField(String label, String value, {Color? statusColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: AppTheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.robotoMono(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: statusColor ?? AppTheme.primary,
          ),
        ),
      ],
    );
  }

  // --- Section card (Personal Information / Health Details) ---
  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppTheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.quicksand(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: AppTheme.onSurface.withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 4),
        )
      ],
    );
  }

  // --- Field helpers ---
  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: GoogleFonts.roboto(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: AppTheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  Widget _textField(TextEditingController controller, {String? hint, TextInputType? type}) {
    return TextField(
      controller: controller,
      keyboardType: type,
      style: GoogleFonts.roboto(fontSize: 15, color: AppTheme.onSurface),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.roboto(color: AppTheme.darkAzure.withValues(alpha: 0.4)),
        filled: true,
        fillColor: AppTheme.surfaceContainer.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
      ),
    );
  }

  Widget _dropdownField<T>({
    required T? value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    String Function(T)? label,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down, color: AppTheme.darkAzure),
      style: GoogleFonts.roboto(fontSize: 15, color: AppTheme.onSurface),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppTheme.surfaceContainer.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
      ),
      items: items
          .map((e) => DropdownMenuItem<T>(
                value: e,
                child: Text(label?.call(e) ?? e.toString(),
                    style: GoogleFonts.roboto(color: AppTheme.onSurface)),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _yesNoToggle({required String? value, required ValueChanged<String> onChanged}) {
    Widget pill(String label, bool selected) {
      return InkWell(
        onTap: () => onChanged(label),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryDark : AppTheme.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppTheme.darkAzure,
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        pill('Yes', value == 'Yes'),
        const SizedBox(width: 8),
        pill('No', value == 'No'),
      ],
    );
  }

  Widget _grid3(List<Widget> children) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < children.length; i++) ...[
          Expanded(child: children[i]),
          if (i < children.length - 1) const SizedBox(width: 16),
        ]
      ],
    );
  }

  Widget _statTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label),
          Text(
            value,
            style: GoogleFonts.robotoMono(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityCard({
    required IconData icon,
    required String title,
    required List<Widget> fields,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppTheme.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (int i = 0; i < fields.length; i++) ...[
                Expanded(child: fields[i]),
                if (i < fields.length - 1) const SizedBox(width: 16),
              ]
            ],
          ),
        ],
      ),
    );
  }

  // --- Build the form sections ---
  Widget _buildPersonalSection() {
    return _buildSectionCard(
      title: 'Personal Information',
      icon: Icons.description_outlined,
      child: Column(
        children: [
          _grid3([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('PHONE NUMBER'),
                _textField(_phone, type: TextInputType.phone),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('EMAIL ADDRESS'),
                _textField(_email, type: TextInputType.emailAddress),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('HOME ADDRESS'),
                _textField(_address),
              ],
            ),
          ]),
          const SizedBox(height: 16),
          _grid3([
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('GENDER'),
                _dropdownField<String>(
                  value: _gender,
                  items: const ['Male', 'Female', 'Other', 'Prefer not to say'],
                  onChanged: (v) => setState(() => _gender = v),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('DATE OF BIRTH'),
                _textField(_dob! == '' ? TextEditingController() : _setDobController(),
                    hint: 'MM/DD/YYYY', type: TextInputType.datetime),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('PROFESSION'),
                _textField(_profession),
              ],
            ),
          ]),
        ],
      ),
    );
  }

  TextEditingController _setDobController() {
    final c = TextEditingController(text: _dob);
    return c;
  }

  Widget _buildHealthSection() {
    return _buildSectionCard(
      title: 'Health Details',
      icon: Icons.monitor_heart_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 stat tiles row
          Row(
            children: [
              Expanded(child: _statTile('WEIGHT (KG)', _weight.text)),
              const SizedBox(width: 12),
              Expanded(child: _statTile('HEIGHT (CM)', _height.text)),
              const SizedBox(width: 12),
              Expanded(child: _statTile('BMI (AUTO-CALC)', '24.3')),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('BLOOD GROUP'),
                    _dropdownField<String>(
                      value: _bloodGroup,
                      items: const ['A Positive', 'A Negative', 'B Positive', 'B Negative', 'O Positive', 'O Negative', 'AB Positive', 'AB Negative'],
                      onChanged: (v) => setState(() => _bloodGroup = v),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Eating prefs + medical records
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('EATING PREFERENCES'),
                    _textField(_eatingPrefs),
                    const SizedBox(height: 16),
                    _fieldLabel('LAST PERIOD DATE'),
                    _textField(_lastPeriod, type: TextInputType.datetime),
                    const SizedBox(height: 16),
                    _fieldLabel('CURRENT MEDICATION'),
                    _textField(_medication, hint: 'List current medications...'),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('MEDICAL RECORDS'),
                    TextField(
                      controller: _medicalRecords,
                      maxLines: 6,
                      style: GoogleFonts.roboto(fontSize: 15, color: AppTheme.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Enter clinical findings or notes...',
                        hintStyle: GoogleFonts.roboto(color: AppTheme.darkAzure.withValues(alpha: 0.4)),
                        filled: true,
                        fillColor: AppTheme.surfaceContainer.withValues(alpha: 0.5),
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.1)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppTheme.darkAzure.withValues(alpha: 0.15)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.attach_file, size: 16),
                        label: const Text('Attach Files'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryDark,
                          foregroundColor: Colors.white,
                          elevation: 3,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          textStyle: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Lifestyle profile + dietary constraints
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIFESTYLE PROFILE',
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppTheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.smoke_free, size: 18, color: AppTheme.darkAzure),
                                  const SizedBox(width: 8),
                                  Text('Smoker',
                                      style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.onSurface)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _yesNoToggle(
                                value: _smoker,
                                onChanged: (v) => setState(() => _smoker = v),
                              ),
                              const SizedBox(height: 8),
                              _fieldLabel('FREQUENCY'),
                              _textField(_smokerFreq),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.local_bar_outlined, size: 18, color: AppTheme.darkAzure),
                                  const SizedBox(width: 8),
                                  Text('Drinker',
                                      style: GoogleFonts.quicksand(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.onSurface)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _yesNoToggle(
                                value: _drinker,
                                onChanged: (v) => setState(() => _drinker = v),
                              ),
                              const SizedBox(height: 8),
                              _fieldLabel('FREQUENCY'),
                              _textField(_drinkerFreq),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DIETARY CONSTRAINTS',
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppTheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _fieldLabel('FOOD PREFERENCES'),
                    _textField(_foodPrefs),
                    const SizedBox(height: 16),
                    _fieldLabel('FOOD EXCLUSIONS'),
                    _textField(_foodExclusions),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Activity: Daily Walk + Regular Exercise
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _activityCard(
                  icon: Icons.directions_walk,
                  title: 'Daily Walk',
                  fields: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('FREQUENCY'),
                        _textField(_walkFreq),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('DURATION'),
                        _textField(_walkDuration),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _activityCard(
                  icon: Icons.fitness_center,
                  title: 'Regular Exercise',
                  fields: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('FREQUENCY'),
                        _textField(_exerciseFreq),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('TYPE'),
                        _textField(_exerciseType),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState?.validate() ?? true) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile saved (preview only)')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              elevation: 3,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              textStyle: GoogleFonts.quicksand(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text('Save and Continue'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if(auth.status != AuthStatus.authenticated || auth.currentUser == null){
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      backgroundColor: AppTheme.warmSand,
      appBar: _buildAppBar(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStepRail(),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildProfileHeader(),
                    _buildPersonalSection(),
                    _buildHealthSection(),
                    _buildFooter(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}