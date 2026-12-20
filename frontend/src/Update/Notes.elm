module Update.Notes exposing (updateNotes)

import ModelUpdate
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
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate379 -> { sliceHiveDetailUpdate379 | newNoteText = text }) (model)), Cmd.none )

        StartSpeechDictation apiaryId hiveId authorId authorEmail ->
            Just
                (if model.hiveDetail.isDictating then
                    ( model, jsStopSpeechRecognition () )

                 else
                    ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate378 -> { sliceHiveDetailUpdate378 | isDictating = True, dictationContext = Just { apiaryId = apiaryId, hiveId = hiveId, authorId = authorId, authorEmail = authorEmail } }) (model))
                    , jsStartSpeechRecognition ()
                    )
                )

        SpeechResultReceived text ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate376 -> { sliceHiveDetailUpdate376 | newNoteText = model.hiveDetail.newNoteText ++ " " ++ text }) (model)), Cmd.none )

        SpeechRecognitionEnded ->
            Just
                (let
                    idleModel =
                        (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate373 -> { sliceHiveDetailUpdate373 | isDictating = False, dictationContext = Nothing }) (model))
                 in
                 case ( model.hiveDetail.isDictating, model.hiveDetail.dictationContext ) of
                    ( True, Just context ) ->
                        if String.trim model.hiveDetail.newNoteText == "" then
                            ( idleModel, Cmd.none )

                        else
                            case updateNotes (SubmitSaveNote context.apiaryId context.hiveId model.hiveDetail.newNoteText context.authorId context.authorEmail) idleModel of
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
                    ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate369 -> { sliceHiveDetailUpdate369 | newNoteText = "", isDictating = False, dictationContext = Nothing }) (model))
                    , Cmd.batch
                        [ jsSaveNote { apiaryId = apiaryId, hiveId = hiveId, text = text, authorId = authorId, authorEmail = authorEmail, tags = [] }
                        , trackFeatureUsedCmd "commercial_hives" "log_inspection"
                        , if model.hiveDetail.isDictating then
                            jsStopSpeechRecognition ()

                          else
                            Cmd.none
                        ]
                    )
                )

        StartEditNote note ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate364 -> { sliceHiveDetailUpdate364 | editingNoteId = Just note.id, editNoteText = note.text, noteTagPickerNoteId = Nothing }) (model)), Cmd.none )

        CancelEditNote ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate358 -> { sliceHiveDetailUpdate358 | editingNoteId = Nothing, editNoteText = "" }) (model)), Cmd.none )

        UpdateEditNoteText text ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate351 -> { sliceHiveDetailUpdate351 | editNoteText = text }) (model)), Cmd.none )

        SubmitUpdateNote apiaryId hiveId noteId ->
            Just
                (if String.isEmpty model.hiveDetail.editNoteText then
                    ( model, Cmd.none )

                 else
                    let
                        slotNotes =
                            case model.hiveDetail.hiveSpecialNotesStatus of
                                SpecialNotesLoaded notes ->
                                    notes

                                _ ->
                                    []

                        currentTags =
                            (model.data.notes ++ slotNotes)
                                |> List.filter (\n -> n.id == noteId)
                                |> List.head
                                |> Maybe.map .tags
                                |> Maybe.withDefault []
                    in
                    ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate343 -> { sliceHiveDetailUpdate343 | editingNoteId = Nothing, editNoteText = "", hiveSpecialNotesStatus = mapSpecialNotes hiveId (\n -> if n.id == noteId then { n | text = model.hiveDetail.editNoteText } else n) model }) (model))
                    , jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = model.hiveDetail.editNoteText, tags = currentTags }
                    )
                )

        SubmitDeleteNote apiaryId hiveId noteId ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate334 -> { sliceHiveDetailUpdate334 | hiveSpecialNotesStatus = filterSpecialNotes hiveId (\n -> n.id /= noteId) model }) (model))
                , jsDeleteNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId }
                )

        ToggleNoteTagPicker noteId ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate324 -> { sliceHiveDetailUpdate324 | noteTagPickerNoteId = if model.hiveDetail.noteTagPickerNoteId == Just noteId then
                            Nothing

                        else
                            Just noteId }) (model))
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
                                            model.data.notes
                                in
                                ( refreshTodo (ModelUpdate.updateData (\sliceDataUpdate50 -> { sliceDataUpdate50 | notes = updatedNotes, notesByHive = Dict.insert hiveId updatedNotes model.data.notesByHive }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate313 -> { sliceHiveDetailUpdate313 | hiveSpecialNotesStatus = mapSpecialNotes hiveId (\n -> if n.id == noteId then { n | tags = tags } else n) model }) (model))))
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
                                        model.data.notes
                            in
                            ( refreshTodo (ModelUpdate.updateData (\sliceDataUpdate49 -> { sliceDataUpdate49 | notes = updatedNotes, notesByHive = Dict.insert hiveId updatedNotes model.data.notesByHive }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate301 -> { sliceHiveDetailUpdate301 | hiveSpecialNotesStatus = mapSpecialNotes hiveId (\n -> if n.id == noteId then { n | tags = tags } else n) model }) (model))))
                            , jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = note.text, tags = tags }
                            )

                    Nothing ->
                        ( model, Cmd.none )
                )

        SetNoteTagFilter maybeTag ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate288 -> { sliceHiveDetailUpdate288 | noteTagFilter = maybeTag }) (model)), Cmd.none )

        ToggleWorkFrame apiaryId hiveId ->
            Just
                (case List.head (List.filter (\h -> h.id == hiveId) model.data.hives) of
                    Just hive ->
                        let
                            enabling =
                                not hive.usesWorkFrame

                            setEnabledAt =
                                enabling && hive.lastWorkFrameSection == 0 && String.trim hive.workFrameEnabledAt == ""

                            enabledAt =
                                if setEnabledAt then
                                    model.shell.currentDate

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
                                    model.data.hives
                        in
                        ( refreshTodo
                            (ModelUpdate.updateData (\sliceDataUpdate47 -> { sliceDataUpdate47 | hives = updatedHives, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate44 -> { sliceDataUpdate44 | hives = updatedHives }) (model)) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate20 -> { slicePerformanceUpdate20 | performanceCacheKey = "" }) (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate274 -> { sliceHiveDetailUpdate274 | workFrameCutDate = "", workFrameSelectedSection = 0, workFrameError = Nothing }) (model)))))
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
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate259 -> { sliceHiveDetailUpdate259 | workFrameCutDate = value, workFrameError = Nothing }) (model)), Cmd.none )

        UpdateWorkFrameSection value ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate243 -> { sliceHiveDetailUpdate243 | workFrameSelectedSection = value, workFrameError = Nothing }) (model)), Cmd.none )

        CutWorkFrameSection apiaryId hiveId ->
            Just
                (case List.head (List.filter (\h -> h.id == hiveId) model.data.hives) of
                    Just hive ->
                        let
                            english =
                                model.shell.language == EN

                            cutDate =
                                if String.trim model.hiveDetail.workFrameCutDate == "" then
                                    model.shell.currentDate

                                else
                                    String.trim model.hiveDetail.workFrameCutDate

                            section =
                                if model.hiveDetail.workFrameSelectedSection >= 1 && model.hiveDetail.workFrameSelectedSection <= 3 then
                                    model.hiveDetail.workFrameSelectedSection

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

                                else if isFutureWorkFrameDate model.shell.currentDate cutDate then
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
                                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate226 -> { sliceHiveDetailUpdate226 | workFrameError = Just message }) (model)), Cmd.none )

                            Nothing ->
                                case model.shell.authState of
                                    LoggedIn user ->
                                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate208 -> { sliceHiveDetailUpdate208 | workFrameError = Nothing, workFrameSaving = True }) (model))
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
                        model.shell.language == EN

                    updatedHives =
                        List.map
                            (\h ->
                                if h.id == hiveId then
                                    { h | lastWorkFrameSection = section, lastWorkFrameCutDate = cutDate }

                                else
                                    h
                            )
                            model.data.hives
                 in
                 refreshSpecialNotesForHive apiaryId
                    hiveId
                    (Just WorkFrameTab)
                    (refreshTodo
                        (ModelUpdate.updateData (\sliceDataUpdate41 -> { sliceDataUpdate41 | hives = updatedHives, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate37 -> { sliceDataUpdate37 | hives = updatedHives }) (model)) }) (ModelUpdate.updateShell (\sliceShellUpdate235 -> { sliceShellUpdate235 | successMessage = Just
                                    (if english then
                                        "Saved cut of work frame section " ++ String.fromInt section ++ "."

                                     else
                                        "Zapisano wycięcie sekcji " ++ String.fromInt section ++ " ramki pracy."
                                    ) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate15 -> { slicePerformanceUpdate15 | performanceCacheKey = "" }) (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate189 -> { sliceHiveDetailUpdate189 | workFrameCutDate = "", workFrameSelectedSection = 0, workFrameError = Nothing, workFrameSaving = False }) (model))))))
                    )
                )

        _ ->
            Nothing


mapSpecialNotes : String -> (Note -> Note) -> Model -> HiveSpecialNotesStatus
mapSpecialNotes hiveId fn model =
    if model.hiveDetail.hiveSpecialNotesHiveId /= hiveId then
        model.hiveDetail.hiveSpecialNotesStatus

    else
        case model.hiveDetail.hiveSpecialNotesStatus of
            SpecialNotesLoaded notes ->
                SpecialNotesLoaded (List.map fn notes)

            _ ->
                SpecialNotesNotLoaded


filterSpecialNotes : String -> (Note -> Bool) -> Model -> HiveSpecialNotesStatus
filterSpecialNotes hiveId pred model =
    if model.hiveDetail.hiveSpecialNotesHiveId /= hiveId then
        model.hiveDetail.hiveSpecialNotesStatus

    else
        case model.hiveDetail.hiveSpecialNotesStatus of
            SpecialNotesLoaded notes ->
                SpecialNotesLoaded (List.filter pred notes)

            _ ->
                SpecialNotesNotLoaded


findNote : Model -> String -> Maybe Note
findNote model noteId =
    let
        slotNotes =
            case model.hiveDetail.hiveSpecialNotesStatus of
                SpecialNotesLoaded notes ->
                    notes

                _ ->
                    []
    in
    (model.data.notes ++ slotNotes)
        |> List.filter (\note -> note.id == noteId)
        |> List.head
