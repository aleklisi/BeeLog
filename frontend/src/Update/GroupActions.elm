module Update.GroupActions exposing (updateGroupActions, validatePerHiveValue)

import Dict
import Json.Decode as Decode
import Feeding.Record as Feeding
import Harvest.Collection as Harvest
import ModelUpdate
import Pollen.Collection as Pollen
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (Hive)
import Types.Language exposing (Language(..))
import Types.Helpers exposing (parseDate)
import Types.User exposing (AuthState(..))
import Update.HiveActions as HiveActions
import Varroa.TreatmentForm as Treatment


updateGroupActions : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateGroupActions msg model =
    let
        set update =
            Just (ModelUpdate.updateCommercialHive update model, Cmd.none)
    in
    case msg of
        UpdateGroupActionType value ->
            set
                (\s ->
                    { s
                        | groupActionType = value
                        , groupCommonType =
                            case value of
                                "feeding" -> "Syrop 3:2"
                                "treatment" -> "apiwarol"
                                _ -> s.groupCommonType
                        , groupError = Nothing
                    }
                )

        ToggleGroupHive hiveId ->
            set
                (\s ->
                    { s
                        | groupSelectedHiveIds =
                            if List.member hiveId s.groupSelectedHiveIds then
                                List.filter ((/=) hiveId) s.groupSelectedHiveIds

                            else
                                s.groupSelectedHiveIds ++ [ hiveId ]
                    }
                )

        UpdateGroupDate value ->
            set (\s -> { s | groupDate = value, groupError = Nothing })

        UpdateGroupCommonType value ->
            set (\s -> { s | groupCommonType = value, groupError = Nothing })

        UpdateGroupAmount value ->
            set (\s -> { s | groupAmount = value, groupError = Nothing })

        UpdateGroupUnit value ->
            set (\s -> { s | groupUnit = value, groupError = Nothing })

        UpdateGroupDateTo value ->
            set (\s -> { s | groupDateTo = value, groupError = Nothing })

        UpdateGroupPerHiveValue hiveId value ->
            set (\s -> { s | groupPerHiveValues = Dict.insert hiveId value s.groupPerHiveValues, groupError = Nothing })

        GroupActionResult result ->
            case Decode.decodeValue (Decode.map4 (\attempt hiveId ok error -> { attempt = attempt, hiveId = hiveId, ok = ok, error = error }) (Decode.field "attemptId" Decode.int) (Decode.field "hiveId" Decode.string) (Decode.field "ok" Decode.bool) (Decode.oneOf [ Decode.field "error" Decode.string, Decode.succeed "" ])) result of
                Ok decoded ->
                    if decoded.attempt /= model.commercialHive.groupAttemptId then
                        Just ( model, Cmd.none )

                    else
                        set
                            (\s ->
                                let
                                    pending = List.filter ((/=) decoded.hiveId) s.groupPendingHiveIds
                                in
                                { s | groupResults = Dict.insert decoded.hiveId (if decoded.ok then Ok () else Err decoded.error) s.groupResults, groupPendingHiveIds = pending, groupBusy = not (List.isEmpty pending) }
                            )

                Err _ ->
                    Just ( model, Cmd.none )

        SubmitGroupAction apiaryId ->
            submit False apiaryId model

        RetryGroupAction apiaryId ->
            submit True apiaryId model

        _ ->
            Nothing


submit : Bool -> String -> Model -> Maybe ( Model, Cmd Msg )
submit retry apiaryId model =
    let
        state =
            model.commercialHive

        hives =
            model.data.hives |> List.filter (\h -> h.apiaryId == apiaryId && List.member h.id state.groupSelectedHiveIds)

        targetHives =
            if retry then
                List.filter
                    (\h ->
                        case Dict.get h.id state.groupResults of
                            Just (Err _) ->
                                True

                            _ ->
                                False
                    )
                    hives

            else
                hives

        author =
            case model.shell.authState of
                LoggedIn user ->
                    user

                LoggedOut ->
                    { uid = "", email = "" }

        invalidPerHive =
            List.any
                (\h -> not (validatePerHiveValue state.groupActionType (Dict.get h.id state.groupPerHiveValues |> Maybe.withDefault "")))
                hives

        treatmentType =
            Treatment.treatmentTypeFromString state.groupCommonType

        treatmentValidation =
            treatmentType
                |> Maybe.map
                    (\kind ->
                        Treatment.validateForm (model.shell.language == EN)
                            { treatmentType = kind
                            , dateFrom = state.groupDate
                            , dateTo = state.groupDateTo
                            , amount = state.groupAmount
                            }
                    )
                |> Maybe.map Result.toMaybe

        valid =
            not (List.isEmpty hives)
                && (parseDate state.groupDate /= Nothing)
                && (not (List.member state.groupActionType [ "pollen", "split", "harvest" ]) || not invalidPerHive)
                && (state.groupActionType /= "feeding" || (Feeding.isFeedingType state.groupCommonType && Feeding.isValidAmount (String.replace "," "." state.groupAmount) && List.member state.groupUnit [ "l", "kg" ]))
                && (state.groupActionType /= "treatment" || (treatmentValidation |> Maybe.withDefault Nothing |> (/=) Nothing))

        nextAttempt =
            state.groupAttemptId + 1

        entries =
            List.map (\h -> ( h, noteText model h author.email )) targetHives

        cmd =
            Cmd.batch
                (List.map
                    (\( h, text ) ->
                        jsSaveGroupNote
                            { attemptId = nextAttempt
                            , apiaryId = apiaryId
                            , hiveId = h.id
                            , text = text
                            , authorId = author.uid
                            , authorEmail = author.email
                            , tags = tagsFor state.groupActionType
                            , pollenCollection = state.groupActionType == "pollen"
                            , varroaTreatment = state.groupActionType == "treatment"
                            }
                    )
                    entries
                )

        update =
            if not valid then
                ModelUpdate.updateCommercialHive (\s -> { s | groupError = Just (if model.shell.language == EN then "Choose at least one hive and enter valid values for every selected hive." else "Wybierz co najmniej jeden ul i podaj prawidłowe wartości dla wszystkich wybranych uli.") }) model

            else
                ModelUpdate.updateCommercialHive
                    (\s ->
                        { s
                            | groupAttemptId = nextAttempt
                            , groupBusy = not (List.isEmpty targetHives)
                            , groupPendingHiveIds = List.map .id targetHives
                            , groupResults = if retry then s.groupResults else Dict.empty
                            , groupError = Nothing
                        }
                    )
                    model
    in
    Just ( update, if valid then cmd else Cmd.none )


noteText : Model -> Hive -> String -> String
noteText model hive authorEmail =
    let
        s = model.commercialHive
        value = Dict.get hive.id s.groupPerHiveValues |> Maybe.withDefault ""
        number = String.toFloat (String.replace "," "." value) |> Maybe.withDefault 0
    in
    case s.groupActionType of
        "feeding" ->
            Feeding.formatFeedingNote
                { date = s.groupDate, feedType = s.groupCommonType, amount = String.toFloat (String.replace "," "." s.groupAmount) |> Maybe.withDefault 0, unit = s.groupUnit, season = Feeding.feedingSeasonForDate s.groupDate, note = "" }

        "pollen" ->
            Pollen.buildNoteText { date = s.groupDate, grams = number, authorEmail = authorEmail }

        "treatment" ->
            case Treatment.treatmentTypeFromString s.groupCommonType |> Maybe.map (\kind -> Treatment.validateForm (model.shell.language == EN) { treatmentType = kind, dateFrom = s.groupDate, dateTo = s.groupDateTo, amount = s.groupAmount }) of
                Just (Ok treatment) ->
                    Treatment.buildNoteText treatment ++ "\n[AUTOR] " ++ authorEmail

                _ ->
                    ""

        action ->
            let
                hiveAction =
                    case action of
                        "package" -> Zsyaniec
                        "split" -> OdkladBezMatki
                        "cut" -> ScinanieMatecznikow
                        _ -> Miodobranie
            in
            HiveActions.buildNoteText model.shell.language s.groupDate hiveAction (if action == "split" || action == "harvest" then Just (round number) else Nothing) authorEmail


tagsFor : String -> List String
tagsFor kind =
    case kind of
        "feeding" -> [ "karmienie" ]
        "pollen" -> [ "pylek" ]
        "treatment" -> [ "leczenie" ]
        "harvest" -> [ "przeglad" ]
        _ -> [ "matka" ]


validatePerHiveValue : String -> String -> Bool
validatePerHiveValue actionType raw =
    case String.toFloat (String.replace "," "." (String.trim raw)) of
        Just number ->
            number > 0 && (not (List.member actionType [ "split", "harvest" ]) || (round number |> toFloat) == number)

        Nothing ->
            False
