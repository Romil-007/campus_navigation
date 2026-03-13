/// Data model for a marker access request.
class MarkerRequest {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String campusId;
  final String campusName;
  final String status; // 'pending', 'approved', 'rejected'
  final String message;
  final String adminNote;
  final String createdAt;

  MarkerRequest({
    required this.id,
    required this.userId,
    this.userName = '',
    this.userEmail = '',
    required this.campusId,
    this.campusName = '',
    required this.status,
    this.message = '',
    this.adminNote = '',
    this.createdAt = '',
  });

  factory MarkerRequest.fromJson(Map<String, dynamic> json) {
    // userId and campusId may be populated objects or plain strings
    final userObj = json['userId'];
    final campusObj = json['campusId'];

    return MarkerRequest(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: userObj is Map ? (userObj['_id']?.toString() ?? '') : (userObj?.toString() ?? ''),
      userName: userObj is Map ? (userObj['name'] ?? '') : '',
      userEmail: userObj is Map ? (userObj['email'] ?? '') : '',
      campusId: campusObj is Map ? (campusObj['_id']?.toString() ?? '') : (campusObj?.toString() ?? ''),
      campusName: campusObj is Map ? (campusObj['name'] ?? '') : '',
      status: json['status'] ?? 'pending',
      message: json['message'] ?? '',
      adminNote: json['adminNote'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
}
