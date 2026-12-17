import 'package:flutter/material.dart';
import '../../core/routes.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool cropInfo = true;
  bool appUpdates = true;
  bool systemAlerts = false;
  bool dataPrivacy = false;

  String selectedLanguage = "English";
  String selectedCountry = "India";
  String temperatureUnit = "C"; // C or F

  final Color primaryGreen = const Color(0xFF1F8F5F);
  final Color bgColor = const Color(0xFFF7F9F7);

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 6, top: 20),
      child: Text(
        title,
        style: TextStyle(
          color: primaryGreen,
          fontWeight: FontWeight.w600,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget cardContainer(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget arrowTile({
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
    );
  }

  Widget switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SwitchListTile(
      activeThumbColor: Colors.white,
      activeTrackColor: primaryGreen,
      value: value,
      onChanged: onChanged,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
    );
  }

  Widget temperatureSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Temperature Units",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 4),
                Text(
                  "Current: Celsius",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F3F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => temperatureUnit = "C"),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: temperatureUnit == "C"
                            ? primaryGreen
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "°C",
                        style: TextStyle(
                          color: temperatureUnit == "C"
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => temperatureUnit = "F"),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: temperatureUnit == "F"
                            ? primaryGreen
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "°F",
                        style: TextStyle(
                          color: temperatureUnit == "F"
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Settings",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GENERAL
            sectionTitle("GENERAL"),
            cardContainer([
              arrowTile(
                title: "Language",
                subtitle: selectedLanguage,
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.language);
                },
              ),
              const Divider(height: 1),
              arrowTile(
                title: "Country",
                subtitle: selectedCountry,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text("India"),
                          onTap: () {
                            setState(() => selectedCountry = "India");
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          title: const Text("USA"),
                          onTap: () {
                            setState(() => selectedCountry = "USA");
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ]),

            // NOTIFICATIONS
            sectionTitle("NOTIFICATIONS"),
            cardContainer([
              switchTile(
                title: "Crop Information",
                subtitle: "Daily diagnosis reminders",
                value: cropInfo,
                onChanged: (v) => setState(() => cropInfo = v),
              ),
              switchTile(
                title: "App Updates",
                subtitle: "New features and improvements",
                value: appUpdates,
                onChanged: (v) => setState(() => appUpdates = v),
              ),
              switchTile(
                title: "System Alerts",
                subtitle: "Important security notices",
                value: systemAlerts,
                onChanged: (v) => setState(() => systemAlerts = v),
              ),
            ]),

            // WEATHER
            sectionTitle("WEATHER"),
            temperatureSelector(),

            // OTHER
            sectionTitle("OTHER"),
            cardContainer([
              switchTile(
                title: "Data Privacy",
                subtitle: "Allow anonymous data collection",
                value: dataPrivacy,
                onChanged: (v) => setState(() => dataPrivacy = v),
              ),
              const Divider(height: 1),
              arrowTile(
                title: "Open Source Licenses",
                subtitle: "View third-party software details",
                onTap: () {
                  showLicensePage(
                    context: context,
                    applicationName: "Krishi Vision",
                    applicationVersion: "1.0.0",
                  );
                },
              ),
            ]),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
