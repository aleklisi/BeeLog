module Update.Feeding exposing (updateFeeding)

import Dict
import List
import ModelUpdate
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Feeding.Record as Feeding


updateFeeding : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateFeeding msg model =
    case msg of
        UpdateFeedingFormDate value ->
            Just (setFeedingForm model (\slice -> { slice | feedingFormDate = value, feedingFormError = Nothing }), Cmd.none)

        UpdateFeedingFormType value ->
            Just (setFeedingForm model (\slice -> { slice | feedingFormType = value, feedingFormError = Nothing }), Cmd.none)

        UpdateFeedingFormAmount value ->
            Just (setFeedingForm model (\slice -> { slice | feedingFormAmount = value, feedingFormError = Nothing }), Cmd.none)

        UpdateFeedingFormUnit value ->
            Just (setFeedingForm model (\slice -> { slice | feedingFormUnit = value, feedingFormError = Nothing }), Cmd.none)

        UpdateFeedingFormNote value ->
            Just (setFeedingForm model (\slice -> { slice | feedingFormNote = value, feedingFormError = Nothing }), Cmd.none)

        UpdateWinteringFormDate value ->
            Just (setFeedingForm model (\slice -> { slice | feedingWinteringFormDate = value, feedingWinteringFormError = Nothing }), Cmd.none)

        UpdateWinteringFormStatus value ->
            Just (setFeedingForm model (\slice -> { slice | feedingWinteringStatus = value, feedingWinteringFormError = Nothing }), Cmd.none)

        UpdateWinteringFormStrength value ->
            Just (setFeedingForm model (\slice -> { slice | feedingWinteringStrength = value, feedingWinteringFormError = Nothing }), Cmd.none)

        UpdateWinteringFormCleansingFlightDate value ->
            Just (setFeedingForm model (\slice -> { slice | feedingWinteringCleansingFlightDate = value, feedingWinteringFormError = Nothing }), Cmd.none)

        UpdateWinteringFormLossReason value ->
            Just (setFeedingForm model (\slice -> { slice | feedingWinteringLossReason = value, feedingWinteringFormError = Nothing }), Cmd.none)

        UpdateWinteringFormNote value ->
            Just (setFeedingForm model (\slice -> { slice | feedingWinteringNote = value, feedingWinteringFormError = Nothing }), Cmd.none)

        SetFeedingSeason value ->
            Just (setFeedingForm model (\slice -> { slice | feedingSeason = value }), Cmd.none)

        SetFeedingDateFrom value ->
            Just (setFeedingForm model (\slice -> { slice | feedingDateFrom = value }), Cmd.none)

        SetFeedingDateTo value ->
            Just (setFeedingForm model (\slice -> { slice | feedingDateTo = value }), Cmd.none)

        SetFeedingDateRange from value ->
            Just (setFeedingForm model (\slice -> { slice | feedingDateFrom = from, feedingDateTo = value }), Cmd.none)

        SetWinteringSeason value ->
            Just (setFeedingForm model (\slice -> { slice | winteringSeason = value }), Cmd.none)

        ExportFeedingWinteringCsv apiaryId ->
            let
                hives =
                    List.filter (\hive -> hive.apiaryId == apiaryId) model.data.hives

                hiveRefs =
                    List.map (\hive -> { id = hive.id, name = hive.name }) hives

                feedingEntries =
                    List.map
                        (\hive ->
                            ( hive
                            , Dict.get hive.id model.data.notesByHive
                                |> Maybe.withDefault []
                                |> List.filterMap (\note -> Feeding.parseFeedingNote note.text)
                            )
                        )
                        hiveRefs

                winteringEntries =
                    List.map
                        (\hive ->
                            ( hive
                            , Dict.get hive.id model.data.notesByHive
                                |> Maybe.withDefault []
                                |> List.filterMap (\note -> Feeding.parseWinteringNote note.text)
                            )
                        )
                        hiveRefs

                feedingSeason =
                    Feeding.effectiveFeedingSeason model.commercialHive.feedingSeason model.shell.currentDate

                winteringSeason =
                    Feeding.effectiveWinteringSeason model.commercialHive.winteringSeason model.shell.currentDate

                rows =
                    Feeding.buildSummaryRows feedingSeason model.commercialHive.feedingDateFrom model.commercialHive.feedingDateTo winteringSeason hiveRefs feedingEntries winteringEntries

                content =
                    Feeding.feedingWinteringCsv (model.shell.language == EN) rows
            in
            Just ( model, jsDownloadCsv { fileName = "karmienie-zimowla.csv", content = content } )

        SubmitFeedingEntry apiaryId hiveId input ->
            case validateFeeding input of
                Err err ->
                    Just (setFeedingForm model (\slice -> { slice | feedingFormError = Just err }), Cmd.none)

                Ok record ->
                    let
                        ( authorId, authorEmail ) =
                            case model.shell.authState of
                                LoggedIn user ->
                                    ( user.uid, user.email )

                                _ ->
                                    ( "", "" )

                        note =
                            Feeding.formatFeedingNote record

                        resetModel =
                            setFeedingForm model
                                (\slice ->
                                    { slice
                                        | feedingFormDate = ""
                                        , feedingFormAmount = ""
                                        , feedingFormNote = ""
                                        , feedingFormError = Nothing
                                        , feedingSaving = False
                                    }
                                )

                        saveCmd =
                            jsSaveNote
                                { apiaryId = apiaryId
                                , hiveId = hiveId
                                , text = note
                                , authorId = authorId
                                , authorEmail = authorEmail
                                , tags = [ "karmienie" ]
                                }
                    in
                    Just ( resetModel, saveCmd )

        SubmitWinteringEntry apiaryId hiveId input ->
            case validateWintering input of
                Err err ->
                    Just (setFeedingForm model (\slice -> { slice | feedingWinteringFormError = Just err }), Cmd.none)

                Ok record ->
                    let
                        ( authorId, authorEmail ) =
                            case model.shell.authState of
                                LoggedIn user ->
                                    ( user.uid, user.email )

                                _ ->
                                    ( "", "" )

                        note =
                            Feeding.formatWinteringNote record

                        resetModel =
                            setFeedingForm model
                                (\slice ->
                                    { slice
                                        | feedingWinteringFormDate = ""
                                        , feedingWinteringStrength = ""
                                        , feedingWinteringCleansingFlightDate = ""
                                        , feedingWinteringLossReason = ""
                                        , feedingWinteringNote = ""
                                        , feedingWinteringFormError = Nothing
                                        , feedingWinteringSaving = False
                                    }
                                )

                        saveCmd =
                            jsSaveNote
                                { apiaryId = apiaryId
                                , hiveId = hiveId
                                , text = note
                                , authorId = authorId
                                , authorEmail = authorEmail
                                , tags = []
                                }
                    in
                    Just ( resetModel, saveCmd )

        FeedingLoadApiaryNotes apiaryId ->
            let
                hives =
                    List.filter (\hive -> hive.apiaryId == apiaryId) model.data.hives
            in
            Just
                ( setFeedingForm model
                    (\slice ->
                        { slice
                            | feedingNotesLoadedApiaryId = Just apiaryId
                            , feedingNotesLoading = not (List.isEmpty hives)
                            , feedingLoadedHiveIds = []
                        }
                    )
                , if List.isEmpty hives then
                    Cmd.none

                  else
                    Cmd.batch (List.map (\hive -> jsLoadNotes { apiaryId = apiaryId, hiveId = hive.id }) hives)
                )

        ToggleCommercialSubView apiaryId CHSubViewKarmienie ->
            let
                alreadyLoaded =
                    model.commercialHive.feedingNotesLoadedApiaryId == Just apiaryId && model.commercialHive.feedingNotesLoading == False
            in
            if alreadyLoaded then
                Just ( setFeedingForm model (\slice -> { slice | commercialHiveSubView = CHSubViewKarmienie }), Cmd.none )

            else
                case updateFeeding (FeedingLoadApiaryNotes apiaryId) model of
                    Just ( loadedModel, loadCmd ) ->
                        Just ( ModelUpdate.updateCommercialHive (\slice -> { slice | commercialHiveSubView = CHSubViewKarmienie }) loadedModel, loadCmd )

                    Nothing ->
                        Just ( setFeedingForm model (\slice -> { slice | commercialHiveSubView = CHSubViewKarmienie }), Cmd.none )

        _ ->
            Nothing


setFeedingForm : Model -> (CommercialHiveModel -> CommercialHiveModel) -> Model
setFeedingForm model updater =
    ModelUpdate.updateCommercialHive updater model


validateFeeding : Feeding.FeedingFormInput -> Result String Feeding.FeedingRecord
validateFeeding input =
    if not (Feeding.isValidDate input.date) then
        Err "Podaj prawidłową datę karmienia."

    else if not (Feeding.isFeedingType input.feedType) then
        Err "Wybierz poprawny rodzaj karmienia."

    else if not (Feeding.isValidAmount input.amount) then
        Err "Podaj prawidłową ilość większą od zero."

    else if input.unit /= "l" && input.unit /= "kg" then
        Err "Wybierz poprawną jednostkę."

    else
        let
            season =
                Feeding.feedingSeasonForDate input.date
         in
        Ok
            { date = input.date
            , feedType = input.feedType
            , amount = Maybe.withDefault 0 (String.toFloat (String.trim input.amount))
            , unit = input.unit
            , season = season
            , note = input.note
            }


validateWintering : Feeding.WinteringFormInput -> Result String Feeding.WinteringRecord
validateWintering input =
    if not (Feeding.isValidDate input.date) then
        Err "Podaj prawidłową datę zimowania."

    else if not (Feeding.isWinteringStatus input.status) then
        Err "Wybierz poprawny status zimowania."

    else if input.strength /= "" && (not (Feeding.isValidStrength input.strength) || (String.toInt input.strength |> Maybe.withDefault 0) < 1 || (String.toInt input.strength |> Maybe.withDefault 0) > 5) then
        Err "Siła kolonii musi być liczbą od 1 do 5."

    else if input.cleansingFlightDate /= "" && not (Feeding.isValidDate input.cleansingFlightDate) then
        Err "Podaj prawidłową datę oblotu (RRRR-MM-DD) lub zostaw puste."

    else
        let
            season =
                if String.trim input.season == "" then
                    Feeding.winteringSeasonForDate input.date

                else
                    input.season

            strength =
                if String.trim input.strength == "" then
                    Nothing

                else
                    String.toInt input.strength

            cleansingFlightDate =
                if String.trim input.cleansingFlightDate == "" then
                    Nothing

                else
                    Just input.cleansingFlightDate

            lossReason =
                if String.trim input.lossReason == "" then
                    Nothing

                else
                    Just input.lossReason
        in
        Ok
            { date = input.date
            , season = season
            , status = input.status
            , strength = strength
            , cleansingFlightDate = cleansingFlightDate
            , lossReason = lossReason
            , note = input.note
            }