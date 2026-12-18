module Update.Varroa exposing (updateVarroa)

import Dict
import ModelSync exposing (refreshTodo)
import Notes.Tags as NoteTags
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (Note)
import Types.User exposing (..)
import Types.Helpers exposing (..)
import Update.Hive exposing (refreshSpecialNotesForHive)
import Pollen.Alert as PollenAlert
import Update.Pollen as UpdatePollen
import Varroa.Measurement as VarroaMeasurement
import Varroa.TreatmentForm as VarroaTreatmentForm


updateVarroa : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateVarroa msg model =
    case msg of
        ToggleVarroaSubView apiaryId subView ->
            Just
                (case subView of
                    CHSubViewVarroa ->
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

                    CHSubViewPollen ->
                        if not (PollenAlert.enabledForApiaryId model.apiaries apiaryId) then
                            ( { model | commercialHiveSubView = CHSubViewHives }, Cmd.none )

                        else
                            let
                                ( seasonFrom, seasonTo ) =
                                    UpdatePollen.pollenSeasonRange model.currentDate

                                alreadyLoaded =
                                    model.pollenLoadedApiaryId == Just apiaryId && model.pollenError == Nothing
                            in
                            ( { model
                                | commercialHiveSubView = subView
                                , pollenSelectedHiveId = Nothing
                                , pollenChartDateFrom = seasonFrom
                                , pollenChartDateTo = seasonTo
                                , pollenLoadedApiaryId = Just apiaryId
                                , pollenLoading = not alreadyLoaded
                                , pollenError = Nothing
                              }
                            , if alreadyLoaded then
                                Cmd.none

                              else
                                jsLoadPollenCollections { apiaryId = apiaryId }
                            )

                    CHSubViewHives ->
                        ( { model | commercialHiveSubView = subView, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "", varroaChartMethod = Nothing }, Cmd.none )

                    CHSubViewSettings ->
                        case List.head (List.filter (\a -> a.id == apiaryId) model.apiaries) of
                            Just apiary ->
                                ( { model
                                    | commercialHiveSubView = subView
                                    , showEditApiaryModal = Just apiary
                                    , editApiaryNameInput = apiary.name
                                    , editApiaryVarroaMethodInput =
                                        if apiary.varroaMonitoringMethod == "na100pszczol" then
                                            "na100pszczol"

                                        else
                                            "osyp"
                                    , editApiaryPollenBottomInput = String.fromInt apiary.pollenBottomTrapIntervalDays
                                    , editApiaryPollenTopInput = String.fromInt apiary.pollenTopTrapIntervalDays
                                    , editApiaryPollenTrappingEnabled = apiary.pollenTrappingEnabled
                                    , editApiaryPollenError = Nothing
                                  }
                                , Cmd.none )

                            Nothing ->
                                ( { model | commercialHiveSubView = CHSubViewHives }, Cmd.none )

                    CHSubViewZbor ->
                        ( { model | commercialHiveSubView = subView }, Cmd.none )
                )

        ToggleCommercialSubView apiaryId subView ->
            Just
                (case subView of
                    CHSubViewSettings ->
                        case List.head (List.filter (\a -> a.id == apiaryId) model.apiaries) of
                            Just apiary ->
                                ( { model
                                    | commercialHiveSubView = subView
                                    , showEditApiaryModal = Just apiary
                                    , editApiaryNameInput = apiary.name
                                    , editApiaryVarroaMethodInput =
                                        if apiary.varroaMonitoringMethod == "na100pszczol" then
                                            "na100pszczol"

                                        else
                                            "osyp"
                                    , editApiaryPollenBottomInput = String.fromInt apiary.pollenBottomTrapIntervalDays
                                    , editApiaryPollenTopInput = String.fromInt apiary.pollenTopTrapIntervalDays
                                    , editApiaryPollenTrappingEnabled = apiary.pollenTrappingEnabled
                                    , editApiaryPollenError = Nothing
                                  }
                                , Cmd.none )

                            Nothing ->
                                ( { model | commercialHiveSubView = CHSubViewHives }, Cmd.none )

                    CHSubViewZbor ->
                        ( { model | commercialHiveSubView = subView }, Cmd.none )

                    _ ->
                        ( { model | commercialHiveSubView = subView, showEditApiaryModal = Nothing }, Cmd.none )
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

        VarroaTreatmentsReceived result ->
            Just
                (case result of
                    Ok data ->
                        let
                            mergeNotes existing loaded =
                                List.foldl
                                    (\note acc ->
                                        if List.any (\n -> n.id == note.id) acc then
                                            List.map
                                                (\n ->
                                                    if n.id == note.id then
                                                        note

                                                    else
                                                        n
                                                )
                                                acc

                                        else
                                            note :: acc
                                    )
                                    existing
                                    loaded

                            notesByHive =
                                List.foldl
                                    (\hive acc ->
                                        Dict.insert hive.hiveId
                                            (mergeNotes (Dict.get hive.hiveId acc |> Maybe.withDefault []) hive.notes)
                                            acc
                                    )
                                    model.notesByHive
                                    data.hives
                        in
                        ( refreshTodo { model | notesByHive = notesByHive }, Cmd.none )

                    Err _ ->
                        ( model, Cmd.none )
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
                            , jsUpdateApiary { apiaryId = apiary.id, name = apiary.name, varroaMonitoringMethod = normalizedMethod, pollenBottomTrapIntervalDays = apiary.pollenBottomTrapIntervalDays, pollenTopTrapIntervalDays = apiary.pollenTopTrapIntervalDays, pollenTrappingEnabled = apiary.pollenTrappingEnabled }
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
                                        , varroaFormMiteCount = ""
                                        , varroaFormInsertionDate = ""
                                        , varroaFormRemovalDate = ""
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
                                        , varroaFormMiteCount = ""
                                        , varroaFormInsertionDate = ""
                                        , varroaFormRemovalDate = ""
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


        RefreshVarroaMeasurements ->
            Just
                ( { model | varroaLoading = True, varroaError = Nothing }
                , jsLoadVarroaMeasurements { apiaryId = model.varroaLoadedApiaryId |> Maybe.withDefault "" }
                )

        SetVarroaTreatmentType treatmentType ->
            Just
                ( { model
                    | varroaTreatmentType = treatmentType
                    , varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors
                  }
                , Cmd.none
                )

        UpdateVarroaTreatmentDateFrom val ->
            Just
                ( { model
                    | varroaTreatmentDateFrom = val
                    , varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors
                  }
                , Cmd.none
                )

        UpdateVarroaTreatmentDateTo val ->
            Just
                ( { model
                    | varroaTreatmentDateTo = val
                    , varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors
                  }
                , Cmd.none
                )

        UpdateVarroaTreatmentAmount val ->
            Just
                ( { model
                    | varroaTreatmentAmount = val
                    , varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors
                  }
                , Cmd.none
                )

        SubmitVarroaTreatment apiaryId hiveId ->
            Just
                (let
                    effectiveDateFrom =
                        if String.trim model.varroaTreatmentDateFrom == "" then
                            model.currentDate

                        else
                            model.varroaTreatmentDateFrom

                    formInput =
                        { treatmentType = model.varroaTreatmentType
                        , dateFrom = effectiveDateFrom
                        , dateTo = model.varroaTreatmentDateTo
                        , amount = model.varroaTreatmentAmount
                        }
                 in
                 case VarroaTreatmentForm.validateForm (model.language == EN) formInput of
                    Err errors ->
                        ( { model | varroaTreatmentErrors = errors }, Cmd.none )

                    Ok validated ->
                        let
                            ( authorId, authorEmail ) =
                                case model.authState of
                                    LoggedIn user ->
                                        ( user.uid, user.email )

                                    _ ->
                                        ( "", "" )

                            noteText =
                                VarroaTreatmentForm.buildNoteText validated
                        in
                        ( { model
                            | varroaTreatmentSaving = True
                            , varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors
                          }
                        , jsSaveVarroaTreatment
                            { apiaryId = apiaryId
                            , hiveId = hiveId
                            , text = noteText
                            , authorId = authorId
                            , authorEmail = authorEmail
                            , tags = [ "leczenie" ]
                            }
                        )
                )

        VarroaTreatmentSaved { apiaryId, hiveId } ->
            Just
                (let
                    baseModel =
                        { model
                            | varroaTreatmentSaving = False
                            , varroaTreatmentDateFrom = model.currentDate
                            , varroaTreatmentDateTo = ""
                            , varroaTreatmentAmount = ""
                            , varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors
                            , successMessage =
                                Just
                                    (if model.language == EN then
                                        "Varroa treatment saved."

                                     else
                                        "Zapisano zabieg leczenia warrozy."
                                    )
                        }

                    ( refreshedModel, specialNotesCmd ) =
                        refreshSpecialNotesForHive apiaryId hiveId (Just VarroaTreatmentTab) baseModel
                 in
                 ( refreshTodo refreshedModel
                 , Cmd.batch
                    [ jsLoadNotes { apiaryId = apiaryId, hiveId = hiveId }
                    , specialNotesCmd
                    ]
                 )
                )

        MarkStripsRemoved apiaryId hiveId note ->
            Just
                (let
                    removedDate =
                        model.currentDate

                    updatedText =
                        VarroaTreatmentForm.appendStripsRemovedDate removedDate note.text
                 in
                 ( model
                 , jsMarkStripsRemoved
                    { apiaryId = apiaryId
                    , hiveId = hiveId
                    , noteId = note.id
                    , text = updatedText
                    , stripsRemovedDate = removedDate
                    }
                 )
                )

        StripsRemovedSaved payload ->
            Just
                (let
                    updateNote n =
                        if n.id == payload.noteId then
                            { n
                                | text = payload.text
                                , stripsRemoved = True
                                , stripsRemovedDate = payload.stripsRemovedDate
                            }

                        else
                            n

                    updatedNotes =
                        List.map updateNote model.notes

                    updatedNotesByHive =
                        Dict.update payload.hiveId (Maybe.map (List.map updateNote)) model.notesByHive

                    updatedSpecialStatus =
                        if model.hiveSpecialNotesHiveId == payload.hiveId then
                            case model.hiveSpecialNotesStatus of
                                SpecialNotesLoaded list ->
                                    SpecialNotesLoaded (List.map updateNote list)

                                other ->
                                    other

                        else
                            model.hiveSpecialNotesStatus
                 in
                 ( refreshTodo
                    { model
                        | notes = updatedNotes
                        , notesByHive = updatedNotesByHive
                        , hiveSpecialNotesStatus = updatedSpecialStatus
                        , successMessage =
                            Just
                                (if model.language == EN then
                                    "Strips removal recorded."

                                 else
                                    "Odnotowano wyjęcie pasków."
                                )
                    }
                 , Cmd.none
                 )
                )

        _ ->
            Nothing
