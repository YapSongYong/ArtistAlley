import 'package:flutter/material.dart';

class AvatarModel {
  final String id;
  final String imagePath;

  const AvatarModel({
    required this.id,
    required this.imagePath,
  });
}

const List<AvatarModel> appAvatars = [
  AvatarModel(id: 'avatar_1', imagePath: 'assets/img/chiikawa.jpg'),
  AvatarModel(id: 'avatar_2', imagePath: 'assets/img/dylan.jpg'),
  AvatarModel(id: 'avatar_3', imagePath: 'assets/img/hachiware.jpg'),
  AvatarModel(id: 'avatar_4', imagePath: 'assets/img/ichigo.jpg'),
  AvatarModel(id: 'avatar_5', imagePath: 'assets/img/itadori.jpg'),
  AvatarModel(id: 'avatar_6', imagePath: 'assets/img/killua.jpg'),
];

AvatarModel? findAvatarById(String? id) {
  if (id == null) return null;
  try {
    return appAvatars.firstWhere((avatar) => avatar.id == id);
  } catch (_) {
    return null;
  }
}
