import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_language.dart';

class SelectLanguageScreen extends StatefulWidget {
  const SelectLanguageScreen({super.key});

  @override
  State<SelectLanguageScreen> createState() => _SelectLanguageScreenState();
}

class _SelectLanguageScreenState extends State<SelectLanguageScreen> {
  String selectedLanguageCode = "en";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    selectedLanguageCode =
        Provider.of<AppLanguage>(context, listen: false).locale.languageCode;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAF9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Select Language",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            languageTile(
              code: "en",
              title: "English",
              subtitle: "English",
              icon: Icons.language,
            ),
            languageTile(
              code: "hi",
              title: "Hindi",
              subtitle: "हिन्दी",
              icon: Icons.translate,
            ),
            languageTile(
              code: "mr",
              title: "Marathi",
              subtitle: "मराठी",
              icon: Icons.translate,
            ),
            languageTile(
              code: "te",
              title: "Telugu",
              subtitle: "తెలుగు",
              icon: Icons.translate,
            ),
            languageTile(
              code: "ta",
              title: "Tamil",
              subtitle: "தமிழ்",
              icon: Icons.translate,
            ),
            languageTile(
              code: "bn",
              title: "Bengali",
              subtitle: "বাংলা",
              icon: Icons.translate,
            ),

            const Spacer(),

            // SAVE BUTTON
            GestureDetector(
              onTap: () {
                Provider.of<AppLanguage>(context, listen: false)
                    .changeLanguage((selectedLanguageCode));

                Navigator.pop(context);
              },
              child: Container(
                height: 55,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F8F5F),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Center(
                  child: Text(
                    "Save Language",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget languageTile({
    required String code,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    bool isSelected = selectedLanguageCode == code;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLanguageCode = code;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF1F8F5F) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFFE9F5EE),
              child: Icon(icon, color: const Color(0xFF1F8F5F)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle,
                  color: Color(0xFF1F8F5F), size: 22),
          ],
        ),
      ),
    );
  }
}
