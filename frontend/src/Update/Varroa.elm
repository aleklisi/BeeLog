module Update.Varroa exposing (updateVarroa)

import ModelUpdate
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
import Update.Apiary exposing (initApiaryDraft)
import Update.Harvest as UpdateHarvest
import Pollen.Alert as PollenAlert
import Update.Pollen as UpdatePollen
import Varroa.Measurement as VarroaMeasurement
import Varroa.TreatmentForm as VarroaTreatmentForm


appendWeatherLine : String -> String -> String
appendWeatherLine base weatherLine =
    let
        trimmed =
            String.trim weatherLine
    in
    if trimmed == "" then
        base

    else
        base ++ "\n" ++ trimmed


toggleCommercialSubView : String -> CommercialHiveSubView -> Model -> ( Model, Cmd Msg )
toggleCommercialSubView apiaryId subView model =
    let
        draftMatches =
            Maybe.map .id model.apiaryList.showEditApiaryModal == Just apiaryId

        preserveDraft ( nextModel, cmd ) =
            if draftMatches then
                ( nextModel, cmd )

            else
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate394 -> { sliceApiaryListUpdate394 | showEditApiaryModal = Nothing }) (nextModel)), cmd )
    in
    case subView of
        CHSubViewVarroa ->
            preserveDraft
                (if model.commercialHive.varroaLoadedApiaryId == Just apiaryId && model.commercialHive.varroaError == Nothing then
                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1484 -> { sliceCommercialHiveUpdate1484 | commercialHiveSubView = subView, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "", varroaChartMethod = Nothing }) (model)), Cmd.none )

                 else
                    let
                        ( defaultFrom, defaultTo ) =
                            defaultVarroaDateRange model.shell.currentDate
                    in
                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1483 -> { sliceCommercialHiveUpdate1483 | commercialHiveSubView = subView, varroaSelectedHiveId = Nothing, varroaChartDateFrom = defaultFrom, varroaChartDateTo = defaultTo, varroaChartMethod = Nothing, varroaLoadedApiaryId = Just apiaryId, varroaLoading = True, varroaError = Nothing }) (model))
                    , jsLoadVarroaMeasurements { apiaryId = apiaryId }
                    )
                )

        CHSubViewPollen ->
            if not (PollenAlert.enabledForApiaryId model.data.apiaries apiaryId) then
                preserveDraft ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1481 -> { sliceCommercialHiveUpdate1481 | commercialHiveSubView = CHSubViewHives }) (model)), Cmd.none )
            else
                let
                    ( seasonFrom, seasonTo ) =
                        UpdatePollen.pollenSeasonRange model.shell.currentDate

                    alreadyLoaded =
                        model.commercialHive.pollenLoadedApiaryId == Just apiaryId && model.commercialHive.pollenError == Nothing
                in
                preserveDraft
                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1478 -> { sliceCommercialHiveUpdate1478 | commercialHiveSubView = subView, pollenSelectedHiveId = Nothing, pollenChartDateFrom = seasonFrom, pollenChartDateTo = seasonTo, pollenLoadedApiaryId = Just apiaryId, pollenLoading = not alreadyLoaded, pollenError = Nothing }) (model))
                    , if alreadyLoaded then
                        Cmd.none

                      else
                        jsLoadPollenCollections { apiaryId = apiaryId }
                    )

        CHSubViewHives ->
            preserveDraft
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1474 -> { sliceCommercialHiveUpdate1474 | commercialHiveSubView = subView, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "", varroaChartMethod = Nothing }) (model)), Cmd.none )

        CHSubViewKarmienie ->
            preserveDraft
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1474 -> { sliceCommercialHiveUpdate1474 | commercialHiveSubView = CHSubViewHives, varroaSelectedHiveId = Nothing, varroaChartDateFrom = "", varroaChartDateTo = "", varroaChartMethod = Nothing }) (model)), Cmd.none )

        CHSubViewGroupActions ->
            let
                selected =
                    model.data.hives |> List.filter (\h -> h.apiaryId == apiaryId && h.isActive) |> List.map .id
            in
            preserveDraft
                ( ModelUpdate.updateCommercialHive
                    (\s -> { s | commercialHiveSubView = subView, groupSelectedHiveIds = selected, groupDate = if s.groupDate == "" then model.shell.currentDate else s.groupDate, groupResults = Dict.empty, groupError = Nothing })
                    model
                , Cmd.none
                )

        CHSubViewSettings ->
            let
                findApiary id =
                    List.head (List.filter (\a -> a.id == id) model.data.apiaries)
            in
            case findApiary apiaryId of
                Just apiary ->
                    if draftMatches then
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1469 -> { sliceCommercialHiveUpdate1469 | commercialHiveSubView = subView }) (model)), Cmd.none )

                    else
                        ( initApiaryDraft apiary (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1463 -> { sliceCommercialHiveUpdate1463 | commercialHiveSubView = subView }) (model)), Cmd.none )

                Nothing ->
                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1456 -> { sliceCommercialHiveUpdate1456 | commercialHiveSubView = CHSubViewHives }) (model)), Cmd.none )

        CHSubViewZbor ->
            let
                ( seasonFrom, seasonTo ) =
                    UpdateHarvest.harvestSeasonRange model.shell.currentDate

                alreadyLoaded =
                    model.commercialHive.harvestLoadedApiaryId == Just apiaryId && model.commercialHive.harvestError == Nothing
            in
            preserveDraft
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1448 -> { sliceCommercialHiveUpdate1448 | commercialHiveSubView = subView, harvestSelectedHiveId = Nothing, harvestHiddenHiveIds = [], harvestChartDateFrom = seasonFrom, harvestChartDateTo = seasonTo, harvestLoadedApiaryId = Just apiaryId, harvestLoading = not alreadyLoaded, harvestError = Nothing }) (model))
                , if alreadyLoaded then
                    Cmd.none

                  else
                    jsLoadHarvestCollections { apiaryId = apiaryId }
                )


updateVarroa : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateVarroa msg model =
    case msg of
        ToggleVarroaSubView apiaryId subView ->
            Just (toggleCommercialSubView apiaryId subView model)

        ToggleCommercialSubView apiaryId subView ->
            Just (toggleCommercialSubView apiaryId subView model)

        VarroaLoadMeasurements ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1439 -> { sliceCommercialHiveUpdate1439 | varroaLoading = True, varroaError = Nothing }) (model)), jsLoadVarroaMeasurements { apiaryId = model.commercialHive.varroaLoadedApiaryId |> Maybe.withDefault "" } )

        VarroaMeasurementsReceived result ->
            Just
                (case result of
                    Ok data ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1429 -> { sliceCommercialHiveUpdate1429 | varroaMeasurements = data.hives, varroaLoading = False, varroaError = Nothing, varroaLoadedApiaryId = Just data.apiaryId, varroaIgnoredCount = data.ignoredCount }) (model))
                        , Cmd.none
                        )

                    Err err ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1418 -> { sliceCommercialHiveUpdate1418 | varroaLoading = False, varroaError = Just err }) (model)), Cmd.none )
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
                                    model.data.notesByHive
                                    data.hives
                        in
                        ( refreshTodo (ModelUpdate.updateData (\sliceDataUpdate58 -> { sliceDataUpdate58 | notesByHive = notesByHive }) (model)), Cmd.none )

                    Err _ ->
                        ( model, Cmd.none )
                )

        VarroaLoadMeasurementsFinished ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1406 -> { sliceCommercialHiveUpdate1406 | varroaLoading = False }) (model)), Cmd.none )

        VarroaMeasurementError err ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1393 -> { sliceCommercialHiveUpdate1393 | varroaError = Just err, varroaLoading = False }) (model)), Cmd.none )

        UpdateVarroaFormInsertionDate val ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1379 -> { sliceCommercialHiveUpdate1379 | varroaFormInsertionDate = val, varroaFormError = Nothing }) (model)), Cmd.none )

        UpdateVarroaFormRemovalDate val ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1364 -> { sliceCommercialHiveUpdate1364 | varroaFormRemovalDate = val, varroaFormError = Nothing }) (model)), Cmd.none )

        UpdateVarroaFormMiteCount val ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1348 -> { sliceCommercialHiveUpdate1348 | varroaFormMiteCount = val, varroaFormError = Nothing }) (model)), Cmd.none )

        UpdateVarroaFormBeeCount val ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1331 -> { sliceCommercialHiveUpdate1331 | varroaFormBeeCount = val, varroaFormError = Nothing }) (model)), Cmd.none )

        UpdateVarroaFormResultPreview val ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1313 -> { sliceCommercialHiveUpdate1313 | varroaFormResultPreview = val }) (model)), Cmd.none )

        SetApiaryVarroaMethod apiaryId rawMethod ->
            Just
                (let
                    normalizedMethod =
                        if rawMethod == "na100pszczol" then
                            "na100pszczol"

                        else
                            "osyp"

                    targetApiary =
                        List.head (List.filter (\a -> a.id == apiaryId) model.data.apiaries)
                 in
                 case targetApiary of
                    Just apiary ->
                        if apiary.apiaryType == "trutowisko" then
                            ( model, Cmd.none )

                        else
                            ( (ModelUpdate.updateData (\sliceDataUpdate57 -> { sliceDataUpdate57 | apiaries = List.map
                                        (\a ->
                                            if a.id == apiaryId then
                                                { a | varroaMonitoringMethod = normalizedMethod }

                                            else
                                                a
                                        )
                                        model.data.apiaries }) ((ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1294 -> { sliceCommercialHiveUpdate1294 | varroaFormError = Nothing, varroaFormResultPreview = "", varroaChartMethod = Nothing }) (model))))
                            , jsUpdateApiary { apiaryId = apiary.id, name = apiary.name, varroaMonitoringMethod = normalizedMethod, pollenBottomTrapIntervalDays = apiary.pollenBottomTrapIntervalDays, pollenTopTrapIntervalDays = apiary.pollenTopTrapIntervalDays, pollenTrappingEnabled = apiary.pollenTrappingEnabled }
                            )

                    Nothing ->
                        ( model, Cmd.none )
                )

        SelectVarroaChartMethod rawMethod ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1274 -> { sliceCommercialHiveUpdate1274 | varroaChartMethod = Just
                            (if rawMethod == "na100pszczol" then
                                "na100pszczol"

                             else
                                "osyp"
                            ) }) (model))
                , Cmd.none
                )

        SelectVarroaHive hiveId ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1253 -> { sliceCommercialHiveUpdate1253 | varroaSelectedHiveId = if hiveId == "" then
                            Nothing

                        else
                            Just hiveId }) (model))
                , Cmd.none
                )

        ClearVarroaSelection ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1231 -> { sliceCommercialHiveUpdate1231 | varroaSelectedHiveId = Nothing }) (model)), Cmd.none )

        UpdateVarroaChartDateFrom val ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1208 -> { sliceCommercialHiveUpdate1208 | varroaChartDateFrom = val }) (model)), Cmd.none )

        UpdateVarroaChartDateTo val ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1184 -> { sliceCommercialHiveUpdate1184 | varroaChartDateTo = val }) (model)), Cmd.none )

        ClearVarroaChartDateRange ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1159 -> { sliceCommercialHiveUpdate1159 | varroaChartDateFrom = "", varroaChartDateTo = "" }) (model)), Cmd.none )

        VarroaWholeSeason ->
            Just
                ( let
                    year =
                        String.left 4 model.shell.currentDate
                  in
                  ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1133 -> { sliceCommercialHiveUpdate1133 | varroaChartDateFrom = year ++ "-03-01", varroaChartDateTo = year ++ "-11-30" }) (model)), Cmd.none )
                )

        SaveVarroaMeasurement apiaryId selectedHiveId ->
            Just
                (let
                    apiary =
                        List.head (List.filter (\a -> a.id == apiaryId) model.data.apiaries)

                    method =
                        apiary |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "osyp"

                    selectedHive =
                        List.head (List.filter (\h -> h.id == selectedHiveId) model.data.hives)

                    hiveMonitored =
                        selectedHive |> Maybe.map .varroaMonitoringEnabled |> Maybe.withDefault False
                 in
                 case ( apiary, selectedHive, hiveMonitored ) of
                    ( Just _, Just hive, True ) ->
                        let
                            insertionDate =
                                if method == "osyp" then
                                    model.commercialHive.varroaFormInsertionDate

                                else if String.trim model.commercialHive.varroaFormInsertionDate == "" then
                                    model.shell.currentDate

                                else
                                    model.commercialHive.varroaFormInsertionDate

                            removalDate =
                                if method == "osyp" then
                                    model.commercialHive.varroaFormRemovalDate

                                else
                                    model.shell.currentDate

                            miteCountStr =
                                String.trim model.commercialHive.varroaFormMiteCount

                            beeCount =
                                model.commercialHive.varroaFormBeeCount

                            miteCount =
                                String.toFloat (String.replace "," "." miteCountStr)
                        in
                        case ( method, miteCount, ( insertionDate, removalDate ) ) of
                            ( "osyp", Just mc, ( insDate, remDate ) ) ->
                                if mc < 0 then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1106 -> { sliceCommercialHiveUpdate1106 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Mite count cannot be negative."

                                                 else
                                                    "Liczba roztoczy nie może być ujemna."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if String.trim insDate == "" || String.trim remDate == "" then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1078 -> { sliceCommercialHiveUpdate1078 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Please fill in both dates."

                                                 else
                                                    "Wypełnij obie daty."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if not (isValidWorkFrameDate insDate) || not (isValidWorkFrameDate remDate) then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1049 -> { sliceCommercialHiveUpdate1049 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Enter valid dates."

                                                 else
                                                    "Podaj poprawne daty."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if isFutureWorkFrameDate model.shell.currentDate insDate || isFutureWorkFrameDate model.shell.currentDate remDate then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1019 -> { sliceCommercialHiveUpdate1019 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Measurement dates cannot be in the future."

                                                 else
                                                    "Daty pomiaru nie mogą być w przyszłości."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if remDate < insDate then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate988 -> { sliceCommercialHiveUpdate988 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Removal date must not be earlier than insertion date."

                                                 else
                                                    "Data wyjęcia nie może być wcześniejsza niż data włożenia."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if remDate == insDate then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate956 -> { sliceCommercialHiveUpdate956 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Measurement period must be at least one day."

                                                 else
                                                    "Okres pomiaru musi wynosić co najmniej jeden dzień."
                                                ) }) (model))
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
                                            if model.shell.language == EN then
                                                String.fromFloat dailyDrop ++ " mites/day"

                                            else
                                                String.fromFloat dailyDrop ++ " roztoczy/dzień"

                                        noteText =
                                            appendWeatherLine (VarroaMeasurement.formatNoteOsyp insDate remDate mc dailyDrop) model.commercialHive.varroaWeatherLine

                                        tags =
                                            [ "varroa" ]

                                        authorId =
                                            case model.shell.authState of
                                                LoggedIn u ->
                                                    u.uid

                                                _ ->
                                                    ""

                                        authorEmail =
                                            case model.shell.authState of
                                                LoggedIn u ->
                                                    u.email

                                                _ ->
                                                    ""
                                    in
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate923 -> { sliceCommercialHiveUpdate923 | varroaFormResultPreview = resultText, varroaFormError = Nothing, varroaFormMiteCount = "", varroaFormInsertionDate = "", varroaFormRemovalDate = "", varroaWeatherLine = "", varroaWeatherLoading = False, varroaWeatherError = Nothing }) (model))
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
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate889 -> { sliceCommercialHiveUpdate889 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Mite count cannot be negative."

                                                 else
                                                    "Liczba roztoczy nie może być ujemna."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if not (isValidWorkFrameDate insertionDate) then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate854 -> { sliceCommercialHiveUpdate854 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Enter a valid measurement date."

                                                 else
                                                    "Podaj poprawną datę pomiaru."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if isFutureWorkFrameDate model.shell.currentDate insertionDate then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate818 -> { sliceCommercialHiveUpdate818 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "The measurement date cannot be in the future."

                                                 else
                                                    "Data pomiaru nie może być w przyszłości."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if beeCount <= 0 then
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate781 -> { sliceCommercialHiveUpdate781 | varroaFormError = Just
                                                (if model.shell.language == EN then
                                                    "Please select a bee count."

                                                 else
                                                    "Wybierz liczbę pszczół."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else
                                    let
                                        result =
                                            VarroaMeasurement.calcPowderResult mc beeCount

                                        resultText =
                                            String.fromFloat result ++ " %"

                                        noteText =
                                            appendWeatherLine (VarroaMeasurement.formatNotePowder insertionDate beeCount mc result) model.commercialHive.varroaWeatherLine

                                        tags =
                                            [ "varroa" ]

                                        authorId =
                                            case model.shell.authState of
                                                LoggedIn u ->
                                                    u.uid

                                                _ ->
                                                    ""

                                        authorEmail =
                                            case model.shell.authState of
                                                LoggedIn u ->
                                                    u.email

                                                _ ->
                                                    ""
                                    in
                                    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate743 -> { sliceCommercialHiveUpdate743 | varroaFormResultPreview = resultText, varroaFormError = Nothing, varroaFormMiteCount = "", varroaFormInsertionDate = "", varroaFormRemovalDate = "", varroaWeatherLine = "", varroaWeatherLoading = False, varroaWeatherError = Nothing }) (model))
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
                                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate704 -> { sliceCommercialHiveUpdate704 | varroaFormError = Just
                                            (if model.shell.language == EN then
                                                "Invalid measurement data."

                                             else
                                                "Nieprawidłowe dane pomiaru."
                                            ) }) (model))
                                , Cmd.none
                                )

                    ( _, _, False ) ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate664 -> { sliceCommercialHiveUpdate664 | varroaFormError = Just
                                    (if model.shell.language == EN then
                                        "Hive monitoring is not enabled."

                                     else
                                        "Monitorowanie ula nie jest włączone."
                                    ) }) (model))
                        , Cmd.none
                        )

                    _ ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate623 -> { sliceCommercialHiveUpdate623 | varroaFormError = Just
                                    (if model.shell.language == EN then
                                        "Please select a hive and apiary."

                                     else
                                        "Wybierz ul i pasiekę."
                                    ) }) (model))
                        , Cmd.none
                        )
                )


        RefreshVarroaMeasurements ->
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate581 -> { sliceCommercialHiveUpdate581 | varroaLoading = True, varroaError = Nothing }) (model))
                , jsLoadVarroaMeasurements { apiaryId = model.commercialHive.varroaLoadedApiaryId |> Maybe.withDefault "" }
                )

        SetVarroaTreatmentType treatmentType ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate415 -> { sliceHiveDetailUpdate415 | varroaTreatmentType = treatmentType, varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors }) (model))
                , Cmd.none
                )

        UpdateVarroaTreatmentDateFrom val ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate414 -> { sliceHiveDetailUpdate414 | varroaTreatmentDateFrom = val, varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors }) (model))
                , Cmd.none
                )

        UpdateVarroaTreatmentDateTo val ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate412 -> { sliceHiveDetailUpdate412 | varroaTreatmentDateTo = val, varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors }) (model))
                , Cmd.none
                )

        UpdateVarroaTreatmentAmount val ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate409 -> { sliceHiveDetailUpdate409 | varroaTreatmentAmount = val, varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors }) (model))
                , Cmd.none
                )

        SubmitVarroaTreatment apiaryId hiveId ->
            Just
                (let
                    effectiveDateFrom =
                        if String.trim model.hiveDetail.varroaTreatmentDateFrom == "" then
                            model.shell.currentDate

                        else
                            model.hiveDetail.varroaTreatmentDateFrom

                    formInput =
                        { treatmentType = model.hiveDetail.varroaTreatmentType
                        , dateFrom = effectiveDateFrom
                        , dateTo = model.hiveDetail.varroaTreatmentDateTo
                        , amount = model.hiveDetail.varroaTreatmentAmount
                        }
                 in
                 case VarroaTreatmentForm.validateForm (model.shell.language == EN) formInput of
                    Err errors ->
                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate405 -> { sliceHiveDetailUpdate405 | varroaTreatmentErrors = errors }) (model)), Cmd.none )

                    Ok validated ->
                        let
                            ( authorId, authorEmail ) =
                                case model.shell.authState of
                                    LoggedIn user ->
                                        ( user.uid, user.email )

                                    _ ->
                                        ( "", "" )

                            noteText =
                                VarroaTreatmentForm.buildNoteText validated
                        in
                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate400 -> { sliceHiveDetailUpdate400 | varroaTreatmentSaving = True, varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors }) (model))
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
                        (ModelUpdate.updateShell (\sliceShellUpdate238 -> { sliceShellUpdate238 | successMessage = Just
                                    (if model.shell.language == EN then
                                        "Varroa treatment saved."

                                     else
                                        "Zapisano zabieg leczenia warrozy."
                                    ) }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate394 -> { sliceHiveDetailUpdate394 | varroaTreatmentSaving = False, varroaTreatmentDateFrom = model.shell.currentDate, varroaTreatmentDateTo = "", varroaTreatmentAmount = "", varroaTreatmentErrors = VarroaTreatmentForm.emptyErrors }) (model))))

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
                        model.shell.currentDate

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
                        List.map updateNote model.data.notes

                    updatedNotesByHive =
                        Dict.update payload.hiveId (Maybe.map (List.map updateNote)) model.data.notesByHive

                    updatedSpecialStatus =
                        if model.hiveDetail.hiveSpecialNotesHiveId == payload.hiveId then
                            case model.hiveDetail.hiveSpecialNotesStatus of
                                SpecialNotesLoaded list ->
                                    SpecialNotesLoaded (List.map updateNote list)

                                other ->
                                    other

                        else
                            model.hiveDetail.hiveSpecialNotesStatus
                 in
                 ( refreshTodo
                    (ModelUpdate.updateData (\sliceDataUpdate53 -> { sliceDataUpdate53 | notes = updatedNotes, notesByHive = updatedNotesByHive }) (ModelUpdate.updateShell (\sliceShellUpdate237 -> { sliceShellUpdate237 | successMessage = Just
                                (if model.shell.language == EN then
                                    "Strips removal recorded."

                                 else
                                    "Odnotowano wyjęcie pasków."
                                ) }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate387 -> { sliceHiveDetailUpdate387 | hiveSpecialNotesStatus = updatedSpecialStatus }) (model)))))
                 , Cmd.none
                 )
                )

        _ ->
            Nothing
