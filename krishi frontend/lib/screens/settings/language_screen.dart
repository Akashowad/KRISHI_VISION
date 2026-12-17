import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_language.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late String selectedCode;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppLanguage>(context, listen: false);
    selectedCode = provider.locale.languageCode;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAF9),
      appBar: AppBar(
        title: const Text("Select Language"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _languageTile(
              title: "English",
              subtitle: "English",
              code: "en",
            ),
            _languageTile(
              title: "Hindi",
              subtitle: "हिंदी",
              code: "hi",
            ),
            _languageTile(
              title: "Marathi",
              subtitle: "मराठी",
              code: "mr",
            ),
            _languageTile(
              title: "Telugu",
              subtitle: "తెలుగు",
              code: "te",
            ),
            _languageTile(
              title: "Tamil",
              subtitle: "தமிழ்",
              code: "ta",
            ),
            _languageTile(
              title: "Bengali",
              subtitle: "বাংলা",
              code: "bn",
            ),
            const Spacer(),

            // SAVE BUTTON
            GestureDetector(
              onTap: () {
                final languageProvider =
                    Provider.of<AppLanguage>(context, listen: false);

                languageProvider.changeLanguage((selectedCode));

                Navigator.pop(context);
              },
              child: Container(
                height: 55,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: const Color(0xFF22C55E),
                ),
                child: const Center(
                  child: Text(
                    "Save Language",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageTile({
    required String title,
    required String subtitle,
    required String code,
  }) {
    final bool isSelected = selectedCode == code;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCode = code;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF22C55E) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFDFF5EA),
              child: Text(
                title[0],
                style: const TextStyle(
                  color: Color(0xFF22C55E),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFF22C55E)),
          ],
        ),
      ),
    );
  }
}
