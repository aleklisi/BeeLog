module Update.Notes exposing (updateNotes)

import Types.Core exposing (Model, Msg(..), User, ViewState(..), Note, AuthState(..))
import Ports exposing (..)
import Analytics exposing (..)
import Notes.Tags as NoteTags
import Dict exposing (Dict)


updateNotes : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateNotes msg model =
    case msg of
        UpdateNewNoteText text ->
            Just ( { model | newNoteText = text }, Cmd.none )

        StartSpeechDictation apiaryId hiveId context noteId ->
            Just ( { model | isDictating = True, dictationContext = Just { apiaryId = apiaryId, hiveId = hiveId, authorId = "", authorEmail = "" } }, jsStartSpeechRecognition () )

        SpeechResultReceived text ->
            case model.dictationContext of
                Just ctx ->
                    if ctx.apiaryId /= "" then
                        Just ( { model | newNoteText = model.newNoteText ++ " " ++ text, isDictating = False }, Cmd.none )
                    else
                        Just ( { model | editNoteText = model.editNoteText ++ " " ++ text, isDictating = False }, Cmd.none )

                Nothing ->
                    Just ( { model | isDictating = False }, Cmd.none )

        SpeechRecognitionEnded ->
            Just ( { model | isDictating = False, dictationContext = Nothing }, Cmd.none )

        SubmitSaveNote apiaryId hiveId noteId authorId authorEmail ->
            if String.trim model.newNoteText /= "" then
                case model.authState of
                    LoggedIn user ->
                        Just ( { model | newNoteText = "" }, jsSaveNote { apiaryId = apiaryId, hiveId = hiveId, text = String.trim model.newNoteText, authorId = user.uid, authorEmail = user.email, tags = [] } )

                    _ ->
                        Just ( model, Cmd.none )
            else
                Just ( model, Cmd.none )

        StartEditNote note ->
            Just ( { model | editingNoteId = Just note.id, editNoteText = note.text }, Cmd.none )

        CancelEditNote ->
            Just ( { model | editingNoteId = Nothing, editNoteText = "" }, Cmd.none )

        UpdateEditNoteText text ->
            Just ( { model | editNoteText = text }, Cmd.none )

        SubmitUpdateNote apiaryId hiveId noteId ->
            if String.trim model.editNoteText /= "" then
                case model.authState of
                    LoggedIn user ->
                        Just ( { model | editingNoteId = Nothing, editNoteText = "" }, jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = String.trim model.editNoteText, tags = [] } )

                    _ ->
                        Just ( model, Cmd.none )
            else
                Just ( model, Cmd.none )

        SubmitDeleteNote apiaryId hiveId noteId ->
            case model.authState of
                LoggedIn user ->
                    Just ( model, jsDeleteNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId } )

                _ ->
                    Just ( model, Cmd.none )

        ToggleNoteTagPicker noteId ->
            let
                pickerNoteId =
                    if model.noteTagPickerNoteId == Just noteId then
                        Nothing
                    else
                        Just noteId
            in
            Just ( { model | noteTagPickerNoteId = pickerNoteId }, Cmd.none )

        AddTagToNote apiaryId hiveId noteId tag ->
            case model.authState of
                LoggedIn user ->
                    let
                        updatedTags = getNoteTags model.notes noteId ++ [ tag ]
                        saveCmd = jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = "", tags = updatedTags }
                    in
                    Just ( { model | noteTagPickerNoteId = Nothing }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        RemoveTagFromNote apiaryId hiveId noteId tag ->
            case model.authState of
                LoggedIn user ->
                    let
                        updatedTags = List.filter (\t -> t /= tag) (getNoteTags model.notes noteId)
                        saveCmd = jsUpdateNote { apiaryId = apiaryId, hiveId = hiveId, noteId = noteId, text = "", tags = updatedTags }
                    in
                    Just ( { model | noteTagPickerNoteId = Nothing }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        SetNoteTagFilter maybeTag ->
            Just ( { model | noteTagFilter = maybeTag }, Cmd.none )

        ToggleWorkFrame apiaryId hiveId ->
            Just ( { model | workFrameCutDate = model.currentDate, workFrameSelectedSection = 0, workFrameError = Nothing, workFrameSaving = False }, Cmd.none )

        UpdateWorkFrameCutDate date ->
            Just ( { model | workFrameCutDate = date }, Cmd.none )

        UpdateWorkFrameSection section ->
            Just ( { model | workFrameSelectedSection = section }, Cmd.none )

        CutWorkFrameSection apiaryId hiveId ->
            case model.authState of
                LoggedIn user ->
                    let
                        noteText = "Ramka pracy: wycięto sekcję " ++ String.fromInt (model.workFrameSelectedSection + 1) ++ " (" ++ model.workFrameCutDate ++ ")"
                        note =
                            { apiaryId = apiaryId
                            , hiveId = hiveId
                            , text = noteText
                            , authorId = user.uid
                            , authorEmail = user.email
                            , tags = [ "Ramka pracy" ]
                            }
                    in
                    Just ( { model | workFrameSaving = True }, jsSaveNote note )

                _ ->
                    Just ( { model | workFrameError = Just "Nie jesteś zalogowany." }, Cmd.none )

        WorkFrameCutSaved envelope ->
            Just ( { model | workFrameSaving = False, workFrameError = Nothing }, Cmd.none )

        _ ->
            Nothing


getNoteTags : List Note -> String -> List String
getNoteTags notes noteId =
    case List.filter (\n -> n.id == noteId) notes |> List.head of
        Just note -> note.tags
        Nothing -> []