class UserRequest {
  final String dateTime;
  final String requestedByUserName;
  final String requestedByUserId;
  final bool isApproved;
  final bool isRejected;
  UserRequest({
    required this.dateTime,
    required this.requestedByUserName,
    required this.requestedByUserId,
    required this.isApproved,
    this.isRejected = false
  });

  Map<String, dynamic> toMap() {
    return {
      'dateTime': dateTime,
      'requestedByUserName': requestedByUserName,
      'requestedByUserId': requestedByUserId,
      'isApproved': isApproved,
      'isRejected': isRejected
    };
  }

  factory UserRequest.fromMap(Map<String, dynamic> map) {
    return UserRequest(
      dateTime: map['dateTime'] ?? '',
      requestedByUserName: map['requestedByUserName'] ?? '',
      requestedByUserId: map['requestedByUserID'] ?? "",
      isApproved: map['isApproved'] ?? false,
      isRejected: map['isRejected'] ?? false
    );
  }
}
