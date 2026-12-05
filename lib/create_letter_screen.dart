
import 'package:flutter/material.dart';
import 'letter_preview_screen.dart';

class CreateLetterScreen extends StatefulWidget {
  const CreateLetterScreen({super.key});

  @override
  State<CreateLetterScreen> createState() =>
      _CreateLetterScreenState();
}

class _CreateLetterScreenState extends State<CreateLetterScreen> {
  final TextEditingController toController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController rollController = TextEditingController();
  final TextEditingController departmentController =
  TextEditingController();
  final TextEditingController subjectController =
  TextEditingController();
  final TextEditingController purposeController =
  TextEditingController();

  final List<String> toSuggestions = [
    'The Principal',
    'The Head of the Department',
    'Academic Co-ordinator',
    'Class Advisor',
    'Tutor',
  ];

  final List<String> departmentSuggestions = [
    'Computer Science and Engineering',
    'Information Technology',
    'Artificial Intelligence and Data Science',
    'Artificial Intelligence and Machine Learning',
    'Electronics and Communication Engineering',
    'Electrical and Electronics Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Biotechnology',
    'Chemical Engineering',
  ];

  final List<String> rollSuggestions = ['7181'];

  // Reusable input field.
  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    List<String>? suggestions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(15),

            suffixIcon: suggestions != null
                ? PopupMenuButton<String>(
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF3457D5),
                size: 28,
              ),
              tooltip: 'View suggestions',
              onSelected: (value) {
                controller.text = value;
                controller.selection =
                    TextSelection.collapsed(
                      offset: controller.text.length,
                    );
              },
              itemBuilder: (context) {
                return suggestions.map((option) {
                  return PopupMenuItem<String>(
                    value: option,
                    child: Text(option),
                  );
                }).toList();
              },
            )
                : null,

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFE0E3EB),
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF3457D5),
                width: 1.5,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  // Generate letter.
  void generateLetter() {
    if (toController.text.trim().isEmpty ||
        nameController.text.trim().isEmpty ||
        rollController.text.trim().isEmpty ||
        departmentController.text.trim().isEmpty ||
        subjectController.text.trim().isEmpty ||
        purposeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all the fields'),
        ),
      );
      return;
    }

    if (!rollController.text.trim().startsWith('7181')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Roll number must start with 7181'),
        ),
      );
      return;
    }

    // Prepare From section using separate name and department.
    final fromDetails =
        '${nameController.text.trim()} '
        '[${rollController.text.trim()}]\n\n'
        'B.Tech ${departmentController.text.trim()}\n\n'
        'Sri Ramakrishna Engineering College\n\n'
        'Vattamalaipalayam - Coimbatore.';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LetterPreviewScreen(
          to: toController.text.trim(),
          from: fromDetails,
          rollNumber: rollController.text.trim(),
          subject: subjectController.text.trim(),
          purpose: purposeController.text.trim(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    toController.dispose();
    nameController.dispose();
    rollController.dispose();
    departmentController.dispose();
    subjectController.dispose();
    purposeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      appBar: AppBar(
        title: const Text(
          'Create New Letter',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF7F8FC),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Let\'s get started!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Enter a few details. LETTRA will take care of the wording.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 28),

            // To field.
            inputField(
              label: 'To',
              hint: 'Enter or select receiver designation',
              controller: toController,
              suggestions: toSuggestions,
            ),

            // Name field.
            inputField(
              label: 'Name',
              hint: 'Enter your full name',
              controller: nameController,
            ),

            // Roll number field.
            inputField(
              label: 'Roll Number',
              hint: 'Example: 71811234567',
              controller: rollController,
              suggestions: rollSuggestions,
            ),

            // Department dropdown.
            inputField(
              label: 'Department',
              hint: 'Select your department',
              controller: departmentController,
              suggestions: departmentSuggestions,
            ),

            // Subject field.
            inputField(
              label: 'Subject',
              hint: 'Enter the subject of your letter',
              controller: subjectController,
            ),

            // Purpose field.
            inputField(
              label: 'What is this letter for?',
              hint: 'Explain your purpose using simple words or keywords...',
              controller: purposeController,
              maxLines: 5,
            ),

            const SizedBox(height: 5),

            // Generate button.
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: generateLetter,
                icon: const Icon(Icons.auto_awesome),
                label: const Text(
                  'Generate Letter with AI',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3457D5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
