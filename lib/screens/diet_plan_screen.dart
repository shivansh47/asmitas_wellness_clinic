import 'package:diet_cure/core/models/app_user.dart';
import 'package:diet_cure/core/services/diet_plan_services.dart';
import 'package:diet_cure/core/services/user_service.dart';
import 'package:diet_cure/core/services/onboarding_service.dart';
import 'package:diet_cure/core/providers/auth_provider.dart';
import 'package:diet_cure/screens/login_screen.dart';
import 'package:diet_cure/shared/global.dart';
import 'package:diet_cure/utils/app_styles.dart';
import 'package:diet_cure/widgets/activity_card.dart';
import 'package:diet_cure/widgets/meal_slot_field.dart';

import 'package:firebase_storage/firebase_storage.dart';

import 'dart:io';

import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:intl/intl.dart';

import 'package:file_picker/file_picker.dart';

import 'package:provider/provider.dart';

class DietPlanScreen extends StatefulWidget {
  final String? uid;
  const DietPlanScreen({super.key, this.uid});

  @override
  State<DietPlanScreen> createState() => _DietPlanScreenState();
}

class _DietPlanScreenState extends State<DietPlanScreen> {
  bool _isLoading = true;
  bool _isEditable = false;
  final _formKey = GlobalKey<FormState>();
  late final AuthProvider auth;

  late final TextEditingController _earlyMorning;
  late final TextEditingController _breakfast;
  late final TextEditingController _midMorning;
  late final TextEditingController _lunch;
  late final TextEditingController _evening;
  late final TextEditingController _midEvening;
  late final TextEditingController _dinner;
  late final TextEditingController _postDinner;
  late final TextEditingController _waterIntake;
  late final TextEditingController _oilType;
  late final TextEditingController _milkIntake;

  int _waterGlasses = 0;
  int _milkGlasses = 0;

  String _dietType = 'vegetarian';

  @override
  void initState() {
    super.initState();
    auth = context.read<AuthProvider>();

    _earlyMorning = TextEditingController();
    _breakfast = TextEditingController();
    _midMorning = TextEditingController();
    _lunch = TextEditingController();
    _evening = TextEditingController();
    _midEvening = TextEditingController();
    _dinner = TextEditingController();
    _postDinner = TextEditingController();
    _waterIntake = TextEditingController();
    _oilType = TextEditingController();
    _milkIntake = TextEditingController();

    _checkEditableStatus(widget.uid ?? auth.currentUser!.uid);

    if(widget.uid != null){
      _loadExistingPlan(widget.uid!);
    }
    setState(() => _isLoading = false);

    context.read<AuthProvider>().addListener(() {
      if(!mounted) return;
      if(context.read<AuthProvider>().currentUser == null){
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
      }
    });
  }

  @override
  void dispose() {
    _earlyMorning.dispose();
    _breakfast.dispose();
    _midMorning.dispose();
    _lunch.dispose();
    _evening.dispose();
    _midEvening.dispose();
    _dinner.dispose();
    _postDinner.dispose();
    _waterIntake.dispose();
    _milkIntake.dispose();
    _oilType.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if(auth.status != AuthStatus.authenticated || auth.currentUser == null || _isLoading){
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    logger.d('User Role = ${auth.currentUser?.role}');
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
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildProfileHeader(),
                    const SizedBox(height: 12),
                    _buildSectionCard(
                      title: 'Diet Plan', 
                      icon: Icons.restaurant_menu, 
                      child: _buildDietPlanCard()
                    ),
                    const SizedBox(height: 32),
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

  Future<void> _loadExistingPlan(String uid) async {
    final doc = await DietPlanServices().getLatestDietPlan(uid);
    if(doc != null && mounted){
      final data = doc.data()!;
      final meals = Map<String, dynamic>.from(data['meals']);
      setState(() {
        _earlyMorning.text = meals['earlyMorning'] ?? '';
        _breakfast.text = meals['breakfast'] ?? '';
        _midMorning.text = meals['midMorning'] ?? '';
        _lunch.text = meals['lunch'] ?? '';
        _midEvening.text = meals['midEvening'] ?? '';
        _evening.text = meals['evening'] ?? '';
        _dinner.text = meals['dinner'] ?? '';
        _postDinner.text = meals['postDinner'] ?? '';
        _waterGlasses = int.tryParse(meals['waterIntake'] ?? '0') ?? 0;
        _milkGlasses = int.tryParse(meals['milkIntake'] ?? '0') ?? 0;
        _oilType = meals['oilType'] ?? '';
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveInitialDietPlan() async {
    final meals = {
      'earlyMorning': _earlyMorning.text,
      'breakfast': _breakfast.text,
      'midMorning': _midMorning.text,
      'lunch': _lunch.text,
      'evening': _evening.text,
      'midEvening': _midEvening.text,
      'dinner': _dinner.text,
      'postDinner': _postDinner.text,
      'waterIntake': _waterIntake.toString(),
      'oilType': _oilType.text,
      'milkIntake': _milkGlasses.toString()
    };

    await DietPlanServices().saveInitialDietPlan(
      uid: auth.currentUser!.uid, 
      meals: meals
    );

    if(mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diet Plan Saved!'))
      );
    }
  }

  Future<void> _saveDietitianVersion(String clientUid, String dieitianUid) async {
    final meals = {
      'earlyMorning': _earlyMorning.text,
      'breakfast': _breakfast.text,
      'midMorning': _midMorning.text,
      'lunch': _lunch.text,
      'evening': _evening.text,
      'midEvening': _midEvening.text,
      'dinner': _dinner.text,
      'postDinner': _postDinner.text,
      'waterIntake': _waterIntake.toString(),
      'oilType': _oilType.text,
      'milkIntake': _milkGlasses.toString()
    };

    await DietPlanServices().saveDietPlanVersion(
      uid: clientUid,
      meals: meals,
      createdByUid: dieitianUid
    );
  }

  Future<void> _checkEditableStatus(String uid) async {
    if(auth.currentUser?.role == UserRole.dietitian) {
      setState(() => _isEditable = true);
      return;
    }

    final doc = await DietPlanServices().getLatestDietPlan(uid);
    setState(() {
      _isEditable = true;
      _isLoading = false;
    });
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.primary,
      elevation: 4,
      shadowColor: AppTheme.onSurface.withValues(alpha: 0.1),
      title: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Image(
              image: const AssetImage('assets/images/lockups/19.png'),
              height: 90,
            )
          ),
          const SizedBox(width: 45),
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

  Widget _buildProfileHeader() {
    final targetUid = widget.uid ?? auth.currentUser!.uid;
    
    return StreamBuilder<AppUser?>(
      stream: UserService().streamUser(targetUid), 
      builder: (context, snapshot){
        final user = snapshot.data;
        final photoUrl = user?.photoUrl;
        final displayName = user?.displayName ?? 'Unkown';
        final clientID = user?.clientID ?? '';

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
                  child: photoUrl != null ? Image.network(photoUrl, fit: BoxFit.cover) : const Icon(Icons.person, size: 56, color: AppTheme.darkAzure),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: GoogleFonts.quicksand(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildHeaderField('CLIENT ID', clientID),
                        const SizedBox(width: 32),
                        _buildHeaderField('ENROLLMENT STATUS', '● Active Protocol', statusColor: AppTheme.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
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

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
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
                  fontSize: 32,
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

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: GoogleFonts.roboto(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: AppTheme.onSurface.withValues(alpha: 0.6),
        ),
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
            onPressed: widget.uid == null ? () => _saveInitialDietPlan : () => _saveDietitianVersion(widget.uid!, auth.currentUser!.uid),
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
                Text('Save Diet Plan'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDietToggle() {
    return Row(
      children: [
        _dietPill('Vegetarian', 'vegetarian'),
        const SizedBox(width: 12),
        _dietPill('Non-Vegetarian', 'non_vegetarian')
      ],
    );
  }

  Widget _dietPill(String label, String value) {
    final selected = _dietType == value;
    return InkWell(
      onTap: () => setState(() => _dietType = value),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.surfaceContainer,
          borderRadius: BorderRadius.circular(20)
        ),
        child: Text(
          label,
          style: GoogleFonts.roboto(
            color: selected ? Colors.white : AppTheme.darkAzure,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500
          ),
        ),
      ),
    );
  }

  Widget _buildMealGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _mealSlot(_earlyMorning, 'Early Morning'),
        const SizedBox(height: 16),
        _mealSlot(_breakfast, 'Breakfast'),
        const SizedBox(height: 16),
        _mealSlot(_midMorning, 'Mid Morning'),
        const SizedBox(height: 16),
        _mealSlot(_lunch, 'Lunch'),
        const SizedBox(height: 16),
        _mealSlot(_evening, 'Evening'),
        const SizedBox(height: 16),
        _mealSlot(_midEvening, 'Mid Evening'),
        const SizedBox(height: 16),
        _mealSlot(_dinner, 'Dinner'),
        const SizedBox(height: 16),
        _mealSlot(_postDinner, 'Post Dinner'),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _counterTile({
    required String label,
    required int value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    bool enabled = true
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.darkAzure.withValues(alpha: 0.15))
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.only(bottom: 12),
            child: Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: AppTheme.onSurface.withValues(alpha: 0.6)
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: AppTheme.darkAzure
                ),
                child: IconButton(
                  icon: const Icon(Icons.remove, size: 20, color: Colors.white),
                  onPressed: enabled ? onDecrement : null,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                  iconSize: 20,
                ),
              ),
              const SizedBox(width: 10),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.darkAzure.withValues(alpha: 0.2),),
                ),
                child: Text(
                  value.toString(),
                  style: GoogleFonts.robotoMono(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: AppTheme.darkAzure
                ),
                child: IconButton(
                  icon: const Icon(Icons.add, size: 20, color: Colors.white),
                  onPressed: enabled ? onIncrement : null,
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                  iconSize: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _editableStatTile({
    required String label, 
    required TextEditingController controller,
    String? hint,
    bool enabled = true
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: AppTheme.onSurface.withValues(alpha: 0.6)
            ),
          ),
        ),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: GoogleFonts.robotoMono(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: enabled ? AppTheme.onSurface : AppTheme.onSurface.withValues(alpha: 0.4)
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Colors.transparent,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
            hintText: hint,
            hintStyle: GoogleFonts.robotoMono(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              color: AppTheme.darkAzure.withValues(alpha: 0.3)
            )
          ),
        )
      ],
    );
  }

  Widget _buildDietPlanCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDietToggle(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ActivityCard(
                icon: Icons.local_drink, 
                title: 'WATER INTAKE', 
                fields: [
                  _counterTile(
                    label: 'Glasses per day', 
                    value: _waterGlasses, 
                    onDecrement: () {if(_isEditable && _waterGlasses > 0) setState(() => _waterGlasses--);}, 
                    onIncrement: () {if(_isEditable) setState(() => _waterGlasses++);}
                  )
                ]
              )
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ActivityCard(
                icon: Icons.local_drink, 
                title: 'TYPES OF OIL', 
                fields: [
                  _editableStatTile(
                    label: 'Type of Oil', 
                    controller: _oilType,
                    hint: 'e.g. Mustard, Olive',
                    enabled: _isEditable
                  )
                ]
              )
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ActivityCard(
                icon: Icons.local_drink, 
                title: 'MILK INTAKE', 
                fields: [
                  _counterTile(
                    label: 'Glasses per day', 
                    value: _milkGlasses, 
                    onDecrement: () {if(_isEditable && _milkGlasses > 0) setState(() => _milkGlasses--);}, 
                    onIncrement: () {if(_isEditable) setState(() => _milkGlasses++);}
                  )
                ]
              )
            ),
          ],
        ),
        const SizedBox(width: 16),
        _buildMealGrid()
      ],
    );
  }

  Widget _mealSlot(TextEditingController controller, String label){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        MealSlotField(
          label: label,
          mealType: _mealTypeForSlot(label),
          dietType: _dietType ,
          controller: controller,
          enabled: _isEditable,
        )
      ],
    );
  }

  String _mealTypeForSlot(String label) {
    switch (label) {
      case 'Breakfast' : return 'breakfast';
      case 'Lunch' : return 'lunch';
      case 'Dinner' : return 'dinner';
      default : return 'snacks';  
    }
  }
}