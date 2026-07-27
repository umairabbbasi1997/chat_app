import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.uid,
    required super.name,
    required super.email,
    required super.createdAt,
  });

  factory AppUserModel.fromMap(Map<String, dynamic> map, String documentId) {
    final rawTimestamp = map['createdAt'];
    return AppUserModel(
      uid: documentId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      createdAt: rawTimestamp is Timestamp ? rawTimestamp.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
