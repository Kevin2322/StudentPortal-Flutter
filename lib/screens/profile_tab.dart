// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:stradia_ace/models/student.dart';
import 'package:stradia_ace/providers/student_provider.dart';
import 'package:stradia_ace/providers/auth_provider.dart';
import 'package:stradia_ace/screens/login_screen.dart';
import 'package:stradia_ace/screens/registration_screen.dart';
import 'package:stradia_ace/utils/app_colors.dart';
import 'package:stradia_ace/utils/app_fonts.dart';
import 'package:stradia_ace/utils/api_constants.dart';

class ProfileTab extends StatelessWidget {
  final Student? student;

  const ProfileTab({super.key, this.student});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double screenWidth = size.width;
    final double scaleFactor = (screenWidth / 375.0).clamp(0.8, 1.2);
    final studentProvider = Provider.of<StudentProvider>(context);
    final currentStudent = student ?? studentProvider.student;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: () async {
          await Provider.of<StudentProvider>(
            context,
            listen: false,
          ).fetchStudentDetails();
        },
        color: AppColors.deepAccent,
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // Header Section (Always shows logout button regardless of API loading state!)
              _buildPremiumHeader(context, scaleFactor, currentStudent),

              // Main Content
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24 * scaleFactor),
                child: currentStudent == null
                    ? Column(
                        children: [
                          SizedBox(height: 60 * scaleFactor),
                          if (studentProvider.isLoading)
                            const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.deepAccent,
                              ),
                            )
                          else
                            Column(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 48,
                                  color: AppColors.textGrey.withOpacity(0.5),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Failed to load profile details',
                                  style: AppFonts.main(
                                    color: AppColors.textGrey,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    studentProvider.fetchStudentDetails();
                                  },
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text('RETRY'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.deepAccent,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          SizedBox(height: 60 * scaleFactor),
                        ],
                      )
                    : Column(
                        children: [
                          SizedBox(height: 48 * scaleFactor),

                          // 01 / IDENTITY
                          _buildContentSection('PERSONAL DETAILS', [
                            _buildDetailRow(
                              Icons.person_outline_rounded,
                              'FULL NAME',
                              currentStudent.fullName,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.wc_rounded,
                              'GENDER',
                              currentStudent.gender,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.cake_outlined,
                              'DATE OF BIRTH',
                              _formatDate(currentStudent.dob),
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.calendar_today_rounded,
                              'AGE',
                              currentStudent.age > 0
                                  ? '${currentStudent.age} Years'
                                  : '',
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.fingerprint_rounded,
                              'AADHAR NUMBER',
                              currentStudent.aadharNumber,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.badge_outlined,
                              'NSRS ID',
                              currentStudent.nsrsId,
                              scaleFactor,
                            ),
                          ], scaleFactor),

                          // 02 / REACH
                          _buildContentSection('CONTACT INFORMATION', [
                            _buildDetailRow(
                              Icons.email_outlined,
                              'EMAIL ADDRESS',
                              currentStudent.email.toLowerCase(),
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.phone_iphone_rounded,
                              'MOBILE NUMBER',
                              currentStudent.contactNumber,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.emergency_outlined,
                              'EMERGENCY CONTACT',
                              currentStudent.emergencyContact,
                              scaleFactor,
                            ),
                          ], scaleFactor),

                          // 03 / FAMILY
                          _buildContentSection('PARENT & GUARDIAN', [
                            _buildDetailRow(
                              Icons.man_rounded,
                              "FATHER'S NAME",
                              currentStudent.fatherName,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.woman_rounded,
                              "MOTHER'S NAME",
                              currentStudent.motherName,
                              scaleFactor,
                            ),
                          ], scaleFactor),

                          // 04 / LOCATION
                          _buildContentSection('ADDRESS DETAILS', [
                            _buildDetailRow(
                              Icons.home_rounded,
                              'ADDRESS',
                              currentStudent.address,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.location_city_rounded,
                              'CITY',
                              currentStudent.city,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.map_rounded,
                              'DISTRICT',
                              currentStudent.district,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.explore_rounded,
                              'STATE',
                              currentStudent.state,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.public_rounded,
                              'COUNTRY',
                              currentStudent.country,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.pin_drop_rounded,
                              'PINCODE',
                              currentStudent.pincode,
                              scaleFactor,
                            ),
                          ], scaleFactor),

                          // 05 / AFFILIATION
                          _buildContentSection('OTHER DETAILS', [
                            _buildDetailRow(
                              Icons.groups_rounded,
                              'CLUB AFFILIATION',
                              currentStudent.clubAffiliation,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.sports_martial_arts_rounded,
                              'COACH NAME',
                              currentStudent.coachName,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.phone_rounded,
                              'COACH NUMBER',
                              currentStudent.coachNumber,
                              scaleFactor,
                            ),
                            _buildDetailRow(
                              Icons.verified_user_rounded,
                              'MEMBER SINCE',
                              _formatDate(currentStudent.sopApprovalDate),
                              scaleFactor,
                            ),
                          ], scaleFactor),

                          // 06 / DOCUMENTS
                          _buildDocumentsSection(
                            context,
                            currentStudent.documents,
                            scaleFactor,
                          ),

                          // Delete Account Button
                          _buildDeleteAccountButton(context, scaleFactor),

                          SizedBox(height: 48 * scaleFactor),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentSection(
    String label,
    List<Widget?> rows,
    double scaleFactor,
  ) {
    final validRows = rows.whereType<Widget>().toList();
    if (validRows.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        _buildSectionTitle(label, scaleFactor),
        _buildInfoCard(validRows, scaleFactor),
        SizedBox(height: 24 * scaleFactor),
      ],
    );
  }

  Widget _buildPremiumHeader(
    BuildContext context,
    double scaleFactor,
    Student? currentStudent,
  ) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Dark Gradient Background
        Container(
          width: double.infinity,
          height: 380 * scaleFactor,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.darkBg, AppColors.deepAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20 * scaleFactor,
                10,
                20 * scaleFactor,
                0,
              ),
              child: Column(
                children: [
                  // App Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryAccent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'ATHLETE PROFILE',
                            style: AppFonts.main(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (currentStudent != null) ...[
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => RegistrationScreen(
                                      student: currentStudent,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.textPrimary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.edit_note_rounded,
                                  color: AppColors.textPrimary.withOpacity(0.6),
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          InkWell(
                            onTap: () => _showLogoutConfirmationDialog(context),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.textPrimary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.logout_rounded,
                                color: AppColors.textPrimary.withOpacity(0.6),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 20 * scaleFactor),
                  // Profile Image
                  Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryAccent.withOpacity(0.3),
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryAccent.withOpacity(0.1),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: (currentStudent != null &&
                                  currentStudent
                                      .studentProfileImage.isNotEmpty)
                              ? Image.network(
                                  currentStudent.studentProfileImage,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) => Icon(
                                    Icons.person,
                                    size: 60,
                                    color: AppColors.textPrimary
                                        .withOpacity(0.24),
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 60,
                                  color: AppColors.textPrimary
                                      .withOpacity(0.24),
                                ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16 * scaleFactor),
                  // Name
                  Text(
                    currentStudent != null
                        ? currentStudent.fullName.toUpperCase()
                        : 'ATHLETE PROFILE',
                    style: AppFonts.main(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 12 * scaleFactor),
                  // Badges
                  if (currentStudent != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.textPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'ID - ${currentStudent.uuid}',
                            style: AppFonts.main(
                              color: AppColors.textPrimary.withOpacity(0.7),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusBadge(currentStudent.applicationStatus),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        // Overlapping Stat Bar
        if (currentStudent != null)
          Positioned(
            bottom: -25 * scaleFactor,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard(
                  Icons.straighten_rounded,
                  'HEIGHT',
                  currentStudent.height,
                  'CM',
                  scaleFactor,
                ),
                _buildStatCard(
                  Icons.monitor_weight_outlined,
                  'WEIGHT',
                  currentStudent.weight,
                  'KG',
                  scaleFactor,
                ),
                _buildStatCard(
                  Icons.analytics_outlined,
                  'INDEX',
                  currentStudent.physicalIndex,
                  '',
                  scaleFactor,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStatCard(
    IconData icon,
    String label,
    String value,
    String unit,
    double scaleFactor,
  ) {
    if (value.isEmpty ||
        value.toLowerCase() == 'n/a' ||
        value.toLowerCase() == 'null' ||
        value.toLowerCase() == 'undefined') {
      return const SizedBox.shrink();
    }

    return Container(
      width: 105 * scaleFactor,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBg.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.deepAccent),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppFonts.main(
                  color: AppColors.deepAccent,
                  fontSize: 9 * scaleFactor,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              style: AppFonts.main(
                color: AppColors.darkBg,
                fontSize: 20 * scaleFactor,
                fontWeight: FontWeight.w900,
              ),
              children: [
                TextSpan(text: value),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(
                      fontSize: 10 * scaleFactor,
                      color: AppColors.deepAccent,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String label,
    double scaleFactor, {
    Widget? trailing,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppFonts.main(
                color: AppColors.deepAccent.withOpacity(0.75),
                fontSize: 12 * scaleFactor,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing,
            ],
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 1,
                color: AppColors.darkBg.withOpacity(0.35),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildInfoCard(List<Widget?> children, double scaleFactor) {
    // Filter out null widgets (from empty values)
    final validChildren = children.whereType<Widget>().toList();
    if (validChildren.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.darkBg.withOpacity(0.03)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBg.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: validChildren.asMap().entries.map((entry) {
          int idx = entry.key;
          Widget child = entry.value;
          return Column(
            children: [
              child,
              if (idx < validChildren.length - 1)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 60 * scaleFactor),
                  child: Divider(
                    color: AppColors.darkBg.withOpacity(0.05),
                    height: 1,
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget? _buildDetailRow(
    IconData icon,
    String label,
    String value,
    double scaleFactor,
  ) {
    // Hide if value is empty or null-like
    if (value.isEmpty ||
        value.toLowerCase() == 'n/a' ||
        value.toLowerCase() == 'null' ||
        value.toLowerCase() == 'undefined') {
      return null;
    }

    return Padding(
      padding: EdgeInsets.all(16 * scaleFactor),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.secondaryAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.darkBg.withOpacity(0.03)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkBg.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, size: 20, color: AppColors.secondaryAccent),
          ),
          SizedBox(width: 16 * scaleFactor),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.main(
                    color: AppColors.textGrey.withOpacity(0.8),
                    fontSize: 10 * scaleFactor,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppFonts.main(
                    color: AppColors.textDark,
                    fontSize: 15 * scaleFactor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty ||
        dateString.toLowerCase() == 'n/a' ||
        dateString.toLowerCase() == 'null' ||
        dateString.toLowerCase() == 'undefined') {
      return '';
    }
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  Widget _buildDeleteAccountButton(BuildContext context, double scaleFactor) {
    return Column(
      children: [
        SizedBox(height: 8 * scaleFactor),

        // Danger button
        Container(
          width: double.infinity,
          height: 40 * scaleFactor,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: const LinearGradient(
              colors: [Color(0xFFB91C1C), Color(0xFFEF4444)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEF4444).withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(25),
            child: InkWell(
              borderRadius: BorderRadius.circular(25),
              splashColor: Colors.white.withOpacity(0.15),
              onTap: () => _showDeleteConfirmationDialog(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.delete_forever_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 10 * scaleFactor),
                  Text(
                    'DELETE ACCOUNT',
                    style: AppFonts.main(
                      color: Colors.white,
                      fontSize: 14 * scaleFactor,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color statusColor;
    final normalizedStatus = status.toUpperCase();

    if (normalizedStatus == 'APPROVED') {
      statusColor = AppColors.success;
    } else if (normalizedStatus == 'REJECTED') {
      statusColor = AppColors.error;
    } else {
      statusColor = const Color(0xFFF59E0B); // Amber/Yellow
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            normalizedStatus == 'APPROVED'
                ? Icons.verified_rounded
                : normalizedStatus == 'REJECTED'
                    ? Icons.cancel_rounded
                    : Icons.pending_rounded,
            color: statusColor,
            size: 12,
          ),
          const SizedBox(width: 6),
          Text(
            status.toUpperCase(),
            style: AppFonts.main(
              color: statusColor,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsSection(
    BuildContext context,
    List<StudentDocument> documents,
    double scaleFactor,
  ) {
    Widget? trailingBadge = documents.isNotEmpty
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.deepAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${documents.length} ATTACHED',
              style: AppFonts.main(
                color: AppColors.deepAccent,
                fontSize: 9 * scaleFactor,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          'DOCUMENTS & CERTIFICATES',
          scaleFactor,
          trailing: trailingBadge,
        ),
        if (documents.isEmpty)
          _buildInfoCard([
            Padding(
              padding: EdgeInsets.all(16 * scaleFactor),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border:
                          Border.all(color: AppColors.darkBg.withOpacity(0.03)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkBg.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.folder_off_outlined,
                      size: 20,
                      color: AppColors.secondaryAccent,
                    ),
                  ),
                  SizedBox(width: 16 * scaleFactor),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'STATUS',
                          style: AppFonts.main(
                            color: AppColors.textGrey.withOpacity(0.8),
                            fontSize: 10 * scaleFactor,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'No Documents Uploaded',
                          style: AppFonts.main(
                            color: AppColors.textDark,
                            fontSize: 15 * scaleFactor,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ], scaleFactor)
        else
          SizedBox(
            height: 215 * scaleFactor,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: documents.length,
              separatorBuilder: (context, index) =>
                  SizedBox(width: 14 * scaleFactor),
              itemBuilder: (context, index) {
                return _buildCompactHorizontalDocumentCard(
                  context,
                  documents[index],
                  index,
                  scaleFactor,
                );
              },
            ),
          ),
        SizedBox(height: 24 * scaleFactor),
      ],
    );
  }

  Widget _buildCompactHorizontalDocumentCard(
    BuildContext context,
    StudentDocument doc,
    int index,
    double scaleFactor,
  ) {
    final String typeName = doc.documentTypeName.isNotEmpty
        ? doc.documentTypeName
        : 'DOCUMENT #${index + 1}';
    final String lowerType = typeName.toLowerCase();
    final bool isPdf = doc.fileExt.toLowerCase() == 'pdf' ||
        doc.contentType.toLowerCase().contains('pdf') ||
        doc.fileName.toLowerCase().contains('.pdf');
    final bool isImage = _isImageDocument(doc);

    IconData docIcon;
    if (lowerType.contains('identity') ||
        lowerType.contains('aadhar') ||
        lowerType.contains('id') ||
        lowerType.contains('passport')) {
      docIcon = Icons.badge_outlined;
    } else if (lowerType.contains('belt')) {
      docIcon = Icons.workspace_premium_rounded;
    } else if (lowerType.contains('medical')) {
      docIcon = Icons.medical_services_outlined;
    } else if (isPdf) {
      docIcon = Icons.picture_as_pdf_outlined;
    } else if (isImage) {
      docIcon = Icons.image_outlined;
    } else {
      docIcon = Icons.description_outlined;
    }

    Color themeColor = isPdf
        ? AppColors.error
        : isImage
            ? const Color(0xFF2563EB)
            : AppColors.secondaryAccent;

    return Container(
      width: 250 * scaleFactor,
      height: 215 * scaleFactor,
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.darkBg.withOpacity(0.04)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBg.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header inside horizontal card
          Padding(
            padding: EdgeInsets.all(10 * scaleFactor),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: themeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    docIcon,
                    size: 16,
                    color: themeColor,
                  ),
                ),
                SizedBox(width: 10 * scaleFactor),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        typeName.toUpperCase(),
                        style: AppFonts.main(
                          color: AppColors.textDark,
                          fontSize: 12 * scaleFactor,
                          fontWeight: FontWeight.w900,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (doc.documentNumber.isNotEmpty)
                        Text(
                          'ID: ${doc.documentNumber}',
                          style: AppFonts.main(
                            color: AppColors.textGrey,
                            fontSize: 10 * scaleFactor,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (doc.fileExt.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.darkBg.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      doc.fileExt.toUpperCase(),
                      style: AppFonts.main(
                        color: AppColors.darkBg,
                        fontSize: 9 * scaleFactor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Compact Direct Inline Preview with Bounded Constraint
          Padding(
            padding: EdgeInsets.only(
              left: 10 * scaleFactor,
              right: 10 * scaleFactor,
              bottom: 10 * scaleFactor,
            ),
            child: SizedBox(
              height: 140 * scaleFactor,
              width: double.infinity,
              child: InkWell(
                onTap: () => _handleDocumentTap(context, doc),
                borderRadius: BorderRadius.circular(14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: AppColors.darkBg.withOpacity(0.03),
                    child: _buildInlineDocumentContent(
                      context,
                      doc,
                      themeColor,
                      scaleFactor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineDocumentContent(
    BuildContext context,
    StudentDocument doc,
    Color themeColor,
    double scaleFactor,
  ) {
    final String file = doc.fileName.trim();
    final bool isPdf = doc.fileExt.toLowerCase() == 'pdf' ||
        doc.contentType.toLowerCase().contains('pdf') ||
        file.toLowerCase().contains('.pdf');

    if (file.startsWith('http://') || file.startsWith('https://')) {
      if (_isImageDocument(doc)) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Image.network(
                file,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildFallbackPreview(
                  Icons.broken_image_outlined,
                  'Unable to load image',
                  'Tap to open in browser',
                  themeColor,
                  scaleFactor,
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.fullscreen_rounded,
                        color: Colors.white, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      'TAP TO EXPAND',
                      style: AppFonts.main(
                        color: Colors.white,
                        fontSize: 8 * scaleFactor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      } else if (isPdf) {
        return _buildPdfInlineBanner(doc, file, themeColor, scaleFactor);
      } else {
        return _buildGenericFileInlineBanner(
            doc, file, themeColor, scaleFactor);
      }
    } else if (file.startsWith('data:image')) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Image.memory(
              base64Decode(file.split(',').last),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildFallbackPreview(
                Icons.broken_image_outlined,
                'Unable to decode image',
                'Invalid base64 format',
                themeColor,
                scaleFactor,
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.fullscreen_rounded,
                      color: Colors.white, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    'TAP TO EXPAND',
                    style: AppFonts.main(
                      color: Colors.white,
                      fontSize: 8 * scaleFactor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    } else if (file.contains('/') || file.contains('.')) {
      String fullUrl = file.startsWith('/')
          ? '${ApiConstants.kudoUrl}$file'
          : '${ApiConstants.kudoUrl}/$file';
      if (_isImageDocument(doc)) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Image.network(
                fullUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildFallbackPreview(
                  Icons.image_outlined,
                  doc.documentTypeName.isNotEmpty
                      ? doc.documentTypeName
                      : 'Image File',
                  'Tap to view document',
                  themeColor,
                  scaleFactor,
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.open_in_new_rounded,
                        color: Colors.white, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      'TAP TO OPEN',
                      style: AppFonts.main(
                        color: Colors.white,
                        fontSize: 8 * scaleFactor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      } else {
        return _buildPdfInlineBanner(doc, fullUrl, themeColor, scaleFactor);
      }
    } else {
      return _buildFallbackPreview(
        docIconForType(doc),
        doc.documentTypeName.isNotEmpty
            ? doc.documentTypeName
            : 'Attached File',
        doc.documentNumber.isNotEmpty
            ? 'Doc No: ${doc.documentNumber}'
            : 'Tap for options',
        themeColor,
        scaleFactor,
      );
    }
  }

  Widget _buildPdfInlineBanner(
    StudentDocument doc,
    String fileUrl,
    Color themeColor,
    double scaleFactor,
  ) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: EdgeInsets.all(10 * scaleFactor),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.error.withOpacity(0.08),
            AppColors.error.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.picture_as_pdf_rounded,
              color: AppColors.error,
              size: 24,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            (doc.fileName.isNotEmpty
                    ? _getCleanFileName(doc.fileName)
                    : 'PDF Document')
                .toUpperCase(),
            style: AppFonts.main(
              color: AppColors.textDark,
              fontSize: 11 * scaleFactor,
              fontWeight: FontWeight.w900,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.open_in_new_rounded,
                    color: Colors.white, size: 12),
                const SizedBox(width: 4),
                Text(
                  'OPEN PDF',
                  style: AppFonts.main(
                    color: Colors.white,
                    fontSize: 9 * scaleFactor,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenericFileInlineBanner(
    StudentDocument doc,
    String fileUrl,
    Color themeColor,
    double scaleFactor,
  ) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: EdgeInsets.all(10 * scaleFactor),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.05),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.file_present_rounded, color: themeColor, size: 28),
          const SizedBox(height: 6),
          Text(
            _getCleanFileName(doc.fileName),
            style: AppFonts.main(
              color: AppColors.textDark,
              fontSize: 11 * scaleFactor,
              fontWeight: FontWeight.w900,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: themeColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.open_in_new_rounded,
                    color: Colors.white, size: 12),
                const SizedBox(width: 4),
                Text(
                  'VIEW DOCUMENT',
                  style: AppFonts.main(
                    color: Colors.white,
                    fontSize: 9 * scaleFactor,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackPreview(
    IconData icon,
    String title,
    String subtitle,
    Color themeColor,
    double scaleFactor,
  ) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: EdgeInsets.all(10 * scaleFactor),
      color: themeColor.withOpacity(0.05),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: themeColor, size: 28),
          const SizedBox(height: 6),
          Text(
            title,
            style: AppFonts.main(
              color: AppColors.textDark,
              fontSize: 11 * scaleFactor,
              fontWeight: FontWeight.w900,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppFonts.main(
              color: AppColors.textGrey,
              fontSize: 10 * scaleFactor,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  IconData docIconForType(StudentDocument doc) {
    if (doc.fileExt.toLowerCase() == 'pdf' ||
        doc.contentType.toLowerCase().contains('pdf')) {
      return Icons.picture_as_pdf_rounded;
    }
    if (_isImageDocument(doc)) {
      return Icons.image_rounded;
    }
    return Icons.description_rounded;
  }

  String _getCleanFileName(String fileName) {
    if (fileName.startsWith('data:image')) {
      return 'Image File';
    }
    if (fileName.startsWith('data:application/pdf')) {
      return 'PDF Document';
    }
    try {
      final Uri uri = Uri.parse(fileName);
      final String lastSegment = uri.pathSegments.lastWhere(
        (s) => s.isNotEmpty,
        orElse: () => fileName,
      );
      return lastSegment;
    } catch (_) {
      return fileName;
    }
  }

  void _handleDocumentTap(BuildContext context, StudentDocument doc) async {
    final String file = doc.fileName.trim();

    if (file.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No file or URL attached to this document'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Direct HTTP / HTTPS web URL viewing
    if (file.startsWith('http://') || file.startsWith('https://')) {
      final Uri url = Uri.parse(file);
      try {
        bool launched = await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        );
        if (!launched) {
          if (_isImageDocument(doc) && context.mounted) {
            _showImagePreviewDialog(context, doc, imageUrl: file);
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Could not open document URL'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      } catch (_) {
        if (_isImageDocument(doc) && context.mounted) {
          _showImagePreviewDialog(context, doc, imageUrl: file);
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not launch document URL'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
    // Direct Base64 Image viewing
    else if (file.startsWith('data:image')) {
      _showImagePreviewDialog(context, doc, base64Data: file);
    }
    // Direct relative server path URL viewing
    else if (file.contains('/') || file.contains('.')) {
      String fullUrl = file.startsWith('/')
          ? '${ApiConstants.kudoUrl}$file'
          : '${ApiConstants.kudoUrl}/$file';
      final Uri url = Uri.parse(fullUrl);
      try {
        bool launched = await launchUrl(
          url,
          mode: LaunchMode.externalApplication,
        );
        if (!launched && context.mounted) {
          _showDocumentDetailsDialog(context, doc);
        }
      } catch (_) {
        if (context.mounted) {
          _showDocumentDetailsDialog(context, doc);
        }
      }
    } else {
      _showDocumentDetailsDialog(context, doc);
    }
  }

  bool _isImageDocument(StudentDocument doc) {
    final file = doc.fileName.toLowerCase();
    final ext = doc.fileExt.toLowerCase();
    final type = doc.contentType.toLowerCase();
    return ext == 'jpg' ||
        ext == 'jpeg' ||
        ext == 'png' ||
        ext == 'webp' ||
        type.contains('image') ||
        file.startsWith('data:image') ||
        file.endsWith('.jpg') ||
        file.endsWith('.jpeg') ||
        file.endsWith('.png') ||
        file.endsWith('.webp');
  }

  void _showImagePreviewDialog(
    BuildContext context,
    StudentDocument doc, {
    String? imageUrl,
    String? base64Data,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        (doc.documentTypeName.isNotEmpty
                                ? doc.documentTypeName
                                : 'DOCUMENT PREVIEW')
                            .toUpperCase(),
                        style: AppFonts.main(
                          color: AppColors.textDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 350),
                    width: double.infinity,
                    color: AppColors.darkBg.withOpacity(0.04),
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Padding(
                              padding: EdgeInsets.all(40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.broken_image_rounded,
                                      size: 48, color: AppColors.textDisabled),
                                  SizedBox(height: 8),
                                  Text('Unable to load image'),
                                ],
                              ),
                            ),
                          )
                        : base64Data != null
                            ? Image.memory(
                                base64Decode(base64Data.split(',').last),
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Padding(
                                  padding: EdgeInsets.all(40),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.broken_image_rounded,
                                          size: 48,
                                          color: AppColors.textDisabled),
                                      SizedBox(height: 8),
                                      Text('Unable to decode image'),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 16),
                if (imageUrl != null)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final Uri url = Uri.parse(imageUrl);
                        if (!await launchUrl(url,
                            mode: LaunchMode.externalApplication)) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Could not launch URL'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: Text(
                        'OPEN ORIGINAL FILE',
                        style: AppFonts.main(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDocumentDetailsDialog(BuildContext context, StudentDocument doc) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.deepAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.description_rounded,
                    color: AppColors.deepAccent,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  (doc.documentTypeName.isNotEmpty
                          ? doc.documentTypeName
                          : 'DOCUMENT DETAILS')
                      .toUpperCase(),
                  style: AppFonts.main(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (doc.documentNumber.isNotEmpty)
                  _buildDialogDetailRow('DOCUMENT NO', doc.documentNumber),
                if (doc.fileExt.isNotEmpty)
                  _buildDialogDetailRow('FILE FORMAT', doc.fileExt.toUpperCase()),
                if (doc.fileName.isNotEmpty &&
                    !doc.fileName.startsWith('data:'))
                  _buildDialogDetailRow('FILE NAME', doc.fileName),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'CLOSE',
                      style: AppFonts.main(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppFonts.main(
              color: AppColors.textGrey,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppFonts.main(
                color: AppColors.textDark,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.deepAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.deepAccent,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'CONFIRM LOGOUT',
                  style: AppFonts.main(
                    color: AppColors.textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Are you sure you want to log out of your account?',
                  textAlign: TextAlign.center,
                  style: AppFonts.main(
                    color: AppColors.textGrey,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: AppColors.textGrey.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Text(
                          'CANCEL',
                          style: AppFonts.main(
                            color: AppColors.textGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          Provider.of<AuthProvider>(
                            context,
                            listen: false,
                          ).logout();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'LOGOUT',
                          style: AppFonts.main(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Red Danger Warning Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.error,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'DELETE ACCOUNT',
                  style: AppFonts.main(
                    color: AppColors.textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Are you sure you want to permanently delete your account? This action cannot be undone and all your data will be permanently removed.',
                  textAlign: TextAlign.center,
                  style: AppFonts.main(
                    color: AppColors.textGrey,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: AppColors.textGrey.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Text(
                          'CANCEL',
                          style: AppFonts.main(
                            color: AppColors.textGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _deleteAccount(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'DELETE',
                          style: AppFonts.main(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _deleteAccount(BuildContext context) async {
    // Show Loading Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.error),
        );
      },
    );

    final studentProvider = Provider.of<StudentProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final currentStudentId = student?.id ?? studentProvider.student?.id;
    if (currentStudentId == null) {
      if (context.mounted) navigator.pop();
      return;
    }

    final success = await studentProvider.deleteStudent(currentStudentId);

    if (context.mounted) {
      navigator.pop(); // Close the loading dialog
    }

    if (success) {
      // Clear auth details
      await authProvider.logout();

      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            'Account deleted successfully.',
            style: AppFonts.main(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } else {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            studentProvider.errorMessage ?? 'Failed to delete account.',
            style: AppFonts.main(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}
