module Update.Notes exposing (updateNotes)

import Analytics exposing (..)
import Dict
import ModelSync exposing (..)
import Notes.Tags as NoteTags
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (Note)
import Types.User exposing (..)
import Types.Helpers exposing (..)
import Update.Hive exposing (refreshSpecialNotesForHive)


updateNotes : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateNotes msg model =
    case msg of
        UpdateNewNoteText text ->
            Just
                ( { model | newNoteText = text }, Cmd.none )

        StartSpeechDictation apiaryId hiveId authorId authorEmail ->
            Just
                (if model.isDictating then
                    ( model, jsStopSpeechRecognition () )

                 else
                    ( { model
                        | isDictating = True
                        , dictationContext = Just { apiaryId = apiaryId, hiveId = hiveId, authorId = authorId, authorEmail = authorEmail }
                      }
                    , jsStartSpeechRecognition ()
                    )
                )

        SpeechResultReceived text ->
            Just
                ( { model | newNoteText = model.newNoteText ++ " " ++ text }, Cmd.none )

        SpeechRecognitionEnded ->
            Just
                (let
                    idleModel =
                        { model | isDictating = False, dictationContext = Nothing }
                 in
                 case ( model.isDictating, model.dictationContext ) of
                    ( True, Just context ) ->
                        if String.trim model.newNoteText == "" then
                            ( idleModel, Cmd.none )

                        else
                            case updateNotes (SubmitSaveNote context.apiaryId context.hiveId model.newNoteText context.authorId context.authorEmail) idleModel of
                                Just result ->
                                    result

                                Nothing ->
                                    ( idleModel, Cmd.none )

                    _ ->
                        ( idleModel, Cmd.none )
                )

        SubmitSaveNote apiaryId hiveId text authorId authorEmail ->
            Just
                (if String.isEmpty text then
                    ( model, Cmd.none )

                 else
                    ( { model | newNoteText = "", isDictating = False, dictationContext = Nothing }
                    , Cmd.batch
                        [ jsSaveNote { apiaryId = apiaryId, hiveId = hiveId, text = text, authorId = authorId, authorEmail = authorEmail, tags = [] }
                        , trackFeatureUsedCmd "commercial_hives" "log_inspection"
                        , if model.isDictating then
                            jsStopSpeechRecognition ()

                          else
                            Cmd.none
                        ]
                    )
                )

        StartEditNote note ->
            Just
                ( { model | editingNoteId = Just note.id, editNoteText = note.text, noteTagPickerNoteId = Nothing }, Cmd.none )

        CancelEditNote ->
            Just
                ( { model | editingNoteId = Nothing, editNoteText = "" }, Cmd.none )

        UpdateEditNoteText text ->
            Just
                ( { model | editNoteText = text }, Cmd.none )

        SubmitUpdateNote apiaryId hiveId noteId ->
            Just
                (if String.isEmpty model.editNoteText then
                    ( model, Cmd.none )

                 else
                    let
                        slotNotes =
                            case model.hiveSpecialNotesStatus of
                                SpecialNotesLoaded notes ->
                                    notes

                                _ ->
                                    []

                        currentTags =
                            (model.notes ++ slotNotes)
                                |> List.filter (\n -> n.id == noteId)
                                |> List.head
                                |> Maybe.map .tags
                                |> Maybe.withDefault []
                    in
                    ( { model
                        | editingNoteId = Nothing
                        , editNoteText = ""
                        , hiveSpecialNotesStatus = mapSpecialNotes hiveId (\n -> if n.id == noteId then { n | text = model.editNoteText } else n) model
                      }
                    , jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = model.editNoteText, tags = currentTags }
                    )
                )

        SubmitDeleteNote apiaryId hiveId noteId ->
            Just
                ( { model | hiveSpecialNotesStatus = filterSpecialNotes hiveId (\n -> n.id /= noteId) model }
                , jsDeleteNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId }
                )

        ToggleNoteTagPicker noteId ->
            Just
                ( { model
                    | noteTagPickerNoteId =
                        if model.noteTagPickerNoteId == Just noteId then
                            Nothing

                        else
                            Just noteId
                  }
                , Cmd.none
                )

        AddTagToNote apiaryId hiveId noteId key ->
            Just
                (case findNote model noteId of
                    Just note ->
                        case NoteTags.addTag key note.tags of
                            Ok tags ->
                                let
                                    updatedNotes =
                                        List.map
                                            (\n ->
                                                if n.id == noteId then
                                                    { n | tags = tags }

                                                else
                                                    n
                                            )
                                            model.notes
                                in
                                ( refreshTodo { model | hiveSpecialNotesStatus = mapSpecialNotes hiveId (\n -> if n.id == noteId then { n | tags = tags } else n) model, notes = updatedNotes, notesByHive = Dict.insert hiveId updatedNotes model.notesByHive }
                                , jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = note.text, tags = tags }
                                )

                            Err _ ->
                                ( model, Cmd.none )

                    Nothing ->
                        ( model, Cmd.none )
                )

        RemoveTagFromNote apiaryId hiveId noteId tag ->
            Just
                (case findNote model noteId of
                    Just note ->
                        let
                            tags =
                                NoteTags.removeTag tag note.tags
                        in
                        if tags == note.tags then
                            ( model, Cmd.none )

                        else
                            let
                                updatedNotes =
                                    List.map
                                        (\n ->
                                            if n.id == noteId then
                                                { n | tags = tags }

                                            else
                                                n
                                        )
                                        model.notes
                            in
                            ( refreshTodo { model | hiveSpecialNotesStatus = mapSpecialNotes hiveId (\n -> if n.id == noteId then { n | tags = tags } else n) model, notes = updatedNotes, notesByHive = Dict.insert hiveId updatedNotes model.notesByHive }
                            , jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = note.text, tags = tags }
                            )

                    Nothing ->
                        ( model, Cmd.none )
                )

        SetNoteTagFilter maybeTag ->
            Just
                ( { model | noteTagFilter = maybeTag }, Cmd.none )

        ToggleWorkFrame apiaryId hiveId ->
            Just
                (case List.head (List.filter (\h -> h.id == hiveId) model.hives) of
                    Just hive ->
                        let
                            enabling =
                                not hive.usesWorkFrame

                            setEnabledAt =
                                enabling && hive.lastWorkFrameSection == 0 && String.trim hive.workFrameEnabledAt == ""

                            enabledAt =
                                if setEnabledAt then
                                    model.currentDate

                                else
                                    hive.workFrameEnabledAt

                            updatedHives =
                                List.map
                                    (\h ->
                                        if h.id == hiveId then
                                            { h | usesWorkFrame = enabling, workFrameEnabledAt = enabledAt }

                                        else
                                            h
                                    )
                                    model.hives
                        in
                        ( refreshTodo
                            { model
                                | hives = updatedHives
                                , apiaries = syncApiaryContents { model | hives = updatedHives }
                                , performanceCacheKey = ""
                                , workFrameCutDate = ""
                                , workFrameSelectedSection = 0
                                , workFrameError = Nothing
                            }
                        , Cmd.batch
                            [ jsUpdateHive
                                { apiaryId = apiaryId
                                , hiveId = hiveId
                                , field = "usesWorkFrame"
                                , value =
                                    if enabling then
                                        "true"

                                    else
                                        "false"
                                }
                            , if setEnabledAt && enabledAt /= "" then
                                jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "workFrameEnabledAt", value = enabledAt }

                              else
                                Cmd.none
                            ]
                        )

                    Nothing ->
                        ( model, Cmd.none )
                )

        UpdateWorkFrameCutDate value ->
            Just
                ( { model | workFrameCutDate = value, workFrameError = Nothing }, Cmd.none )

        UpdateWorkFrameSection value ->
            Just
                ( { model | workFrameSelectedSection = value, workFrameError = Nothing }, Cmd.none )

        CutWorkFrameSection apiaryId hiveId ->
            Just
                (case List.head (List.filter (\h -> h.id == hiveId) model.hives) of
                    Just hive ->
                        let
                            english =
                                model.language == EN

                            cutDate =
                                if String.trim model.workFrameCutDate == "" then
                                    model.currentDate

                                else
                                    String.trim model.workFrameCutDate

                            section =
                                if model.workFrameSelectedSection >= 1 && model.workFrameSelectedSection <= 3 then
                                    model.workFrameSelectedSection

                                else
                                    nextWorkFrameSection hive.lastWorkFrameSection

                            errorMessage =
                                if String.trim cutDate == "" || not (isValidWorkFrameDate cutDate) then
                                    Just
                                        (if english then
                                            "Enter a valid cut date."

                                         else
                                            "Podaj prawidłową datę wycięcia."
                                        )

                                else if isFutureWorkFrameDate model.currentDate cutDate then
                                    Just
                                        (if english then
                                            "The cut date cannot be in the future."

                                         else
                                            "Data wycięcia nie może być z przyszłości."
                                        )

                                else if section < 1 || section > 3 then
                                    Just
                                        (if english then
                                            "Select a section from 1 to 3."

                                         else
                                            "Wybierz sekcję od 1 do 3."
                                        )

                                else
                                    Nothing
                        in
                        case errorMessage of
                            Just message ->
                                ( { model | workFrameError = Just message }, Cmd.none )

                            Nothing ->
                                case model.authState of
                                    LoggedIn user ->
                                        ( { model | workFrameError = Nothing, workFrameSaving = True }
                                        , jsCutWorkFrameSection
                                            { apiaryId = apiaryId
                                            , hiveId = hiveId
                                            , text = workFrameNoteText section cutDate
                                            , authorId = user.uid
                                            , authorEmail = user.email
                                            , tags = [ workFrameTag ]
                                            , section = section
                                            , cutDate = cutDate
                                            }
                                        )

                                    LoggedOut ->
                                        ( model, Cmd.none )

                    Nothing ->
                        ( model, Cmd.none )
                )

        WorkFrameCutSaved { apiaryId, hiveId, section, cutDate } ->
            Just
                (let
                    english =
                        model.language == EN

                    updatedHives =
                        List.map
                            (\h ->
                                if h.id == hiveId then
                                    { h | lastWorkFrameSection = section, lastWorkFrameCutDate = cutDate }

                                else
                                    h
                            )
                            model.hives
                 in
                 refreshSpecialNotesForHive apiaryId
                    hiveId
                    (Just WorkFrameTab)
                    (refreshTodo
                        { model
                            | hives = updatedHives
                            , apiaries = syncApiaryContents { model | hives = updatedHives }
                            , performanceCacheKey = ""
                            , workFrameCutDate = ""
                            , workFrameSelectedSection = 0
                            , workFrameError = Nothing
                            , workFrameSaving = False
                            , successMessage =
                                Just
                                    (if english then
                                        "Saved cut of work frame section " ++ String.fromInt section ++ "."

                                     else
                                        "Zapisano wycięcie sekcji " ++ String.fromInt section ++ " ramki pracy."
                                    )
                        }
                    )
                )

        _ ->
            Nothing


mapSpecialNotes : String -> (Note -> Note) -> Model -> HiveSpecialNotesStatus
mapSpecialNotes hiveId fn model =
    if model.hiveSpecialNotesHiveId /= hiveId then
        model.hiveSpecialNotesStatus

    else
        case model.hiveSpecialNotesStatus of
            SpecialNotesLoaded notes ->
                SpecialNotesLoaded (List.map fn notes)

            _ ->
                SpecialNotesNotLoaded


filterSpecialNotes : String -> (Note -> Bool) -> Model -> HiveSpecialNotesStatus
filterSpecialNotes hiveId pred model =
    if model.hiveSpecialNotesHiveId /= hiveId then
        model.hiveSpecialNotesStatus

    else
        case model.hiveSpecialNotesStatus of
            SpecialNotesLoaded notes ->
                SpecialNotesLoaded (List.filter pred notes)

            _ ->
                SpecialNotesNotLoaded


findNote : Model -> String -> Maybe Note
findNote model noteId =
    let
        slotNotes =
            case model.hiveSpecialNotesStatus of
                SpecialNotesLoaded notes ->
                    notes

                _ ->
                    []
    in
    (model.notes ++ slotNotes)
        |> List.filter (\note -> note.id == noteId)
        |> List.head
