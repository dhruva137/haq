import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:haq/app/theme.dart';

class UnionDashboardScreen extends StatelessWidget {
  const UnionDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("UNION COMMAND")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMetricsGrid(),
              const SizedBox(height: 32),
              Text("PLATFORM BREAKDOWN", style: GoogleFonts.bebasNeue(fontSize: 20)),
              const SizedBox(height: 16),
              _buildPlatformBar("Zomato", 34, 0.8),
              _buildPlatformBar("Swiggy", 12, 0.4),
              _buildPlatformBar("Uber", 8, 0.2),
              const SizedBox(height: 32),
              Text("LIVE CASES", style: GoogleFonts.bebasNeue(fontSize: 20)),
              _buildCaseRow("Worker #047", "Zomato", "9 Days", Colors.orange),
              _buildCaseRow("Worker #112", "Swiggy", "2 Days", Colors.red),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _statCard("47", "CASES"),
        _statCard("12", "RESOLVED"),
        _statCard("₹84K", "PENDING"),
        _statCard("92%", "SUCCESS"),
      ],
    );
  }

  Widget _statCard(String val, String label) {
    return Card(
      color: HaqTheme.bgElevated,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(val, style: GoogleFonts.bebasNeue(fontSize: 32, color: HaqTheme.accentPrimary)),
          Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: HaqTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildPlatformBar(String label, int count, double widthFactor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label ($count)", style: GoogleFonts.dmSans(fontSize: 12)),
          FractionallySizedBox(
            widthFactor: widthFactor,
            child: Container(height: 8, color: HaqTheme.accentPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildCaseRow(String name, String platform, String time, Color timeColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text(name, style: GoogleFonts.dmSans()),
          const Spacer(),
          Text(platform, style: const TextStyle(fontSize: 10)),
          const SizedBox(width: 16),
          Text(time, style: GoogleFonts.bebasNeue(color: timeColor)),
        ],
      ),
    );
  }
}
