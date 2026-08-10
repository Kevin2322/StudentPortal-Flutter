// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:stradia_ace/models/tournament_detail.dart';
import 'package:stradia_ace/providers/tournament_provider.dart';
import 'package:stradia_ace/utils/app_colors.dart';
import 'package:stradia_ace/utils/app_fonts.dart';

class TournamentDetailsScreen extends StatefulWidget {
  final String tournamentId;
  final String? initialTournamentName;

  const TournamentDetailsScreen({
    super.key,
    required this.tournamentId,
    this.initialTournamentName,
  });

  @override
  State<TournamentDetailsScreen> createState() =>
      _TournamentDetailsScreenState();
}

class _TournamentDetailsScreenState extends State<TournamentDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDetails();
    });
  }

  void _loadDetails() {
    context.read<TournamentProvider>().fetchTournamentDetailsById(
          widget.tournamentId,
        );
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String _formatTime(String timeStr) {
    if (timeStr.isEmpty) return 'N/A';
    try {
      // Expecting formats like "07:30:00"
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final dt = DateTime(2000, 1, 1, hour, minute);
        return DateFormat('hh:mm a').format(dt);
      }
      return timeStr;
    } catch (e) {
      return timeStr;
    }
  }

  Future<void> _openUrl(String urlString) async {
    if (urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open link: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showImagePreviewDialog(String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black.withOpacity(0.9),
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title.toUpperCase(),
                      style: AppFonts.heading(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(20)),
              child: InteractiveViewer(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.broken_image,
                          color: Colors.white54,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Failed to load image',
                          style: AppFonts.main(color: Colors.white70),
                        ),
                      ],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Consumer<TournamentProvider>(
        builder: (context, provider, child) {
          final detail = provider.selectedTournamentDetail;
          final isLoading = provider.isDetailLoading;
          final errorMessage = provider.detailErrorMessage;

          return SafeArea(
            top: false,
            bottom: true,
            child: RefreshIndicator(
              onRefresh: () async {
                _loadDetails();
              },
              color: AppColors.deepAccent,
              backgroundColor: Colors.white,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildHeader(context, detail),
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.all(60.0),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.deepAccent,
                          ),
                        ),
                      )
                    else if (errorMessage != null)
                      _buildErrorState(errorMessage)
                    else if (detail != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 24),
                            _buildScheduleSection(detail),
                            const SizedBox(height: 24),
                            _buildOrganizerAndFeesSection(detail),
                            if (detail.aboutTournament.trim().isNotEmpty) ...[
                              const SizedBox(height: 24),
                              _buildAboutSection(detail),
                            ],
                            if (detail.documents.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              _buildDocumentsSection(detail),
                            ],
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, TournamentDetail? detail) {
    final title = detail?.tournamentName ??
        widget.initialTournamentName ??
        'Tournament Details';
    final logoDoc = detail?.logoDocument;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.darkBg,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkBg, AppColors.deepAccent],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Navigation Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'TOURNAMENT DETAILS',
                    style: AppFonts.heading(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Hero Details Area
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo Badge Avatar if available
                      if (logoDoc != null && logoDoc.docFileUrl.isNotEmpty) ...[
                        GestureDetector(
                          onTap: () => _showImagePreviewDialog(
                            logoDoc.docFileUrl,
                            'Tournament Logo',
                          ),
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.network(
                                logoDoc.docFileUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                  Icons.emoji_events_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (detail != null &&
                                    detail.tournamentCode.isNotEmpty) ...[
                                  _buildBadge(
                                    detail.tournamentCode.toUpperCase(),
                                    AppColors.secondaryAccent.withOpacity(0.3),
                                    Colors.white,
                                    Icons.qr_code_rounded,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                if (detail != null)
                                  _buildStatusBadge(detail.tournamentStatus),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              title,
                              style: AppFonts.heading(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  if (detail != null &&
                      detail.completeAddress.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primaryAccent,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            detail.completeAddress,
                            style: AppFonts.main(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildScheduleSection(TournamentDetail detail) {
    final startDateStr = _formatDate(detail.startDate);
    final endDateStr = _formatDate(detail.endDate);
    final startTimeStr = _formatTime(detail.startTime);
    final endTimeStr = _formatTime(detail.endTime);
    final regStartStr = _formatDate(detail.registrationStartDate);
    final lastEnrollStr = _formatDate(detail.lastEnrollmentDate);
    final ageCutoffStr = _formatDate(detail.ageCutoffDate);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.fieldBorder.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('SCHEDULE & TIMINGS', Icons.calendar_today_rounded),
            const SizedBox(height: 16),
            _buildInfoRow(
              Icons.date_range_rounded,
              'Event Dates',
              '$startDateStr — $endDateStr',
            ),
            const Divider(height: 24, color: AppColors.fieldBorder),
            _buildInfoRow(
              Icons.access_time_filled_rounded,
              'Daily Hours',
              '$startTimeStr — $endTimeStr',
            ),
            const Divider(height: 24, color: AppColors.fieldBorder),
            _buildInfoRow(
              Icons.app_registration_rounded,
              'Registration Window',
              '$regStartStr — $lastEnrollStr',
            ),
            if (ageCutoffStr != 'N/A') ...[
              const Divider(height: 24, color: AppColors.fieldBorder),
              _buildInfoRow(
                Icons.cake_rounded,
                'Age Cutoff Date',
                ageCutoffStr,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOrganizerAndFeesSection(TournamentDetail detail) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.fieldBorder.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('ORGANIZATION & ENTRY', Icons.domain_rounded),
            const SizedBox(height: 16),
            _buildInfoRow(
              Icons.business_rounded,
              'Organizer',
              detail.organizer.isNotEmpty ? detail.organizer : 'Responscity',
            ),
            const Divider(height: 24, color: AppColors.fieldBorder),
            _buildInfoRow(
              Icons.monetization_on_rounded,
              'Tournament Fees',
              detail.tournamentFees != null &&
                      detail.tournamentFees!.isNotEmpty &&
                      detail.tournamentFees != 'null'
                  ? '₹${detail.tournamentFees}'
                  : 'Free / Not Specified',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection(TournamentDetail detail) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.fieldBorder.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('ABOUT TOURNAMENT', Icons.info_outline_rounded),
            const SizedBox(height: 12),
            Text(
              detail.aboutTournament,
              style: AppFonts.main(
                color: AppColors.textDark.withOpacity(0.85),
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsSection(TournamentDetail detail) {
    final documents = detail.documents;
    if (documents.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.deepAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.folder_shared_rounded,
                  color: AppColors.deepAccent, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              'DOCUMENTS & MEDIA',
              style: AppFonts.heading(
                color: AppColors.textDark,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.deepAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${documents.length} ATTACHED',
                style: AppFonts.main(
                  color: AppColors.deepAccent,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 215,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: documents.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return _buildCompactHorizontalDocumentCard(
                documents[index],
                index,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCompactHorizontalDocumentCard(
    TournamentDocument doc,
    int index,
  ) {
    final String typeName =
        doc.docType.isNotEmpty ? doc.docType : 'DOCUMENT #${index + 1}';
    final bool isPdf = doc.docContentType.toLowerCase().contains('pdf') ||
        doc.docFileName.toLowerCase().contains('.pdf') ||
        doc.docFileUrl.toLowerCase().contains('.pdf');
    final bool isImage = doc.docContentType.toLowerCase().startsWith('image/') ||
        doc.docFileUrl.endsWith('.jpeg') ||
        doc.docFileUrl.endsWith('.jpg') ||
        doc.docFileUrl.endsWith('.png');

    IconData docIcon = isPdf
        ? Icons.picture_as_pdf_outlined
        : isImage
            ? Icons.image_outlined
            : Icons.description_outlined;

    Color themeColor = isPdf
        ? AppColors.error
        : isImage
            ? const Color(0xFF2563EB)
            : AppColors.secondaryAccent;

    String ext = isPdf
        ? 'PDF'
        : isImage
            ? (doc.docFileUrl.split('.').last.toUpperCase())
            : 'DOC';
    if (ext.length > 5) ext = 'DOC';

    return Container(
      width: 250,
      height: 215,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.fieldBorder.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header inside card
          Padding(
            padding: const EdgeInsets.all(10),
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
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        typeName.toUpperCase(),
                        style: AppFonts.main(
                          color: AppColors.textDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (doc.docFileName.isNotEmpty)
                        Text(
                          doc.docFileName,
                          style: AppFonts.main(
                            color: AppColors.textGrey,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.darkBg.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    ext,
                    style: AppFonts.main(
                      color: AppColors.darkBg,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Direct Inline Bounded Preview Container
          Padding(
            padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
            child: SizedBox(
              height: 140,
              width: double.infinity,
              child: InkWell(
                onTap: () {
                  if (isImage) {
                    _showImagePreviewDialog(doc.docFileUrl, typeName);
                  } else {
                    _openUrl(doc.docFileUrl);
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.fieldBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.fieldBorder),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: isImage
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                doc.docFileUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.broken_image_rounded,
                                        color: AppColors.textGrey,
                                        size: 32,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Image Preview',
                                        style: AppFonts.main(
                                          color: AppColors.textGrey,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 8,
                                bottom: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.fullscreen_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isPdf
                                      ? Icons.picture_as_pdf_rounded
                                      : Icons.insert_drive_file_rounded,
                                  color: themeColor,
                                  size: 36,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap to view document',
                                  style: AppFonts.main(
                                    color: AppColors.textGrey,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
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

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.deepAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.deepAccent, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: AppFonts.heading(
            color: AppColors.textDark,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textGrey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: AppFonts.main(
                  color: AppColors.textGrey,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppFonts.heading(
                  color: AppColors.textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(
      String label, Color bgColor, Color textColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppFonts.main(
              color: textColor,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    String label = status.toUpperCase();

    switch (label) {
      case 'IN_PROGRESS':
        bg = const Color(0xFF2563EB).withOpacity(0.2);
        text = const Color(0xFF60A5FA);
        break;
      case 'SCHEDULED':
        bg = const Color(0xFFD97706).withOpacity(0.2);
        text = const Color(0xFFFBBF24);
        break;
      case 'COMPLETED':
        bg = AppColors.success.withOpacity(0.2);
        text = AppColors.success;
        break;
      default:
        bg = Colors.white.withOpacity(0.15);
        text = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: text.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: AppFonts.main(
          color: text,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.error, size: 48),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppFonts.main(color: AppColors.textGrey, fontSize: 13),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadDetails,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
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
    );
  }
}
