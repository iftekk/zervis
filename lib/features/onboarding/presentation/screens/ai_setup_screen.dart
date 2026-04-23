import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:zervis/features/onboarding/domain/models/profile_models.dart';
import 'ai_intro_screen.dart';

class AiSetupScreen extends StatefulWidget {
  final UserProfile userProfile;
  const AiSetupScreen({super.key, required this.userProfile});

  @override
  State<AiSetupScreen> createState() => _AiSetupScreenState();
}

class _AiSetupScreenState extends State<AiSetupScreen> {
  final _aiFullNameController = TextEditingController();
  final _aiNicknameController = TextEditingController(text: 'Max 8 letters');
  String _selectedAiGender = 'Select';
  String _selectedNature = 'Friend'; // Default

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // AI Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF1F1242),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome, color: AppColors.accentPurple, size: 48),
              ),
              const SizedBox(height: 32),
              const Text(
                'Design Your AI',
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "How do you want me to be?",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 40),
              
              _buildInputLabel('AI Full Name'),
              _buildTextField(_aiFullNameController, 'e.g. Inori Yuzuriha'),
              const SizedBox(height: 24),
              
              Row(
                children: [
                   Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputLabel('Nickname', important: true),
                        _buildTextField(_aiNicknameController, 'Nickname', maxLength: 8),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputLabel('AI Gender'),
                        _buildAiGenderDropdown(),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Nature Selection', style: TextStyle(color: AppColors.textTertiary, fontSize: 14)),
              ),
              const SizedBox(height: 16),
              
              _buildNatureCard(
                'Like a Friend',
                'Casual, supportive, and empathetic',
                Icons.favorite_outline,
                'Friend',
              ),
              const SizedBox(height: 16),
              _buildNatureCard(
                'Like a Mentor',
                'Professional, guiding, and structured',
                Icons.school_outlined,
                'Mentor',
              ),
              
              const SizedBox(height: 48),
              
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4C00C7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Continue', style: TextStyle(color: Colors.white, fontSize: 18)),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label, {bool important = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textTertiary, fontSize: 14)),
          if (important) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accentPurple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('Important', style: TextStyle(color: AppColors.accentPurple, fontSize: 10)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int? maxLength}) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        counterText: "",
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white10),
        ),
      ),
    );
  }

  Widget _buildAiGenderDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedAiGender == 'Select' ? null : _selectedAiGender,
          hint: const Text('Select', style: TextStyle(color: Colors.white24)),
          dropdownColor: const Color(0xFF16162E),
          items: ['Male', 'Female', 'Other'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value, style: const TextStyle(color: Colors.white)),
            );
          }).toList(),
          onChanged: (val) => setState(() => _selectedAiGender = val!),
        ),
      ),
    );
  }

  Widget _buildNatureCard(String title, String desc, IconData icon, String value) {
    bool isSelected = _selectedNature == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedNature = value),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.05),
          border: Border.all(color: isSelected ? AppColors.accentPurple : Colors.white10, width: 2),
          borderRadius: BorderRadius.circular(20),
          gradient: isSelected ? AppColors.mainGradient : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(desc, style: const TextStyle(color: AppColors.textTertiary, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onContinue() {
    if (_aiFullNameController.text.isEmpty || _selectedAiGender == 'Select') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please name your AI')));
        return;
    }

    final aiProfile = AiProfile(
      fullName: _aiFullNameController.text,
      nickname: _aiNicknameController.text == 'Max 8 letters' ? _aiFullNameController.text : _aiNicknameController.text,
      gender: _selectedAiGender,
      nature: _selectedNature,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AiIntroScreen(
          userProfile: widget.userProfile,
          aiProfile: aiProfile,
        ),
      ),
    );
  }
}
