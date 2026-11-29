import 'package:equatable/equatable.dart';


enum YesNo { yes, no, unspecified }

enum MusicPolicy { allowed, none, driverDecides, unspecified }

enum SmokingPolicy { allowed, prohibited, unspecified }

enum PetsPolicy { allowed, notAllowed, unspecified }

enum LuggageSize { none, small, medium, large, unspecified }

enum Conversation { friendly, quiet, noPreference, unspecified }

class Amenities extends Equatable {
  const Amenities({
    this.airConditioning = YesNo.unspecified,
    this.audioSystem = YesNo.unspecified,
    this.music = MusicPolicy.unspecified,
    this.smoking = SmokingPolicy.unspecified,
    this.pets = PetsPolicy.unspecified,
    this.luggage = LuggageSize.unspecified,
    this.childSeat = YesNo.unspecified,
    this.conversation = Conversation.unspecified,
  });

  final YesNo airConditioning;
  final YesNo audioSystem;
  final MusicPolicy music;
  final SmokingPolicy smoking;
  final PetsPolicy pets;
  final LuggageSize luggage;
  final YesNo childSeat;
  final Conversation conversation;

  Amenities copyWith({
    YesNo? airConditioning,
    YesNo? audioSystem,
    MusicPolicy? music,
    SmokingPolicy? smoking,
    PetsPolicy? pets,
    LuggageSize? luggage,
    YesNo? childSeat,
    Conversation? conversation,
  }) =>
      Amenities(
        airConditioning: airConditioning ?? this.airConditioning,
        audioSystem: audioSystem ?? this.audioSystem,
        music: music ?? this.music,
        smoking: smoking ?? this.smoking,
        pets: pets ?? this.pets,
        luggage: luggage ?? this.luggage,
        childSeat: childSeat ?? this.childSeat,
        conversation: conversation ?? this.conversation,
      );

  @override
  List<Object?> get props => [airConditioning, audioSystem, music, smoking, pets, luggage, childSeat, conversation];
}
