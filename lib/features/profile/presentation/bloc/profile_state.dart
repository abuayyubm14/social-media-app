import 'package:equatable/equatable.dart';
import 'package:social_media_app/features/auth/domain/entities/user_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserModel user;
  final List<UserModel> followers;
  final List<UserModel> following;
  final bool isCurrentUser;

  const ProfileLoaded({
    required this.user,
    required this.followers,
    required this.following,
    required this.isCurrentUser,
  });

  @override
  List<Object?> get props => [user, followers, following, isCurrentUser];
}

class ProfileError extends ProfileState {
  final String message;

  const ProfileError(this.message);

  @override
  List<Object?> get props => [message];
}
