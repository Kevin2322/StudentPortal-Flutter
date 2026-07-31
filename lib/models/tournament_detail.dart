class TournamentDocument {
  final int tournamentDocId;
  final bool isActive;
  final String tournamentId;
  final String docFileName;
  final String docFileUrl;
  final String docType;
  final String docContentType;

  TournamentDocument({
    required this.tournamentDocId,
    required this.isActive,
    required this.tournamentId,
    required this.docFileName,
    required this.docFileUrl,
    required this.docType,
    required this.docContentType,
  });

  factory TournamentDocument.fromJson(Map<String, dynamic> json) {
    return TournamentDocument(
      tournamentDocId:
          int.tryParse(json['tournament_doc_id']?.toString() ?? '0') ?? 0,
      isActive: json['is_active'] == true,
      tournamentId: json['tournament_id']?.toString() ?? '',
      docFileName: json['doc_file_name']?.toString() ?? '',
      docFileUrl: json['doc_file_url']?.toString() ?? '',
      docType: json['doc_type']?.toString() ?? '',
      docContentType: json['doc_content_type']?.toString() ?? '',
    );
  }
}

class TournamentDetail {
  final String tournamentId;
  final bool isActive;
  final String tournamentName;
  final String tournamentCode;
  final String startDate;
  final String endDate;
  final String startTime;
  final String endTime;
  final String registrationStartDate;
  final String lastEnrollmentDate;
  final String ageCutoffDate;
  final String categoryGroupId;
  final String tournamentTypeId;
  final String completeAddress;
  final String aboutTournament;
  final String? tournamentFees;
  final String tournamentStatus;
  final int noOfRings;
  final int boutTime;
  final int boutBufferTime;
  final int lunchTime;
  final int? categoryBufferTime;
  final String organizer;
  final String certificateId;
  final List<TournamentDocument> documents;

  TournamentDetail({
    required this.tournamentId,
    required this.isActive,
    required this.tournamentName,
    required this.tournamentCode,
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.registrationStartDate,
    required this.lastEnrollmentDate,
    required this.ageCutoffDate,
    required this.categoryGroupId,
    required this.tournamentTypeId,
    required this.completeAddress,
    required this.aboutTournament,
    this.tournamentFees,
    required this.tournamentStatus,
    required this.noOfRings,
    required this.boutTime,
    required this.boutBufferTime,
    required this.lunchTime,
    this.categoryBufferTime,
    required this.organizer,
    required this.certificateId,
    required this.documents,
  });

  factory TournamentDetail.fromJson(Map<String, dynamic> json) {
    final rawDocs =
        json['TournamentDocument'] ??
        json['tournament_document'] ??
        json['tournament_documents'];
    List<TournamentDocument> parsedDocs = [];
    if (rawDocs is List) {
      parsedDocs = rawDocs
          .map((doc) => TournamentDocument.fromJson(doc as Map<String, dynamic>))
          .toList();
    }

    return TournamentDetail(
      tournamentId: json['tournament_id']?.toString() ?? '',
      isActive: json['is_active'] == true,
      tournamentName: json['tournament_name']?.toString() ?? '',
      tournamentCode: json['tournament_code']?.toString() ?? '',
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      registrationStartDate: json['registration_start_date']?.toString() ?? '',
      lastEnrollmentDate: json['last_enrollment_date']?.toString() ?? '',
      ageCutoffDate: json['age_cutoff_date']?.toString() ?? '',
      categoryGroupId: json['category_group_id']?.toString() ?? '',
      tournamentTypeId: json['tournament_type_id']?.toString() ?? '',
      completeAddress: json['complete_address']?.toString() ?? '',
      aboutTournament: json['about_tournament']?.toString() ?? '',
      tournamentFees: json['tournament_fees']?.toString(),
      tournamentStatus: json['tournament_status']?.toString() ?? '',
      noOfRings: int.tryParse(json['no_of_rings']?.toString() ?? '0') ?? 0,
      boutTime: int.tryParse(json['bout_time']?.toString() ?? '0') ?? 0,
      boutBufferTime:
          int.tryParse(json['bout_buffer_time']?.toString() ?? '0') ?? 0,
      lunchTime: int.tryParse(json['lunch_time']?.toString() ?? '0') ?? 0,
      categoryBufferTime: int.tryParse(
        json['category_buffer_time']?.toString() ?? '',
      ),
      organizer: json['organizer']?.toString() ?? '',
      certificateId: json['certificate_id']?.toString() ?? '',
      documents: parsedDocs,
    );
  }

  TournamentDocument? get logoDocument {
    try {
      return documents.firstWhere((d) => d.docType.toUpperCase() == 'LOGO');
    } catch (_) {
      return null;
    }
  }

  TournamentDocument? get certificateDocument {
    try {
      return documents.firstWhere((d) => d.docType.toUpperCase() == 'CERTIFICATES');
    } catch (_) {
      return null;
    }
  }
}
