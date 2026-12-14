module Update.BreedingEvaluation exposing (updateBreedingEvaluation)

import Dict
import Hive.BreedingEvaluation as Breeding
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)


updateBreedingEvaluation : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateBreedingEvaluation msg model =
    case msg of
        BreedingEvaluationInput key value ->
            Just
                ( { model
                    | breedingEvaluationForm = Dict.insert key value model.breedingEvaluationForm
                    , breedingEvaluationErrors = Dict.remove key model.breedingEvaluationErrors
                  }
                , Cmd.none
                )

        ToggleBreedingDisease option checked ->
            Just
                (let
                    current =
                        Dict.get "Q20" model.breedingEvaluationForm
                            |> Maybe.withDefault ""
                            |> String.split ","
                            |> List.map String.trim
                            |> List.filter (\value -> value /= "")

                    updated =
                        Breeding.setDiseaseSelection current option checked
                 in
                 ( { model
                    | breedingEvaluationForm = Dict.insert "Q20" (String.join ", " updated) model.breedingEvaluationForm
                    , breedingEvaluationErrors = Dict.remove "Q20" model.breedingEvaluationErrors
                   }
                 , Cmd.none
                 )
                )

        AddBreedingHoneyFlow ->
            Just
                ( { model | breedingEvaluationHoneyFlows = model.breedingEvaluationHoneyFlows ++ [ { name = "", kg = "" } ] }, Cmd.none )

        RemoveBreedingHoneyFlow index ->
            Just
                ( { model
                    | breedingEvaluationHoneyFlows =
                        List.indexedMap (\i flow -> ( i, flow )) model.breedingEvaluationHoneyFlows
                            |> List.filterMap
                                (\( i, flow ) ->
                                    if i == index then
                                        Nothing

                                    else
                                        Just flow
                                )
                  }
                , Cmd.none
                )

        UpdateBreedingHoneyFlow index field value ->
            Just
                ( { model
                    | breedingEvaluationHoneyFlows =
                        List.indexedMap
                            (\i flow ->
                                if i /= index then
                                    flow

                                else if field == "name" then
                                    { flow | name = value }

                                else
                                    { flow | kg = value }
                            )
                            model.breedingEvaluationHoneyFlows
                    , breedingEvaluationErrors = Dict.remove "Q17" model.breedingEvaluationErrors
                  }
                , Cmd.none
                )

        SaveBreedingEvaluation apiaryId hiveId authorId authorEmail ->
            Just
                (if model.breedingEvaluationSaving then
                    ( model, Cmd.none )

                 else
                    let
                        effectiveForm =
                            if Dict.get "DATA" model.breedingEvaluationForm == Nothing && model.currentDate /= "" then
                                Dict.insert "DATA" model.currentDate model.breedingEvaluationForm

                            else
                                model.breedingEvaluationForm

                        errors =
                            Breeding.validateForm model.currentDate effectiveForm model.breedingEvaluationHoneyFlows
                    in
                    if Dict.isEmpty errors then
                        case model.authState of
                            LoggedIn _ ->
                                ( { model
                                    | breedingEvaluationForm = effectiveForm
                                    , breedingEvaluationErrors = Dict.empty
                                    , breedingEvaluationSaving = True
                                    , errorMessage = Nothing
                                  }
                                , jsSaveBreedingEvaluation
                                    { apiaryId = apiaryId
                                    , hiveId = hiveId
                                    , text = Breeding.formatNote (model.language == EN) effectiveForm model.breedingEvaluationHoneyFlows
                                    , authorId = authorId
                                    , authorEmail = authorEmail
                                    , tags = []
                                    }
                                )

                            LoggedOut ->
                                ( model, Cmd.none )

                    else
                        ( { model | breedingEvaluationForm = effectiveForm, breedingEvaluationErrors = errors }, Cmd.none )
                )

        BreedingEvaluationSaved _ ->
            Just
                (let
                    expanded =
                        if List.member "evaluation" model.expandedHiveSections then
                            model.expandedHiveSections

                        else
                            "evaluation" :: model.expandedHiveSections
                 in
                 ( { model
                    | breedingEvaluationForm = Dict.empty
                    , breedingEvaluationHoneyFlows = []
                    , breedingEvaluationErrors = Dict.empty
                    , breedingEvaluationSaving = False
                    , expandedHiveSections = expanded
                    , successMessage =
                        Just
                            (if model.language == EN then
                                "Review saved."

                             else
                                "Przegląd zapisany."
                            )
                   }
                 , Cmd.none
                 )
                )

        OpenBreedingExport scope apiaryId hiveId hiveName returnFocusTestId ->
            Just
                (let
                    ( fromDate, toDate ) =
                        if Breeding.isValidDate model.currentDate then
                            Breeding.defaultRange model.currentDate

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
                 ( { model | breedingExportDialog = Just dialog, breedingExportBusy = False }
                 , jsFocusElement "evaluation-export-from"
                 )
                )

        UpdateBreedingExportDate field value ->
            Just
                ( { model
                    | breedingExportDialog =
                        model.breedingExportDialog
                            |> Maybe.map
                                (\dialog ->
                                    if field == "from" then
                                        { dialog | from = value, error = Nothing }

                                    else
                                        { dialog | to = value, error = Nothing }
                                )
                  }
                , Cmd.none
                )

        CloseBreedingExport ->
            Just
                (if model.breedingExportBusy then
                    ( model, Cmd.none )

                 else
                    let
                        focusCmd =
                            model.breedingExportDialog
                                |> Maybe.map (\dialog -> jsFocusElement dialog.returnFocusTestId)
                                |> Maybe.withDefault Cmd.none
                    in
                    ( { model | breedingExportDialog = Nothing, breedingExportBusy = False }, focusCmd )
                )

        ConfirmBreedingExport ->
            Just
                (case model.breedingExportDialog of
                    Just dialog ->
                        case Breeding.validateRange dialog.from dialog.to of
                            Err message ->
                                ( { model | breedingExportDialog = Just { dialog | error = Just message } }, Cmd.none )

                            Ok () ->
                                ( { model | breedingExportBusy = True, breedingExportDialog = Just { dialog | error = Nothing } }
                                , jsLoadBreedingEvaluationNotes
                                    { scope = dialog.scope
                                    , apiaryId = dialog.apiaryId
                                    , hiveId = dialog.hiveId
                                    , apiaryName =
                                        model.apiaries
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
                (case ( result, model.breedingExportDialog ) of
                    ( Ok payload, Just dialog ) ->
                        let
                            entries =
                                Breeding.exportRows dialog.from dialog.to payload.groups
                        in
                        if List.isEmpty entries then
                            ( { model
                                | breedingExportBusy = False
                                , breedingExportDialog =
                                    Just
                                        { dialog
                                            | error =
                                                Just
                                                    (if model.language == EN then
                                                        "No reviews in the selected range."

                                                     else
                                                        "Brak przeglądów w wybranym zakresie."
                                                    )
                                        }
                              }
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
                            ( { model
                                | breedingExportDialog = Nothing
                                , breedingExportBusy = False
                                , successMessage =
                                    Just
                                        (if model.language == EN then
                                            "Evaluation data exported."

                                         else
                                            "Wyeksportowano dane z oceny."
                                        )
                              }
                            , Cmd.batch
                                [ jsDownloadCsv { fileName = fileName, content = Breeding.buildCsv (model.language == EN) entries }
                                , focusCmd
                                ]
                            )

                    ( Err err, Just dialog ) ->
                        ( { model
                            | breedingExportBusy = False
                            , breedingExportDialog = Just { dialog | error = Just err }
                          }
                        , Cmd.none
                        )

                    ( _, Nothing ) ->
                        ( { model | breedingExportBusy = False }, Cmd.none )
                )

        _ ->
            Nothing
