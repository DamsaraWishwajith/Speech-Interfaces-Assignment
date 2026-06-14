import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyHelpScreen extends StatelessWidget {
  const EmergencyHelpScreen({super.key});

  // ── Sri Lankan Emergency Data ──────────────────────────────
  static const _categories = [
    _EmergencyCategory(
      label: 'Mental Health & Suicide Prevention',
      icon: Icons.psychology_outlined,
      color: Color(0xFF7E57C2),
      contacts: [
        _EmergencyContact(
          name: 'Sumithrayo (Suicide Prevention)',
          number: '0112696666',
          display: '011 269 6666',
          note: '24/7 crisis counselling',
        ),
        _EmergencyContact(
          name: 'CCCline Mental Health',
          number: '1333',
          display: '1333',
          note: 'Free mental health helpline',
        ),
        _EmergencyContact(
          name: 'Shanthi Maargam Helpline',
          number: '0800888788',
          display: '0800 888 788',
          note: 'Free counselling service',
        ),
        _EmergencyContact(
          name: 'National Mental Health Helpline',
          number: '1926',
          display: '1926',
          note: 'Government mental health line',
        ),
      ],
    ),
    _EmergencyCategory(
      label: 'Police & Security',
      icon: Icons.local_police_outlined,
      color: Color(0xFF1565C0),
      contacts: [
        _EmergencyContact(
          name: 'Police Emergency',
          number: '119',
          display: '119',
          note: 'National police emergency',
        ),
        _EmergencyContact(
          name: 'Police Headquarters',
          number: '0112421111',
          display: '011 242 1111',
          note: 'Sri Lanka Police HQ',
        ),
        _EmergencyContact(
          name: 'Tourism Police',
          number: '1912',
          display: '1912',
          note: 'Tourist assistance & safety',
        ),
        _EmergencyContact(
          name: 'Traffic Police',
          number: '0112433333',
          display: '011 243 3333',
          note: 'Road accidents & traffic',
        ),
      ],
    ),
    _EmergencyCategory(
      label: 'Medical & Ambulance',
      icon: Icons.local_hospital_outlined,
      color: Color(0xFFEF5350),
      contacts: [
        _EmergencyContact(
          name: 'Ambulance (Suwa Seriya)',
          number: '1990',
          display: '1990',
          note: 'Free ambulance service',
        ),
        _EmergencyContact(
          name: 'Government Ambulance',
          number: '110',
          display: '110',
          note: 'Emergency ambulance',
        ),
        _EmergencyContact(
          name: 'National Hospital Colombo',
          number: '0112691111',
          display: '011 269 1111',
          note: 'Largest govt. hospital',
        ),
        _EmergencyContact(
          name: 'Lady Ridgeway (Children)',
          number: '0112693711',
          display: '011 269 3711',
          note: "Children's hospital Colombo",
        ),
        _EmergencyContact(
          name: 'Poison Information Centre',
          number: '0112686143',
          display: '011 268 6143',
          note: 'Poisoning emergencies',
        ),
      ],
    ),
    _EmergencyCategory(
      label: 'Fire & Disaster',
      icon: Icons.local_fire_department_outlined,
      color: Color(0xFFFF7043),
      contacts: [
        _EmergencyContact(
          name: 'Fire & Rescue',
          number: '111',
          display: '111',
          note: 'Fire emergency services',
        ),
        _EmergencyContact(
          name: 'Disaster Management Centre',
          number: '117',
          display: '117',
          note: 'Natural disasters & floods',
        ),
        _EmergencyContact(
          name: 'Colombo Fire Brigade',
          number: '0112422222',
          display: '011 242 2222',
          note: 'Colombo city fire station',
        ),
        _EmergencyContact(
          name: 'DMC Operations',
          number: '0112136136',
          display: '011 213 6136',
          note: 'Disaster ops centre',
        ),
      ],
    ),
    _EmergencyCategory(
      label: 'Women & Child Protection',
      icon: Icons.child_care_outlined,
      color: Color(0xFFE91E8C),
      contacts: [
        _EmergencyContact(
          name: 'Women & Children Helpline',
          number: '1938',
          display: '1938',
          note: 'Gender-based violence support',
        ),
        _EmergencyContact(
          name: 'Child Protection Authority',
          number: '1929',
          display: '1929',
          note: 'Child abuse & protection',
        ),
        _EmergencyContact(
          name: 'Women in Need (WIN)',
          number: '0112671411',
          display: '011 267 1411',
          note: 'Support for women in crisis',
        ),
        _EmergencyContact(
          name: 'NCPA Child Helpline',
          number: '0112778911',
          display: '011 277 8911',
          note: 'National child protection',
        ),
      ],
    ),
    _EmergencyCategory(
      label: 'Utilities & Other',
      icon: Icons.electrical_services_outlined,
      color: Color(0xFF26A69A),
      contacts: [
        _EmergencyContact(
          name: 'CEB Power Failure',
          number: '1987',
          display: '1987',
          note: 'Electricity board emergency',
        ),
        _EmergencyContact(
          name: 'National Water Supply',
          number: '1954',
          display: '1954',
          note: 'Water supply issues',
        ),
        _EmergencyContact(
          name: 'Road Development Authority',
          number: '1969',
          display: '1969',
          note: 'Road & highway issues',
        ),
        _EmergencyContact(
          name: 'Coast Guard',
          number: '0112435194',
          display: '011 243 5194',
          note: 'Maritime emergencies',
        ),
      ],
    ),
  ];

  Future<void> _call(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not call $number'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _copyNumber(BuildContext context, String number) {
    Clipboard.setData(ClipboardData(text: number));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$number copied to clipboard'),
        backgroundColor: const Color(0xFF26A69A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverHeader(context),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSosCard(context),
                const SizedBox(height: 20),
                ..._categories.map((cat) => _buildCategory(context, cat)),
                _buildSafetyTip(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      backgroundColor: const Color(0xFFB71C1C),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB71C1C), Color(0xFFEF5350)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emergency,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Help',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Sri Lanka Emergency Contacts',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        // title: Text(
        //   'Emergency Help',
        //   style: GoogleFonts.poppins(
        //     color: Colors.white,
        //     fontWeight: FontWeight.w700,
        //     fontSize: 16,
        //   ),
        // ),
        // titlePadding: const EdgeInsets.only(left: 56, bottom: 14),
      ),
    );
  }

  Widget _buildSosCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB71C1C), Color(0xFFEF5350)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF5350).withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '🇱🇰  Are you in immediate danger?',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Call emergency services right now',
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _sosButton(
                  context,
                  icon: Icons.local_police_outlined,
                  label: 'Police',
                  number: '119',
                  color: const Color(0xFF1565C0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _sosButton(
                  context,
                  icon: Icons.local_hospital_outlined,
                  label: 'Ambulance',
                  number: '1990',
                  color: const Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _sosButton(
                  context,
                  icon: Icons.local_fire_department_outlined,
                  label: 'Fire',
                  number: '111',
                  color: const Color(0xFFE65100),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sosButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String number,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () => _call(context, number),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF2D3748),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategory(BuildContext context, _EmergencyCategory cat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: cat.color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Category header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: cat.color.withOpacity(0.07),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cat.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(cat.icon, color: cat.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    cat.label,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: cat.color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Contacts
          ...cat.contacts.asMap().entries.map((entry) {
            final i = entry.key;
            final contact = entry.value;
            final isLast = i == cat.contacts.length - 1;
            return _buildContactTile(context, contact, cat.color, isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildContactTile(
    BuildContext context,
    _EmergencyContact contact,
    Color color,
    bool isLast,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: Colors.grey.withOpacity(0.1),
                  width: 1,
                ),
              ),
        borderRadius: isLast
            ? const BorderRadius.vertical(bottom: Radius.circular(20))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.display,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: color,
                    ),
                  ),
                  if (contact.note.isNotEmpty)
                    Text(
                      contact.note,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Copy button
            GestureDetector(
              onTap: () => _copyNumber(context, contact.display),
              child: Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.copy_rounded,
                    color: Colors.grey[500], size: 16),
              ),
            ),
            // Call button
            GestureDetector(
              onTap: () => _call(context, contact.number),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.phone_rounded,
                        color: Colors.white, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      'Call',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyTip() {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF7E57C2).withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFF7E57C2).withOpacity(0.25), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFF7E57C2), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'You are not alone. Help is available 24/7. '
              'Reaching out is a sign of strength, not weakness.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF4A4A6A),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data models ──────────────────────────────────────────────

class _EmergencyCategory {
  final String label;
  final IconData icon;
  final Color color;
  final List<_EmergencyContact> contacts;

  const _EmergencyCategory({
    required this.label,
    required this.icon,
    required this.color,
    required this.contacts,
  });
}

class _EmergencyContact {
  final String name;
  final String number; // dialable
  final String display; // formatted
  final String note;

  const _EmergencyContact({
    required this.name,
    required this.number,
    required this.display,
    this.note = '',
  });
}
