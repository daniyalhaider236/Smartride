//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:smartride_api/src/date_serializer.dart';
import 'package:smartride_api/src/model/date.dart';

import 'package:smartride_api/src/model/accept_reassignment_offer200_response.dart';
import 'package:smartride_api/src/model/account_deleted.dart';
import 'package:smartride_api/src/model/admin_decide_verification_request.dart';
import 'package:smartride_api/src/model/admin_login_request.dart';
import 'package:smartride_api/src/model/admin_reveal_phone_request.dart';
import 'package:smartride_api/src/model/admin_transition_alert_request.dart';
import 'package:smartride_api/src/model/availability.dart';
import 'package:smartride_api/src/model/availability_day.dart';
import 'package:smartride_api/src/model/availability_input.dart';
import 'package:smartride_api/src/model/commute.dart';
import 'package:smartride_api/src/model/commute_day.dart';
import 'package:smartride_api/src/model/commute_input.dart';
import 'package:smartride_api/src/model/confirm_ride200_response.dart';
import 'package:smartride_api/src/model/create_commute201_response.dart';
import 'package:smartride_api/src/model/create_document_upload_url200_response.dart';
import 'package:smartride_api/src/model/delete_me200_response.dart';
import 'package:smartride_api/src/model/document_kind.dart';
import 'package:smartride_api/src/model/document_upload.dart';
import 'package:smartride_api/src/model/document_upload_request.dart';
import 'package:smartride_api/src/model/documents_submit.dart';
import 'package:smartride_api/src/model/driver_profile.dart';
import 'package:smartride_api/src/model/driver_profile_input.dart';
import 'package:smartride_api/src/model/driver_verification.dart';
import 'package:smartride_api/src/model/emergency_contact.dart';
import 'package:smartride_api/src/model/emergency_contacts_input.dart';
import 'package:smartride_api/src/model/error_code.dart';
import 'package:smartride_api/src/model/error_envelope.dart';
import 'package:smartride_api/src/model/error_envelope_error.dart';
import 'package:smartride_api/src/model/exchange_firebase_token200_response.dart';
import 'package:smartride_api/src/model/fare_action_input.dart';
import 'package:smartride_api/src/model/fare_bid.dart';
import 'package:smartride_api/src/model/fare_session.dart';
import 'package:smartride_api/src/model/firebase_exchange_request.dart';
import 'package:smartride_api/src/model/geo_point.dart';
import 'package:smartride_api/src/model/get_availability200_response.dart';
import 'package:smartride_api/src/model/get_driver_documents200_response.dart';
import 'package:smartride_api/src/model/get_driver_profile200_response.dart';
import 'package:smartride_api/src/model/get_emergency_contacts200_response.dart';
import 'package:smartride_api/src/model/get_health200_response.dart';
import 'package:smartride_api/src/model/get_me200_response.dart';
import 'package:smartride_api/src/model/get_ride_fare200_response.dart';
import 'package:smartride_api/src/model/get_trip200_response.dart';
import 'package:smartride_api/src/model/get_trip_position200_response.dart';
import 'package:smartride_api/src/model/get_wallet200_response.dart';
import 'package:smartride_api/src/model/health.dart';
import 'package:smartride_api/src/model/leg.dart';
import 'package:smartride_api/src/model/list_commutes200_response.dart';
import 'package:smartride_api/src/model/list_fares200_response.dart';
import 'package:smartride_api/src/model/list_pending_ratings200_response.dart';
import 'package:smartride_api/src/model/list_reassignment_offers200_response.dart';
import 'package:smartride_api/src/model/list_rides200_response.dart';
import 'package:smartride_api/src/model/list_trips200_response.dart';
import 'package:smartride_api/src/model/location_batch.dart';
import 'package:smartride_api/src/model/location_batch_result.dart';
import 'package:smartride_api/src/model/location_sample.dart';
import 'package:smartride_api/src/model/matching_run_request.dart';
import 'package:smartride_api/src/model/matching_run_result.dart';
import 'package:smartride_api/src/model/member_status.dart';
import 'package:smartride_api/src/model/meta.dart';
import 'package:smartride_api/src/model/pending_rating.dart';
import 'package:smartride_api/src/model/place.dart';
import 'package:smartride_api/src/model/push_token_registered.dart';
import 'package:smartride_api/src/model/push_token_request.dart';
import 'package:smartride_api/src/model/rate_ride201_response.dart';
import 'package:smartride_api/src/model/rating.dart';
import 'package:smartride_api/src/model/rating_input.dart';
import 'package:smartride_api/src/model/rating_tag.dart';
import 'package:smartride_api/src/model/reassignment_offer.dart';
import 'package:smartride_api/src/model/refresh_request.dart';
import 'package:smartride_api/src/model/register_push_token200_response.dart';
import 'package:smartride_api/src/model/ride_instance.dart';
import 'package:smartride_api/src/model/ride_status.dart';
import 'package:smartride_api/src/model/role.dart';
import 'package:smartride_api/src/model/run_matching_now200_response.dart';
import 'package:smartride_api/src/model/simulate_request.dart';
import 'package:smartride_api/src/model/sos_alert.dart';
import 'package:smartride_api/src/model/sos_request.dart';
import 'package:smartride_api/src/model/sos_safe200_response.dart';
import 'package:smartride_api/src/model/sos_tracking.dart';
import 'package:smartride_api/src/model/sos_tracking_vehicle.dart';
import 'package:smartride_api/src/model/success_envelope.dart';
import 'package:smartride_api/src/model/time_window.dart';
import 'package:smartride_api/src/model/token_pair.dart';
import 'package:smartride_api/src/model/track_sos200_response.dart';
import 'package:smartride_api/src/model/trip.dart';
import 'package:smartride_api/src/model/trip_driver.dart';
import 'package:smartride_api/src/model/trip_member.dart';
import 'package:smartride_api/src/model/trip_status.dart';
import 'package:smartride_api/src/model/update_me_request.dart';
import 'package:smartride_api/src/model/upload_locations200_response.dart';
import 'package:smartride_api/src/model/user.dart';
import 'package:smartride_api/src/model/vehicle.dart';
import 'package:smartride_api/src/model/vehicle_position.dart';
import 'package:smartride_api/src/model/wallet.dart';
import 'package:smartride_api/src/model/wallet_entry.dart';
import 'package:smartride_api/src/model/weekday.dart';
import 'package:smartride_api/src/model/weekly_settlement.dart';

part 'serializers.g.dart';

@SerializersFor([
  AcceptReassignmentOffer200Response,
  AccountDeleted,
  AdminDecideVerificationRequest,
  AdminLoginRequest,
  AdminRevealPhoneRequest,
  AdminTransitionAlertRequest,
  Availability,
  AvailabilityDay,
  AvailabilityInput,$AvailabilityInput,
  Commute,
  CommuteDay,
  CommuteInput,$CommuteInput,
  ConfirmRide200Response,
  CreateCommute201Response,
  CreateDocumentUploadUrl200Response,
  DeleteMe200Response,
  DocumentKind,
  DocumentUpload,
  DocumentUploadRequest,
  DocumentsSubmit,
  DriverProfile,
  DriverProfileInput,
  DriverVerification,
  EmergencyContact,
  EmergencyContactsInput,
  ErrorCode,
  ErrorEnvelope,
  ErrorEnvelopeError,
  ExchangeFirebaseToken200Response,
  FareActionInput,
  FareBid,
  FareSession,
  FirebaseExchangeRequest,
  GeoPoint,
  GetAvailability200Response,
  GetDriverDocuments200Response,
  GetDriverProfile200Response,
  GetEmergencyContacts200Response,
  GetHealth200Response,
  GetMe200Response,
  GetRideFare200Response,
  GetTrip200Response,
  GetTripPosition200Response,
  GetWallet200Response,
  Health,
  Leg,
  ListCommutes200Response,
  ListFares200Response,
  ListPendingRatings200Response,
  ListReassignmentOffers200Response,
  ListRides200Response,
  ListTrips200Response,
  LocationBatch,
  LocationBatchResult,
  LocationSample,
  MatchingRunRequest,
  MatchingRunResult,
  MemberStatus,
  Meta,
  PendingRating,
  Place,
  PushTokenRegistered,
  PushTokenRequest,
  RateRide201Response,
  Rating,
  RatingInput,
  RatingTag,
  ReassignmentOffer,
  RefreshRequest,
  RegisterPushToken200Response,
  RideInstance,
  RideStatus,
  Role,
  RunMatchingNow200Response,
  SimulateRequest,
  SosAlert,
  SosRequest,
  SosSafe200Response,
  SosTracking,
  SosTrackingVehicle,
  SuccessEnvelope,$SuccessEnvelope,
  TimeWindow,
  TokenPair,
  TrackSos200Response,
  Trip,
  TripDriver,
  TripMember,
  TripStatus,
  UpdateMeRequest,
  UploadLocations200Response,
  User,
  Vehicle,
  VehiclePosition,
  Wallet,
  WalletEntry,
  Weekday,
  WeeklySettlement,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(String)]),
        () => MapBuilder<String, String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(EmergencyContact)]),
        () => ListBuilder<EmergencyContact>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(FareBid)]),
        () => ListBuilder<FareBid>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(WeeklySettlement)]),
        () => ListBuilder<WeeklySettlement>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(PendingRating)]),
        () => ListBuilder<PendingRating>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Commute)]),
        () => ListBuilder<Commute>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Role)]),
        () => ListBuilder<Role>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(LocationSample)]),
        () => ListBuilder<LocationSample>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(RatingTag)]),
        () => ListBuilder<RatingTag>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AvailabilityDay)]),
        () => ListBuilder<AvailabilityDay>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ReassignmentOffer)]),
        () => ListBuilder<ReassignmentOffer>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(FareSession)]),
        () => ListBuilder<FareSession>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltSet, [FullType(Weekday)]),
        () => SetBuilder<Weekday>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(TripMember)]),
        () => ListBuilder<TripMember>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(RideInstance)]),
        () => ListBuilder<RideInstance>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType.nullable(JsonObject)]),
        () => MapBuilder<String, JsonObject?>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CommuteDay)]),
        () => ListBuilder<CommuteDay>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Trip)]),
        () => ListBuilder<Trip>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(DocumentKind)]),
        () => ListBuilder<DocumentKind>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(WalletEntry)]),
        () => ListBuilder<WalletEntry>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(String)]),
        () => ListBuilder<String>(),
      )
      ..add(AvailabilityInput.serializer)
      ..add(CommuteInput.serializer)
      ..add(SuccessEnvelope.serializer)
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
