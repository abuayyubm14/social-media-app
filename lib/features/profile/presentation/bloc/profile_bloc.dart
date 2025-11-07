import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/error/failures.dart';
import 'package:social_media_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:social_media_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:social_media_app/features/profile/presentation/bloc/profile_event.dart';
import 'package:social_media_app/features/profile/presentation/bloc/profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;

  ProfileBloc({
    required AuthRepository authRepository,
    required ProfileRepository profileRepository,
  }) : _authRepository = authRepository,
       _profileRepository = profileRepository,
       super(ProfileInitial()) {
    on<LoadProfileEvent>(_onLoadProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<FollowUserEvent>(_onFollowUser);
    on<UnfollowUserEvent>(_onUnfollowUser);
  }

  Future<void> _onLoadProfile(
    LoadProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(ProfileLoading());
      final currentUser = await _authRepository.getCurrentUser();
      final user = await _profileRepository.getUser(event.userId);
      final followers = await _profileRepository.getFollowers(event.userId);
      final following = await _profileRepository.getFollowing(event.userId);

      if (user != null && currentUser != null) {
        emit(
          ProfileLoaded(
            user: user,
            followers: followers,
            following: following,
            isCurrentUser: currentUser.id == user.id,
          ),
        );
      } else {
        emit(const ProfileError('User not found'));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      if (state is ProfileLoaded) {
        final currentState = state as ProfileLoaded;
        emit(ProfileLoading());

        await _authRepository.updateUserProfile(
          userId: currentState.user.id,
          displayName: event.displayName,
          photoUrl: event.photoUrl,
          bio: event.bio,
        );

        add(LoadProfileEvent(currentState.user.id));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onFollowUser(
    FollowUserEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      if (state is ProfileLoaded) {
        final currentUser = await _authRepository.getCurrentUser();
        if (currentUser == null) {
          emit(const ProfileError('User not authenticated'));
          return;
        }

        await _profileRepository.followUser(
          followerId: currentUser.id,
          userId: event.userId,
        );

        add(LoadProfileEvent(event.userId));
      }
    } on ServerFailure catch (e) {
      emit(ProfileError(e.message));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUnfollowUser(
    UnfollowUserEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      if (state is ProfileLoaded) {
        final currentUser = await _authRepository.getCurrentUser();
        if (currentUser == null) {
          emit(const ProfileError('User not authenticated'));
          return;
        }

        await _profileRepository.unfollowUser(
          followerId: currentUser.id,
          userId: event.userId,
        );

        add(LoadProfileEvent(event.userId));
      }
    } on ServerFailure catch (e) {
      emit(ProfileError(e.message));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
