// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers = (Serializers().toBuilder()
      ..add($AvailabilityInput.serializer)
      ..add($CommuteInput.serializer)
      ..add($SuccessEnvelope.serializer)
      ..add(AcceptReassignmentOffer200Response.serializer)
      ..add(AccountDeleted.serializer)
      ..add(AdminDecideVerificationRequest.serializer)
      ..add(AdminLoginRequest.serializer)
      ..add(AdminRevealPhoneRequest.serializer)
      ..add(AdminTransitionAlertRequest.serializer)
      ..add(AdminTransitionAlertRequestToEnum.serializer)
      ..add(Availability.serializer)
      ..add(AvailabilityDay.serializer)
      ..add(Commute.serializer)
      ..add(CommuteDay.serializer)
      ..add(CommuteStatusEnum.serializer)
      ..add(ConfirmRide200Response.serializer)
      ..add(CreateCommute201Response.serializer)
      ..add(CreateDocumentUploadUrl200Response.serializer)
      ..add(DeleteMe200Response.serializer)
      ..add(DocumentKind.serializer)
      ..add(DocumentUpload.serializer)
      ..add(DocumentUploadRequest.serializer)
      ..add(DocumentUploadRequestContentTypeEnum.serializer)
      ..add(DocumentsSubmit.serializer)
      ..add(DriverProfile.serializer)
      ..add(DriverProfileInput.serializer)
      ..add(DriverProfileVerificationStatusEnum.serializer)
      ..add(DriverVerification.serializer)
      ..add(DriverVerificationStatusEnum.serializer)
      ..add(EmergencyContact.serializer)
      ..add(EmergencyContactsInput.serializer)
      ..add(ErrorCode.serializer)
      ..add(ErrorEnvelope.serializer)
      ..add(ErrorEnvelopeError.serializer)
      ..add(ExchangeFirebaseToken200Response.serializer)
      ..add(FareActionInput.serializer)
      ..add(FareBid.serializer)
      ..add(FareBidActionEnum.serializer)
      ..add(FareBidByEnum.serializer)
      ..add(FareSession.serializer)
      ..add(FareSessionRoleEnum.serializer)
      ..add(FareSessionStatusEnum.serializer)
      ..add(FareSessionTurnEnum.serializer)
      ..add(FirebaseExchangeRequest.serializer)
      ..add(GeoPoint.serializer)
      ..add(GetAvailability200Response.serializer)
      ..add(GetDriverDocuments200Response.serializer)
      ..add(GetDriverProfile200Response.serializer)
      ..add(GetEmergencyContacts200Response.serializer)
      ..add(GetHealth200Response.serializer)
      ..add(GetMe200Response.serializer)
      ..add(GetRideFare200Response.serializer)
      ..add(GetTrip200Response.serializer)
      ..add(GetTripPosition200Response.serializer)
      ..add(GetWallet200Response.serializer)
      ..add(Health.serializer)
      ..add(HealthDatabaseEnum.serializer)
      ..add(HealthStatusEnum.serializer)
      ..add(Leg.serializer)
      ..add(ListCommutes200Response.serializer)
      ..add(ListFares200Response.serializer)
      ..add(ListPendingRatings200Response.serializer)
      ..add(ListReassignmentOffers200Response.serializer)
      ..add(ListRides200Response.serializer)
      ..add(ListTrips200Response.serializer)
      ..add(LocationBatch.serializer)
      ..add(LocationBatchResult.serializer)
      ..add(LocationSample.serializer)
      ..add(MatchingRunRequest.serializer)
      ..add(MatchingRunResult.serializer)
      ..add(MatchingRunResultEngineEnum.serializer)
      ..add(MemberStatus.serializer)
      ..add(Meta.serializer)
      ..add(PendingRating.serializer)
      ..add(PendingRatingRaterRoleEnum.serializer)
      ..add(Place.serializer)
      ..add(PushTokenRegistered.serializer)
      ..add(PushTokenRequest.serializer)
      ..add(PushTokenRequestPlatformEnum.serializer)
      ..add(RateRide201Response.serializer)
      ..add(Rating.serializer)
      ..add(RatingInput.serializer)
      ..add(RatingRaterRoleEnum.serializer)
      ..add(RatingTag.serializer)
      ..add(ReassignmentOffer.serializer)
      ..add(ReassignmentOfferStatusEnum.serializer)
      ..add(ReassignmentOfferTierEnum.serializer)
      ..add(RefreshRequest.serializer)
      ..add(RegisterPushToken200Response.serializer)
      ..add(RideInstance.serializer)
      ..add(RideStatus.serializer)
      ..add(Role.serializer)
      ..add(RunMatchingNow200Response.serializer)
      ..add(SimulateRequest.serializer)
      ..add(SosAlert.serializer)
      ..add(SosAlertStatusEnum.serializer)
      ..add(SosAlertTypeEnum.serializer)
      ..add(SosRequest.serializer)
      ..add(SosSafe200Response.serializer)
      ..add(SosTracking.serializer)
      ..add(SosTrackingStatusEnum.serializer)
      ..add(SosTrackingVehicle.serializer)
      ..add(TimeWindow.serializer)
      ..add(TokenPair.serializer)
      ..add(TokenPairTokenTypeEnum.serializer)
      ..add(TrackSos200Response.serializer)
      ..add(Trip.serializer)
      ..add(TripDriver.serializer)
      ..add(TripMember.serializer)
      ..add(TripStatus.serializer)
      ..add(UpdateMeRequest.serializer)
      ..add(UploadLocations200Response.serializer)
      ..add(User.serializer)
      ..add(Vehicle.serializer)
      ..add(VehiclePosition.serializer)
      ..add(Wallet.serializer)
      ..add(WalletEntry.serializer)
      ..add(WalletEntryEntryEnum.serializer)
      ..add(WalletRoleEnum.serializer)
      ..add(Weekday.serializer)
      ..add(WeeklySettlement.serializer)
      ..add(WeeklySettlementStatusEnum.serializer)
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Commute)]),
          () => ListBuilder<Commute>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(DocumentKind)]),
          () => ListBuilder<DocumentKind>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(DocumentKind)]),
          () => ListBuilder<DocumentKind>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(EmergencyContact)]),
          () => ListBuilder<EmergencyContact>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(EmergencyContact)]),
          () => ListBuilder<EmergencyContact>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(FareBid)]),
          () => ListBuilder<FareBid>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(FareSession)]),
          () => ListBuilder<FareSession>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(LocationSample)]),
          () => ListBuilder<LocationSample>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(PendingRating)]),
          () => ListBuilder<PendingRating>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(RatingTag)]),
          () => ListBuilder<RatingTag>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ReassignmentOffer)]),
          () => ListBuilder<ReassignmentOffer>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(RideInstance)]),
          () => ListBuilder<RideInstance>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Role)]),
          () => ListBuilder<Role>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(String)]),
          () => ListBuilder<String>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Trip)]),
          () => ListBuilder<Trip>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(TripMember)]),
          () => ListBuilder<TripMember>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(WalletEntry)]),
          () => ListBuilder<WalletEntry>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(WeeklySettlement)]),
          () => ListBuilder<WeeklySettlement>())
      ..addBuilderFactory(
          const FullType(
              BuiltMap, const [const FullType(String), const FullType(String)]),
          () => MapBuilder<String, String>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType.nullable(JsonObject)
          ]),
          () => MapBuilder<String, JsonObject?>())
      ..addBuilderFactory(
          const FullType(BuiltSet, const [const FullType(Weekday)]),
          () => SetBuilder<Weekday>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AvailabilityDay)]),
          () => ListBuilder<AvailabilityDay>())
      ..addBuilderFactory(
          const FullType(BuiltSet, const [const FullType(Weekday)]),
          () => SetBuilder<Weekday>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AvailabilityDay)]),
          () => ListBuilder<AvailabilityDay>())
      ..addBuilderFactory(
          const FullType(BuiltSet, const [const FullType(Weekday)]),
          () => SetBuilder<Weekday>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CommuteDay)]),
          () => ListBuilder<CommuteDay>())
      ..addBuilderFactory(
          const FullType(BuiltSet, const [const FullType(Weekday)]),
          () => SetBuilder<Weekday>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CommuteDay)]),
          () => ListBuilder<CommuteDay>()))
    .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
