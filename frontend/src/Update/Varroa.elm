module Update.Varroa exposing (updateVarroa)

import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Types.Helpers exposing (..)
import Update.Hive exposing (refreshSpecialNotesForHive)
import Varroa.Measurement as VarroaMeasurement
import Varroa.Treatment as VarroaTreatment


updateVarroa : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateVarroa msg model =
    case msg of
        ToggleVarroaSubView apiaryId subView ->
            Just
                (if subView == CHSubViewVarroa then
                    if model.varroaLoadedApiaryId == Just apiaryId && model.varroaError == Nothing then
                        ( { model | commercialHiveSubView = subView, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "", varroaChartMethod = Nothing }, Cmd.none )

                    else
                        let
                            ( defaultFrom, defaultTo ) =
                                defaultVarroaDateRange model.currentDate
                        in
                        ( { model
                            | commercialHiveSubView = subView
                            , varroaSelectedHiveId = Nothing
                            , varroaChartDateFrom = defaultFrom
                            , varroaChartDateTo = defaultTo
                            , varroaChartMethod = Nothing
                            , varroaLoadedApiaryId = Just apiaryId
                            , varroaLoading = True
                            , varroaError = Nothing
                          }
                        , jsLoadVarroaMeasurements { apiaryId = apiaryId }
                        )

                 else
                    ( { model | commercialHiveSubView = subView, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "", varroaChartMethod = Nothing }, Cmd.none )
                )

        VarroaLoadMeasurements ->
            Just
                ( { model | varroaLoading = True, varroaError = Nothing }, jsLoadVarroaMeasurements { apiaryId = model.varroaLoadedApiaryId |> Maybe.withDefault "" } )

        VarroaMeasurementsReceived result ->
            Just
                (case result of
                    Ok data ->
                        ( { model
                            | varroaMeasurements = data.hives
                            , varroaLoading = False
                            , varroaError = Nothing
                            , varroaLoadedApiaryId = Just data.apiaryId
                            , varroaIgnoredCount = data.ignoredCount
                          }
                        , Cmd.none
                        )

                    Err err ->
                        ( { model | varroaLoading = False, varroaError = Just err }, Cmd.none )
                )

        VarroaLoadMeasurementsFinished ->
            Just
                ( { model | varroaLoading = False }, Cmd.none )

        VarroaMeasurementError err ->
            Just
                ( { model | varroaError = Just err, varroaLoading = False }, Cmd.none )

        UpdateVarroaFormInsertionDate val ->
            Just
                ( { model | varroaFormInsertionDate = val, varroaFormError = Nothing }, Cmd.none )

        UpdateVarroaFormRemovalDate val ->
            Just
                ( { model | varroaFormRemovalDate = val, varroaFormError = Nothing }, Cmd.none )

        UpdateVarroaFormMiteCount val ->
            Just
                ( { model | varroaFormMiteCount = val, varroaFormError = Nothing }, Cmd.none )

        UpdateVarroaFormBeeCount val ->
            Just
                ( { model | varroaFormBeeCount = val, varroaFormError = Nothing }, Cmd.none )

        UpdateVarroaFormResultPreview val ->
            Just
                ( { model | varroaFormResultPreview = val }, Cmd.none )

        SetApiaryVarroaMethod apiaryId rawMethod ->
            Just
                (let
                    normalizedMethod =
                        if rawMethod == "na100pszczol" then
                            "na100pszczol"

                        else
                            "osyp"

                    targetApiary =
                        List.head (List.filter (\a -> a.id == apiaryId) model.apiaries)
                 in
                 case targetApiary of
                    Just apiary ->
                        if apiary.apiaryType == "trutowisko" then
                            ( model, Cmd.none )

                        else
                            ( { model
                                | apiaries =
                                    List.map
                                        (\a ->
                                            if a.id == apiaryId then
                                                { a | varroaMonitoringMethod = normalizedMethod }

                                            else
                                                a
                                        )
                                        model.apiaries
                                , varroaFormError = Nothing
                                , varroaFormResultPreview = ""
                                , varroaChartMethod = Nothing
                              }
                            , jsUpdateApiary { apiaryId = apiary.id, name = apiary.name, varroaMonitoringMethod = normalizedMethod }
                            )

                    Nothing ->
                        ( model, Cmd.none )
                )

        SelectVarroaChartMethod rawMethod ->
            Just
                ( { model
                    | varroaChartMethod =
                        Just
                            (if rawMethod == "na100pszczol" then
                                "na100pszczol"

                             else
                                "osyp"
                            )
                  }
                , Cmd.none
                )

        SelectVarroaHive hiveId ->
            Just
                ( { model
                    | varroaSelectedHiveId =
                        if hiveId == "" then
                            Nothing

                        else
                            Just hiveId
                  }
                , Cmd.none
                )

        ClearVarroaSelection ->
            Just
                ( { model | varroaSelectedHiveId = Nothing }, Cmd.none )

        UpdateVarroaChartDateFrom val ->
            Just
                ( { model | varroaChartDateFrom = val }, Cmd.none )

        UpdateVarroaChartDateTo val ->
            Just
                ( { model | varroaChartDateTo = val }, Cmd.none )

        ClearVarroaChartDateRange ->
            Just
                ( { model | varroaChartDateFrom = "", varroaChartDateTo = "" }, Cmd.none )

        VarroaWholeSeason ->
            Just
                ( let
                    year =
                        String.left 4 model.currentDate
                  in
                  ( { model | varroaChartDateFrom = year ++ "-03-01", varroaChartDateTo = year ++ "-11-30" }, Cmd.none )
                )

        SaveVarroaMeasurement apiaryId selectedHiveId ->
            Just
                (let
                    apiary =
                        List.head (List.filter (\a -> a.id == apiaryId) model.apiaries)

                    method =
                        apiary |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "osyp"

                    selectedHive =
                        List.head (List.filter (\h -> h.id == selectedHiveId) model.hives)

                    hiveMonitored =
                        selectedHive |> Maybe.map .varroaMonitoringEnabled |> Maybe.withDefault False
                 in
                 case ( apiary, selectedHive, hiveMonitored ) of
                    ( Just _, Just hive, True ) ->
                        let
                            insertionDate =
                                if method == "osyp" then
                                    model.varroaFormInsertionDate

                                else if String.trim model.varroaFormInsertionDate == "" then
                                    model.currentDate

                                else
                                    model.varroaFormInsertionDate

                            removalDate =
                                if method == "osyp" then
                                    model.varroaFormRemovalDate

                                else
                                    model.currentDate

                            miteCountStr =
                                String.trim model.varroaFormMiteCount

                            beeCount =
                                model.varroaFormBeeCount

                            miteCount =
                                String.toFloat (String.replace "," "." miteCountStr)
                        in
                        case ( method, miteCount, ( insertionDate, removalDate ) ) of
                            ( "osyp", Just mc, ( insDate, remDate ) ) ->
                                if mc < 0 then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Mite count cannot be negative."

                                                 else
                                                    "Liczba roztoczy nie może być ujemna."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if String.trim insDate == "" || String.trim remDate == "" then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Please fill in both dates."

                                                 else
                                                    "Wypełnij obie daty."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if not (isValidWorkFrameDate insDate) || not (isValidWorkFrameDate remDate) then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Enter valid dates."

                                                 else
                                                    "Podaj poprawne daty."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if isFutureWorkFrameDate model.currentDate insDate || isFutureWorkFrameDate model.currentDate remDate then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Measurement dates cannot be in the future."

                                                 else
                                                    "Daty pomiaru nie mogą być w przyszłości."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if remDate < insDate then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Removal date must not be earlier than insertion date."

                                                 else
                                                    "Data wyjęcia nie może być wcześniejsza niż data włożenia."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if remDate == insDate then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Measurement period must be at least one day."

                                                 else
                                                    "Okres pomiaru musi wynosić co najmniej jeden dzień."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else
                                    let
                                        days =
                                            case ( parseDate insDate, parseDate remDate ) of
                                                ( Just ( iy, im, id ), Just ( ry, rm, rd ) ) ->
                                                    dateToDays ry rm rd - dateToDays iy im id

                                                _ ->
                                                    1

                                        dailyDrop =
                                            VarroaMeasurement.calcOsypResult mc days

                                        resultText =
                                            if model.language == EN then
                                                String.fromFloat dailyDrop ++ " mites/day"

                                            else
                                                String.fromFloat dailyDrop ++ " roztoczy/dzień"

                                        noteText =
                                            VarroaMeasurement.formatNoteOsyp insDate remDate mc dailyDrop

                                        tags =
                                            [ "varroa" ]

                                        authorId =
                                            case model.authState of
                                                LoggedIn u ->
                                                    u.uid

                                                _ ->
                                                    ""

                                        authorEmail =
                                            case model.authState of
                                                LoggedIn u ->
                                                    u.email

                                                _ ->
                                                    ""
                                    in
                                    ( { model
                                        | varroaFormResultPreview = resultText
                                        , varroaFormError = Nothing
                                      }
                                    , jsSaveVarroaMeasurement
                                        { apiaryId = apiaryId
                                        , hiveId = hive.id
                                        , text = noteText
                                        , authorId = authorId
                                        , authorEmail = authorEmail
                                        , tags = tags
                                        }
                                    )

                            ( "na100pszczol", Just mc, _ ) ->
                                if mc < 0 then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Mite count cannot be negative."

                                                 else
                                                    "Liczba roztoczy nie może być ujemna."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if not (isValidWorkFrameDate insertionDate) then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Enter a valid measurement date."

                                                 else
                                                    "Podaj poprawną datę pomiaru."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if isFutureWorkFrameDate model.currentDate insertionDate then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "The measurement date cannot be in the future."

                                                 else
                                                    "Data pomiaru nie może być w przyszłości."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if beeCount <= 0 then
                                    ( { model
                                        | varroaFormError =
                                            Just
                                                (if model.language == EN then
                                                    "Please select a bee count."

                                                 else
                                                    "Wybierz liczbę pszczół."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else
                                    let
                                        result =
                                            VarroaMeasurement.calcPowderResult mc beeCount

                                        resultText =
                                            String.fromFloat result ++ " %"

                                        noteText =
                                            VarroaMeasurement.formatNotePowder insertionDate beeCount mc result

                                        tags =
                                            [ "varroa" ]

                                        authorId =
                                            case model.authState of
                                                LoggedIn u ->
                                                    u.uid

                                                _ ->
                                                    ""

                                        authorEmail =
                                            case model.authState of
                                                LoggedIn u ->
                                                    u.email

                                                _ ->
                                                    ""
                                    in
                                    ( { model
                                        | varroaFormResultPreview = resultText
                                        , varroaFormError = Nothing
                                      }
                                    , jsSaveVarroaMeasurement
                                        { apiaryId = apiaryId
                                        , hiveId = hive.id
                                        , text = noteText
                                        , authorId = authorId
                                        , authorEmail = authorEmail
                                        , tags = tags
                                        }
                                    )

                            _ ->
                                ( { model
                                    | varroaFormError =
                                        Just
                                            (if model.language == EN then
                                                "Invalid measurement data."

                                             else
                                                "Nieprawidłowe dane pomiaru."
                                            )
                                  }
                                , Cmd.none
                                )

                    ( _, _, False ) ->
                        ( { model
                            | varroaFormError =
                                Just
                                    (if model.language == EN then
                                        "Hive monitoring is not enabled."

                                     else
                                        "Monitorowanie ula nie jest włączone."
                                    )
                          }
                        , Cmd.none
                        )

                    _ ->
                        ( { model
                            | varroaFormError =
                                Just
                                    (if model.language == EN then
                                        "Please select a hive and apiary."

                                     else
                                        "Wybierz ul i pasiekę."
                                    )
                          }
                        , Cmd.none
                        )
                )

        UpdateVarroaTreatmentField stage field val ->
            Just (updateTreatmentField stage field val model)

        SaveVarroaTreatmentMeasurement apiaryId hiveId stage ->
            Just (saveTreatmentMeasurement apiaryId hiveId stage model)

        VarroaMeasurementSaved { apiaryId, hiveId } ->
            Just
                (let
                    cleared =
                        { model
                            | varroaFormInsertionDate = ""
                            , varroaFormRemovalDate = ""
                            , varroaFormMiteCount = ""
                            , varroaFormBeeCount = 0
                            , varroaFormResultPreview = ""
                            , varroaFormError = Nothing
                            , varroaLoadedApiaryId = Just apiaryId
                            , varroaLoading = True
                        }

                    savedModel =
                        case model.varroaTreatmentPendingStage of
                            Just "przed" ->
                                { cleared
                                    | varroaTreatmentBeforeInsertionDate = ""
                                    , varroaTreatmentBeforeRemovalDate = ""
                                    , varroaTreatmentBeforeMiteCount = ""
                                    , varroaTreatmentBeforeBeeCount = 0
                                    , varroaTreatmentPendingStage = Nothing
                                    , varroaTreatmentNotice =
                                        Just
                                            (if model.language == EN then
                                                "Measurement before treatment saved."

                                             else
                                                "Zapisano pomiar przed zabiegiem."
                                            )
                                }

                            Just "po" ->
                                { cleared
                                    | varroaTreatmentAfterInsertionDate = ""
                                    , varroaTreatmentAfterRemovalDate = ""
                                    , varroaTreatmentAfterMiteCount = ""
                                    , varroaTreatmentAfterBeeCount = 0
                                    , varroaTreatmentPendingStage = Nothing
                                    , varroaTreatmentNotice =
                                        Just
                                            (if model.language == EN then
                                                "Measurement after treatment saved."

                                             else
                                                "Zapisano pomiar po zabiegu."
                                            )
                                }

                            _ ->
                                { cleared | varroaTreatmentPendingStage = Nothing }

                    ( refreshedModel, specialNotesCmd ) =
                        refreshSpecialNotesForHive apiaryId hiveId (Just VarroaTab) savedModel
                 in
                 ( refreshedModel
                 , Cmd.batch
                    [ jsLoadVarroaMeasurements { apiaryId = apiaryId }
                    , jsLoadNotes { apiaryId = apiaryId, hiveId = hiveId }
                    , specialNotesCmd
                    ]
                 )
                )

        RefreshVarroaMeasurements ->
            Just
                ( { model | varroaLoading = True, varroaError = Nothing }
                , jsLoadVarroaMeasurements { apiaryId = model.varroaLoadedApiaryId |> Maybe.withDefault "" }
                )

        _ ->
            Nothing


updateTreatmentField : String -> String -> String -> Model -> ( Model, Cmd Msg )
updateTreatmentField stage field val model =
    let
        cleared =
            { model | varroaTreatmentError = Nothing }

        beeCount =
            String.toInt val |> Maybe.withDefault 0
    in
    case ( stage, field ) of
        ( "przed", "insertionDate" ) ->
            ( { cleared | varroaTreatmentBeforeInsertionDate = val }, Cmd.none )

        ( "przed", "removalDate" ) ->
            ( { cleared | varroaTreatmentBeforeRemovalDate = val }, Cmd.none )

        ( "przed", "miteCount" ) ->
            ( { cleared | varroaTreatmentBeforeMiteCount = val }, Cmd.none )

        ( "przed", "beeCount" ) ->
            ( { cleared | varroaTreatmentBeforeBeeCount = beeCount }, Cmd.none )

        ( "po", "insertionDate" ) ->
            ( { cleared | varroaTreatmentAfterInsertionDate = val }, Cmd.none )

        ( "po", "removalDate" ) ->
            ( { cleared | varroaTreatmentAfterRemovalDate = val }, Cmd.none )

        ( "po", "miteCount" ) ->
            ( { cleared | varroaTreatmentAfterMiteCount = val }, Cmd.none )

        ( "po", "beeCount" ) ->
            ( { cleared | varroaTreatmentAfterBeeCount = beeCount }, Cmd.none )

        _ ->
            ( cleared, Cmd.none )


treatmentErrorMessage : Language -> VarroaTreatment.ValidationError -> String
treatmentErrorMessage language error =
    let
        pick pl en =
            if language == EN then
                en

            else
                pl
    in
    case error of
        VarroaTreatment.NegativeMites ->
            pick "Liczba roztoczy nie może być ujemna." "Mite count cannot be negative."

        VarroaTreatment.InvalidMiteCount ->
            pick "Nieprawidłowe dane pomiaru." "Invalid measurement data."

        VarroaTreatment.EmptyDates ->
            pick "Wypełnij obie daty." "Please fill in both dates."

        VarroaTreatment.InvalidDates ->
            pick "Podaj poprawne daty." "Enter valid dates."

        VarroaTreatment.FutureDates ->
            pick "Daty pomiaru nie mogą być w przyszłości." "Measurement dates cannot be in the future."

        VarroaTreatment.RemovalBeforeInsertion ->
            pick "Data wyjęcia nie może być wcześniejsza niż data włożenia." "Removal date must not be earlier than insertion date."

        VarroaTreatment.ZeroDayPeriod ->
            pick "Okres pomiaru musi wynosić co najmniej jeden dzień." "Measurement period must be at least one day."

        VarroaTreatment.InvalidPowderDate ->
            pick "Podaj poprawną datę pomiaru." "Enter a valid measurement date."

        VarroaTreatment.FuturePowderDate ->
            pick "Data pomiaru nie może być w przyszłości." "The measurement date cannot be in the future."

        VarroaTreatment.MissingBeeCount ->
            pick "Wybierz liczbę pszczół." "Please select a bee count."


saveTreatmentMeasurement : String -> String -> String -> Model -> ( Model, Cmd Msg )
saveTreatmentMeasurement apiaryId hiveId stageKey model =
    let
        fail message =
            ( { model | varroaTreatmentError = Just message, varroaTreatmentNotice = Nothing }, Cmd.none )

        pick pl en =
            if model.language == EN then
                en

            else
                pl
    in
    case VarroaTreatment.stageFromString stageKey of
        Nothing ->
            fail (pick "Nieprawidłowe dane pomiaru." "Invalid measurement data.")

        Just stage ->
            let
                apiary =
                    List.head (List.filter (\a -> a.id == apiaryId) model.apiaries)

                method =
                    case apiary |> Maybe.map .varroaMonitoringMethod of
                        Just "na100pszczol" ->
                            "na100pszczol"

                        _ ->
                            "osyp"

                selectedHive =
                    List.head (List.filter (\h -> h.id == hiveId) model.hives)

                hiveMonitored =
                    selectedHive |> Maybe.map .varroaMonitoringEnabled |> Maybe.withDefault False

                treatmentForm =
                    case stage of
                        VarroaTreatment.BeforeTreatment ->
                            { insertion = model.varroaTreatmentBeforeInsertionDate
                            , removal = model.varroaTreatmentBeforeRemovalDate
                            , mites = model.varroaTreatmentBeforeMiteCount
                            , bees = model.varroaTreatmentBeforeBeeCount
                            }

                        VarroaTreatment.AfterTreatment ->
                            { insertion = model.varroaTreatmentAfterInsertionDate
                            , removal = model.varroaTreatmentAfterRemovalDate
                            , mites = model.varroaTreatmentAfterMiteCount
                            , bees = model.varroaTreatmentAfterBeeCount
                            }

                treated =
                    VarroaTreatment.measurementsFromNotes model.notes

                beforeMeasurements =
                    List.filter (\m -> VarroaTreatment.stageKey m.stage == "przed") treated

                latestBeforeSameMethod =
                    beforeMeasurements
                        |> List.filter (\m -> m.method == method)
                        |> List.sortBy .date
                        |> List.reverse
                        |> List.head
            in
            case ( apiary, selectedHive, hiveMonitored ) of
                ( Just _, Just hive, True ) ->
                    if stage == VarroaTreatment.AfterTreatment && List.isEmpty beforeMeasurements then
                        fail (pick "Najpierw zarejestruj pomiar przed zabiegiem." "Register the measurement before treatment first.")

                    else
                        case VarroaTreatment.buildMeasurement stage method treatmentForm.insertion treatmentForm.removal treatmentForm.mites treatmentForm.bees model.currentDate of
                            Err error ->
                                fail (treatmentErrorMessage model.language error)

                            Ok built ->
                                case ( stage, latestBeforeSameMethod ) of
                                    ( VarroaTreatment.AfterTreatment, Just before ) ->
                                        if built.date < before.date then
                                            fail (pick "Data pomiaru po zabiegu nie może być wcześniejsza niż pomiaru przed zabiegiem." "The after-treatment measurement date cannot be earlier than the before-treatment measurement.")

                                        else
                                            treatmentSaveOk model apiaryId hive built.text stage

                                    _ ->
                                        treatmentSaveOk model apiaryId hive built.text stage

                ( _, _, False ) ->
                    fail (pick "Monitorowanie ula nie jest włączone." "Hive monitoring is not enabled.")

                _ ->
                    fail (pick "Wybierz ul i pasiekę." "Please select a hive and apiary.")


treatmentSaveOk : Model -> String -> Hive -> String -> VarroaTreatment.Stage -> ( Model, Cmd Msg )
treatmentSaveOk model apiaryId hive noteText stage =
    let
        authorId =
            case model.authState of
                LoggedIn u ->
                    u.uid

                _ ->
                    ""

        authorEmail =
            case model.authState of
                LoggedIn u ->
                    u.email

                _ ->
                    ""
    in
    ( { model
        | varroaTreatmentError = Nothing
        , varroaTreatmentNotice = Nothing
        , varroaTreatmentPendingStage = Just (VarroaTreatment.stageKey stage)
      }
    , jsSaveVarroaMeasurement
        { apiaryId = apiaryId
        , hiveId = hive.id
        , text = noteText
        , authorId = authorId
        , authorEmail = authorEmail
        , tags = [ "varroa" ]
        }
    )
