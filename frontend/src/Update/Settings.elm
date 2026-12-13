module Update.Settings exposing (updateSettings)

import Types.Core exposing (Model, Msg(..), User, Language(..), SettingsSection(..), AuthState(..))
import Ports exposing (..)
import Analytics exposing (..)
import Hive.Korpus exposing (..)
import Ordering exposing (..)
import ModelSync exposing (saveSettings, refreshTodo)


updateSettings : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateSettings msg model =
    case msg of
        ToggleDarkMode ->
            let
                newDarkMode = not model.darkMode
                newModel = { model | darkMode = newDarkMode }
                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel
                        _ ->
                            Cmd.none
            in
            Just ( newModel, cmd )

        ChangeLanguage language ->
            let
                newModel = refreshTodo { model | language = language }
                cmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user newModel
                        _ ->
                            Cmd.none
            in
            Just ( newModel, cmd )

        ToggleEnableTrutowiska ->
            let
                newValue = not model.enableTrutowiska
                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user { model | enableTrutowiska = newValue }
                        _ ->
                            Cmd.none
            in
            Just ( { model | enableTrutowiska = newValue }, saveCmd )

        ToggleEnablePasieczyskaTowarowe ->
            let
                newValue = not model.enablePasieczyskaTowarowe
                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user { model | enablePasieczyskaTowarowe = newValue }
                        _ ->
                            Cmd.none
            in
            Just ( { model | enablePasieczyskaTowarowe = newValue }, saveCmd )

        ToggleEnableQueenRearing ->
            let
                newValue = not model.enableQueenRearing
                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user { model | enableQueenRearing = newValue }
                        _ ->
                            Cmd.none
            in
            Just ( { model | enableQueenRearing = newValue }, saveCmd )

        ToggleEnableBreedingEvaluation ->
            let
                newValue = not model.enableBreedingEvaluation
                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user { model | enableBreedingEvaluation = newValue }
                        _ ->
                            Cmd.none
            in
            Just ( { model | enableBreedingEvaluation = newValue }, saveCmd )

        ToggleMainMenu ->
            Just ( { model | menuExpanded = not model.menuExpanded }, Cmd.none )

        ToggleSettingsSection section ->
            let
                expanded =
                    if List.member section model.expandedSettingsSections then
                        List.filter (\s -> s /= section) model.expandedSettingsSections
                    else
                        section :: model.expandedSettingsSections
            in
            Just ( { model | expandedSettingsSections = expanded }, Cmd.none )

        ToggleHiveSection hiveId ->
            let
                expanded =
                    if List.member hiveId model.expandedHiveSections then
                        List.filter (\s -> s /= hiveId) model.expandedHiveSections
                    else
                        hiveId :: model.expandedHiveSections
            in
            Just ( { model | expandedHiveSections = expanded }, Cmd.none )

        UpdateQueenSetting field value ->
            let
                ( updatedModel, saveCmd ) =
                    case field of
                        "defaultGraftCount" ->
                            ( { model | defaultGraftCount = String.toInt value |> Maybe.withDefault model.defaultGraftCount }
                            , saveSettingsCmd model
                            )

                        "starterDurationDays" ->
                            ( { model | starterDurationDays = String.toInt value |> Maybe.withDefault model.starterDurationDays }
                            , saveSettingsCmd model
                            )

                        "isolationDay" ->
                            ( { model | isolationDay = String.toInt value |> Maybe.withDefault model.isolationDay }
                            , saveSettingsCmd model
                            )

                        "emergenceDay" ->
                            ( { model | emergenceDay = String.toInt value |> Maybe.withDefault model.emergenceDay }
                            , saveSettingsCmd model
                            )

                        _ ->
                            ( model, Cmd.none )
            in
            Just ( updatedModel, saveCmd )

        UpdateNewFrameTypeInput input ->
            Just ( { model | newFrameTypeInput = input }, Cmd.none )

        AddFrameType frameType ->
            if frameType /= "" && not (List.member frameType model.frameTypes) then
                let
                    updatedModel = { model | frameTypes = model.frameTypes ++ [ frameType ], newFrameTypeInput = "" }
                    saveCmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user updatedModel
                            _ ->
                                Cmd.none
                in
                Just ( updatedModel, saveCmd )
            else
                Just ( model, Cmd.none )

        RemoveFrameType frameType ->
            let
                updatedModel = { model | frameTypes = List.filter (\f -> f /= frameType) model.frameTypes }
                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user updatedModel
                        _ ->
                            Cmd.none
            in
            Just ( updatedModel, saveCmd )

        UpdateNewUlikTypeInput input ->
            Just ( { model | newUlikTypeInput = input }, Cmd.none )

        AddUlikType ulikType ->
            if ulikType /= "" && not (List.member ulikType model.ulikTypes) then
                let
                    updatedModel = { model | ulikTypes = model.ulikTypes ++ [ ulikType ], newUlikTypeInput = "" }
                    saveCmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user updatedModel
                            _ ->
                                Cmd.none
                in
                Just ( updatedModel, saveCmd )
            else
                Just ( model, Cmd.none )

        RemoveUlikType ulikType ->
            let
                updatedModel = { model | ulikTypes = List.filter (\u -> u /= ulikType) model.ulikTypes }
                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user updatedModel
                        _ ->
                            Cmd.none
            in
            Just ( updatedModel, saveCmd )

        UpdateNewBreedLineInput input ->
            Just ( { model | newBreedLineInput = input }, Cmd.none )

        AddBreedLine breedLine ->
            if breedLine /= "" && not (List.member breedLine model.breedLines) then
                let
                    updatedModel = { model | breedLines = model.breedLines ++ [ breedLine ], newBreedLineInput = "" }
                    saveCmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user updatedModel
                            _ ->
                                Cmd.none
                in
                Just ( updatedModel, saveCmd )
            else
                Just ( model, Cmd.none )

        RemoveBreedLine breedLine ->
            let
                updatedModel = { model | breedLines = List.filter (\b -> b /= breedLine) model.breedLines }
                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user updatedModel
                        _ ->
                            Cmd.none
            in
            Just ( updatedModel, saveCmd )

        UpdateHatchingToMatingDaysInput input ->
            Just ( { model | hatchingToMatingDays = String.toInt input |> Maybe.withDefault model.hatchingToMatingDays }, Cmd.none )

        UpdateMaxUlikHistoryLimitInput input ->
            Just ( { model | maxUlikHistoryLimit = String.toInt input |> Maybe.withDefault model.maxUlikHistoryLimit }, Cmd.none )

        UpdateTrelloSetting field value ->
            Nothing -- Handled by Update.Trello

        ToggleEnableVarroaMonitoring ->
            let
                newValue = not model.enableVarroaMonitoring
                saveCmd =
                    case model.authState of
                        LoggedIn user ->
                            saveSettings user { model | enableVarroaMonitoring = newValue }
                        _ ->
                            Cmd.none
            in
            Just ( { model | enableVarroaMonitoring = newValue }, saveCmd )

        ToggleVarroaSubView _ subView ->
            Just ( { model | commercialHiveSubView = subView }, Cmd.none )

        _ ->
            Nothing


saveSettingsCmd : Model -> Cmd Msg
saveSettingsCmd model =
    case model.authState of
        LoggedIn user ->
            saveSettings user model
        _ ->
            Cmd.none