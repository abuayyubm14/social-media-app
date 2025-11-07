import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfileEvent extends ProfileEvent {
  final String userId;

  const LoadProfileEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UpdateProfileEvent extends ProfileEvent {
  final String? displayName;
  final String? bio;
  final String? photoUrl;

  const UpdateProfileEvent({this.displayName, this.bio, this.photoUrl});

  @override
  List<Object?> get props => [displayName, bio, photoUrl];
}

class FollowUserEvent extends ProfileEvent {
  final String userId;

  const FollowUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UnfollowUserEvent extends ProfileEvent {
  final String userId;

  const UnfollowUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
