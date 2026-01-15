enum ReportEntityType {
  user,
  post;

  String toBackendString() {
    return name.toLowerCase();
  }

  static ReportEntityType fromBackendString(String value) {
    return ReportEntityType.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => ReportEntityType.post,
    );
  }
}

enum ReportStatus {
  pending,
  reviewed,
  resolved,
  dismissed;

  String toBackendString() {
    return name.toLowerCase();
  }

  static ReportStatus fromBackendString(String value) {
    return ReportStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => ReportStatus.pending,
    );
  }
}

enum ReportReason {
  spam,
  harassment,
  hateSpeech,
  violence,
  selfHarm,
  impersonation,
  fakeNews,
  sexualContent,
  other;

  String toBackendString() {
    switch (this) {
      case ReportReason.hateSpeech:
        return 'hate_speech';
      case ReportReason.selfHarm:
        return 'self_harm';
      case ReportReason.fakeNews:
        return 'fake_news';
      case ReportReason.sexualContent:
        return 'sexual_content';
      default:
        return name.toLowerCase();
    }
  }

  static ReportReason fromBackendString(String value) {
    switch (value.toUpperCase()) {
      case 'HATE_SPEECH':
        return ReportReason.hateSpeech;
      case 'SELF_HARM':
        return ReportReason.selfHarm;
      case 'FAKE_NEWS':
        return ReportReason.fakeNews;
      case 'SEXUAL_CONTENT':
        return ReportReason.sexualContent;
      case 'SPAM':
        return ReportReason.spam;
      case 'HARASSMENT':
        return ReportReason.harassment;
      case 'VIOLENCE':
        return ReportReason.violence;
      case 'IMPERSONATION':
        return ReportReason.impersonation;
      case 'OTHER':
        return ReportReason.other;
      default:
        return ReportReason.other;
    }
  }

  String get displayName {
    switch (this) {
      case ReportReason.spam:
        return 'Spam';
      case ReportReason.harassment:
        return 'Harassment';
      case ReportReason.hateSpeech:
        return 'Hate Speech';
      case ReportReason.violence:
        return 'Violence';
      case ReportReason.selfHarm:
        return 'Self-harm';
      case ReportReason.impersonation:
        return 'Impersonation';
      case ReportReason.fakeNews:
        return 'Fake News';
      case ReportReason.sexualContent:
        return 'Sexual Content';
      case ReportReason.other:
        return 'Other';
    }
  }
}

class ReportModel {
  final String id;
  final String reporterId;
  final String reporterUsername;
  final ReportEntityType reportedEntityType;
  final String reportedEntityId;
  final ReportReason reason;
  final String? additionalInfo;
  final ReportStatus status;
  final String? reviewedById;
  final String? reviewerUsername;
  final DateTime? reviewedAt;
  final String? moderatorNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReportModel({
    required this.id,
    required this.reporterId,
    required this.reporterUsername,
    required this.reportedEntityType,
    required this.reportedEntityId,
    required this.reason,
    this.additionalInfo,
    required this.status,
    this.reviewedById,
    this.reviewerUsername,
    this.reviewedAt,
    this.moderatorNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'],
      reporterId: json['reporter_id'],
      reporterUsername: json['reporter_username'],
      reportedEntityType: ReportEntityType.fromBackendString(
        json['reported_entity_type'],
      ),
      reportedEntityId: json['reported_entity_id'],
      reason: ReportReason.fromBackendString(json['reason']),
      additionalInfo: json['additional_info'],
      status: ReportStatus.fromBackendString(json['status']),
      reviewedById: json['reviewed_by_id'],
      reviewerUsername: json['reviewer_username'],
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'])
          : null,
      moderatorNotes: json['moderator_notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reporter_id': reporterId,
      'reporter_username': reporterUsername,
      'reported_entity_type': reportedEntityType.toBackendString(),
      'reported_entity_id': reportedEntityId,
      'reason': reason.toBackendString(),
      'additional_info': additionalInfo,
      'status': status.toBackendString(),
      'reviewed_by_id': reviewedById,
      'reviewer_username': reviewerUsername,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'moderator_notes': moderatorNotes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class ReportCreateRequest {
  final ReportEntityType reportedEntityType;
  final String reportedEntityId;
  final ReportReason reason;
  final String? additionalInfo;

  ReportCreateRequest({
    required this.reportedEntityType,
    required this.reportedEntityId,
    required this.reason,
    this.additionalInfo,
  });

  Map<String, dynamic> toJson() {
    return {
      'reported_entity_type': reportedEntityType.toBackendString(),
      'reported_entity_id': reportedEntityId,
      'reason': reason.toBackendString(),
      if (additionalInfo != null && additionalInfo!.isNotEmpty)
        'additional_info': additionalInfo,
    };
  }
}

class UserReportListResponse {
  final List<ReportModel> reports;
  final int total;

  UserReportListResponse({required this.reports, required this.total});

  factory UserReportListResponse.fromJson(Map<String, dynamic> json) {
    return UserReportListResponse(
      reports: (json['reports'] as List)
          .map((r) => ReportModel.fromJson(r))
          .toList(),
      total: json['total'],
    );
  }
}

class ModerationReportListResponse {
  final List<ReportModel> reports;
  final int total;
  final int pendingCount;
  final int reviewedCount;
  final int resolvedCount;
  final int dismissedCount;

  ModerationReportListResponse({
    required this.reports,
    required this.total,
    required this.pendingCount,
    required this.reviewedCount,
    required this.resolvedCount,
    required this.dismissedCount,
  });

  factory ModerationReportListResponse.fromJson(Map<String, dynamic> json) {
    return ModerationReportListResponse(
      reports: (json['reports'] as List)
          .map((r) => ReportModel.fromJson(r))
          .toList(),
      total: json['total'],
      pendingCount: json['pending_count'] ?? 0,
      reviewedCount: json['reviewed_count'] ?? 0,
      resolvedCount: json['resolved_count'] ?? 0,
      dismissedCount: json['dismissed_count'] ?? 0,
    );
  }
}
