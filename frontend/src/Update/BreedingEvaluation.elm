module Update.BreedingEvaluation exposing (updateBreedingEvaluation)

import ModelUpdate
import Dict
import Hive.BreedingEvaluation as Breeding
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Update.Hive exposing (refreshSpecialNotesForHive)


updateBreedingEvaluation : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateBreedingEvaluation msg model =
    case msg of
        BreedingEvaluationInput key value ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate154 -> { sliceHiveDetailUpdate154 | breedingEvaluationForm = Dict.insert key value model.hiveDetail.breedingEvaluationForm, breedingEvaluationErrors = Dict.remove key model.hiveDetail.breedingEvaluationErrors }) (model))
                , Cmd.none
                )

        ToggleBreedingDisease option checked ->
            Just
                (let
                    current =
                        Dict.get "Q20" model.hiveDetail.breedingEvaluationForm
                            |> Maybe.withDefault ""
                            |> String.split ","
                            |> List.map String.trim
                            |> List.filter (\value -> value /= "")

                    updated =
                        Breeding.setDiseaseSelection current option checked
                 in
                 ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate153 -> { sliceHiveDetailUpdate153 | breedingEvaluationForm = Dict.insert "Q20" (String.join ", " updated) model.hiveDetail.breedingEvaluationForm, breedingEvaluationErrors = Dict.remove "Q20" model.hiveDetail.breedingEvaluationErrors }) (model))
                 , Cmd.none
                 )
                )

        AddBreedingHoneyFlow ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate151 -> { sliceHiveDetailUpdate151 | breedingEvaluationHoneyFlows = model.hiveDetail.breedingEvaluationHoneyFlows ++ [ { name = "", kg = "" } ] }) (model)), Cmd.none )

        RemoveBreedingHoneyFlow index ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate148 -> { sliceHiveDetailUpdate148 | breedingEvaluationHoneyFlows = List.indexedMap (\i flow -> ( i, flow )) model.hiveDetail.breedingEvaluationHoneyFlows
                            |> List.filterMap
                                (\( i, flow ) ->
                                    if i == index then
                                        Nothing

                                    else
                                        Just flow
                                ) }) (model))
                , Cmd.none
                )

        UpdateBreedingHoneyFlow index field value ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate144 -> { sliceHiveDetailUpdate144 | breedingEvaluationHoneyFlows = List.indexedMap
                            (\i flow ->
                                if i /= index then
                                    flow

                                else if field == "name" then
                                    { flow | name = value }

                                else
                                    { flow | kg = value }
                            )
                            model.hiveDetail.breedingEvaluationHoneyFlows, breedingEvaluationErrors = Dict.remove "Q17" model.hiveDetail.breedingEvaluationErrors }) (model))
                , Cmd.none
                )

        SaveBreedingEvaluation apiaryId hiveId authorId authorEmail ->
            Just
                (if model.hiveDetail.breedingEvaluationSaving then
                    ( model, Cmd.none )

                 else
                    let
                        effectiveForm =
                            if Dict.get "DATA" model.hiveDetail.breedingEvaluationForm == Nothing && model.shell.currentDate /= "" then
                                Dict.insert "DATA" model.shell.currentDate model.hiveDetail.breedingEvaluationForm

                            else
                                model.hiveDetail.breedingEvaluationForm

                        errors =
                            Breeding.validateForm model.shell.currentDate effectiveForm model.hiveDetail.breedingEvaluationHoneyFlows
                    in
                    if Dict.isEmpty errors then
                        case model.shell.authState of
                            LoggedIn _ ->
                                ( (ModelUpdate.updateShell (\sliceShellUpdate228 -> { sliceShellUpdate228 | errorMessage = Nothing }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate139 -> { sliceHiveDetailUpdate139 | breedingEvaluationForm = effectiveForm, breedingEvaluationErrors = Dict.empty, breedingEvaluationSaving = True }) (model))))
                                , jsSaveBreedingEvaluation
                                    { apiaryId = apiaryId
                                    , hiveId = hiveId
                                    , text = Breeding.formatNote (model.shell.language == EN) effectiveForm model.hiveDetail.breedingEvaluationHoneyFlows
                                    , authorId = authorId
                                    , authorEmail = authorEmail
                                    , tags = []
                                    }
                                )

                            LoggedOut ->
                                ( model, Cmd.none )

                    else
                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate133 -> { sliceHiveDetailUpdate133 | breedingEvaluationForm = effectiveForm, breedingEvaluationErrors = errors }) (model)), Cmd.none )
                )

        BreedingEvaluationSaved { apiaryId, hiveId } ->
            Just
                (refreshSpecialNotesForHive apiaryId
                    hiveId
                    (Just EvaluationTab)
                    (ModelUpdate.updateShell (\sliceShellUpdate227 -> { sliceShellUpdate227 | successMessage = Just
                                (if model.shell.language == EN then
                                    "Review saved."

                                 else
                                    "Przegląd zapisany."
                                ) }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate126 -> { sliceHiveDetailUpdate126 | breedingEvaluationForm = Dict.empty, breedingEvaluationHoneyFlows = [], breedingEvaluationErrors = Dict.empty, breedingEvaluationSaving = False }) (model))))
                )

        OpenBreedingExport scope apiaryId hiveId hiveName returnFocusTestId ->
            Just
                (let
                    ( fromDate, toDate ) =
                        if Breeding.isValidDate model.shell.currentDate then
                            Breeding.defaultRange model.shell.currentDate

                        else
                            ( "", "" )

                    dialog =
                        { scope = scope
                        , apiaryId = apiaryId
                        , hiveId = hiveId
                        , hiveName = hiveName
                        , from = fromDate
                        , to = toDate
                        , error = Nothing
                        , returnFocusTestId = returnFocusTestId
                        }
                 in
                 ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate118 -> { sliceHiveDetailUpdate118 | breedingExportDialog = Just dialog, breedingExportBusy = False }) (model))
                 , jsFocusElement "evaluation-export-from"
                 )
                )

        UpdateBreedingExportDate field value ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate109 -> { sliceHiveDetailUpdate109 | breedingExportDialog = model.hiveDetail.breedingExportDialog
                            |> Maybe.map
                                (\dialog ->
                                    if field == "from" then
                                        { dialog | from = value, error = Nothing }

                                    else
                                        { dialog | to = value, error = Nothing }
                                ) }) (model))
                , Cmd.none
                )

        CloseBreedingExport ->
            Just
                (if model.hiveDetail.breedingExportBusy then
                    ( model, Cmd.none )

                 else
                    let
                        focusCmd =
                            model.hiveDetail.breedingExportDialog
                                |> Maybe.map (\dialog -> jsFocusElement dialog.returnFocusTestId)
                                |> Maybe.withDefault Cmd.none
                    in
                    ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate99 -> { sliceHiveDetailUpdate99 | breedingExportDialog = Nothing, breedingExportBusy = False }) (model)), focusCmd )
                )

        ConfirmBreedingExport ->
            Just
                (case model.hiveDetail.breedingExportDialog of
                    Just dialog ->
                        case Breeding.validateRange dialog.from dialog.to of
                            Err message ->
                                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate88 -> { sliceHiveDetailUpdate88 | breedingExportDialog = Just { dialog | error = Just message } }) (model)), Cmd.none )

                            Ok () ->
                                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate76 -> { sliceHiveDetailUpdate76 | breedingExportBusy = True, breedingExportDialog = Just { dialog | error = Nothing } }) (model))
                                , jsLoadBreedingEvaluationNotes
                                    { scope = dialog.scope
                                    , apiaryId = dialog.apiaryId
                                    , hiveId = dialog.hiveId
                                    , apiaryName =
                                        model.data.apiaries
                                            |> List.filter (\apiary -> apiary.id == dialog.apiaryId)
                                            |> List.head
                                            |> Maybe.map .name
                                            |> Maybe.withDefault ""
                                    , hiveName = dialog.hiveName
                                    }
                                )

                    Nothing ->
                        ( model, Cmd.none )
                )

        BreedingExportNotesReceived result ->
            Just
                (case ( result, model.hiveDetail.breedingExportDialog ) of
                    ( Ok payload, Just dialog ) ->
                        let
                            entries =
                                Breeding.exportRows dialog.from dialog.to payload.groups
                        in
                        if List.isEmpty entries then
                            ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate63 -> { sliceHiveDetailUpdate63 | breedingExportBusy = False, breedingExportDialog = Just
                                        { dialog
                                            | error =
                                                Just
                                                    (if model.shell.language == EN then
                                                        "No reviews in the selected range."

                                                     else
                                                        "Brak przeglądów w wybranym zakresie."
                                                    )
                                        } }) (model))
                            , Cmd.none
                            )

                        else
                            let
                                fileName =
                                    if dialog.scope == "all" then
                                        Breeding.fileNameForAll dialog.from dialog.to

                                    else
                                        Breeding.fileNameForHive dialog.hiveId dialog.from dialog.to

                                focusCmd =
                                    if dialog.returnFocusTestId == "" then
                                        Cmd.none

                                    else
                                        jsFocusElement dialog.returnFocusTestId
                            in
                            ( (ModelUpdate.updateShell (\sliceShellUpdate225 -> { sliceShellUpdate225 | successMessage = Just
                                        (if model.shell.language == EN then
                                            "Evaluation data exported."

                                         else
                                            "Wyeksportowano dane z oceny."
                                        ) }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate49 -> { sliceHiveDetailUpdate49 | breedingExportDialog = Nothing, breedingExportBusy = False }) (model))))
                            , Cmd.batch
                                [ jsDownloadCsv { fileName = fileName, content = Breeding.buildCsv (model.shell.language == EN) entries }
                                , focusCmd
                                ]
                            )

                    ( Err err, Just dialog ) ->
                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate34 -> { sliceHiveDetailUpdate34 | breedingExportBusy = False, breedingExportDialog = Just { dialog | error = Just err } }) (model))
                        , Cmd.none
                        )

                    ( _, Nothing ) ->
                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate18 -> { sliceHiveDetailUpdate18 | breedingExportBusy = False }) (model)), Cmd.none )
                )

        _ ->
            Nothing
