import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutDeveloperPage extends StatelessWidget {
  const AboutDeveloperPage({super.key});

  Future<void> _openUrl(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kSmartSurface.withValues(alpha: 0.9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: kTextPrimary),
          onPressed: () {
            AppHaptics.tap();
            Navigator.pop(context);
          },
        ),
        title: Text(
          "About Developer",
          style: GoogleFonts.josefinSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
        centerTitle: true,
        shape: Border(
          bottom: BorderSide(color: kSmartBorderSubtle, width: 0.8),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [kSmartPrimary, kSmartSecondary]),
                border: Border.all(color: kSmartPrimary.withValues(alpha: 0.4), width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: ClipOval(
                child: Image.asset(
                  'assets/icons/Onkar_Proff.png',
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(
                    child: Text(
                      'OG',
                      style: GoogleFonts.josefinSans(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Onkar Gaikwad',
              style: GoogleFonts.josefinSans(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Developer · AI Student',
              style: GoogleFonts.josefinSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: kTextSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: kSmartPrimarySoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: kSmartPrimary.withValues(alpha: 0.35)),
              ),
              child: Text(
                'IIT Gandhinagar',
                style: GoogleFonts.josefinSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: kPrimary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SkeuoCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A little about me',
                    style: GoogleFonts.josefinSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Hey! I'm Onkar 👋\n\n"
                    "I'm an AI student at IIT Gandhinagar who loves building apps, experimenting with new technologies, and turning ideas into real-world tools.\n\n"
                    "I enjoy working with AI, mobile and web development, and built AnvX (Agricultural Network for Visionary eXploration) to help orchard farmers with live disease detection, market rates, and smart schedules.\n\n"
                    "Thanks for using AnvX! ❤️",
                    style: GoogleFonts.josefinSans(
                      fontSize: 13.5,
                      height: 1.5,
                      color: kTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  ListTile(
                    onTap: () => _openUrl('https://astronkar.in'),
                    leading: Icon(Icons.language_rounded, color: kPrimary),
                    title: Text(
                      'Portfolio & Projects',
                      style: GoogleFonts.josefinSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'astronkar.in',
                      style: GoogleFonts.josefinSans(fontSize: 12, color: kTextSecondary),
                    ),
                    trailing: Icon(Icons.open_in_new_rounded, size: 17, color: kTextSecondary),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      await Clipboard.setData(
                        const ClipboardData(text: 'onkargaikwad3319@gmail.com'),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: kSmartSurface,
                          content: Text(
                            'Developer email copied!',
                            style: GoogleFonts.josefinSans(color: kTextPrimary),
                          ),
                        ),
                      );
                    },
                    leading: Icon(Icons.email_outlined, color: kPrimary),
                    title: Text(
                      'Contact Email',
                      style: GoogleFonts.josefinSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'onkargaikwad3319@gmail.com',
                      style: GoogleFonts.josefinSans(fontSize: 12, color: kTextSecondary),
                    ),
                    trailing: Icon(Icons.copy_rounded, size: 17, color: kTextSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
