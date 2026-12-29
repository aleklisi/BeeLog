module Update.HiveActions exposing (updateHiveActions, validateFrameCount, buildNoteText)

import ModelUpdate
import Notes.Tags as NoteTags
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (Language(..))
import Types.User exposing (AuthState(..))


updateHiveActions : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateHiveActions msg model =
    case msg of
        OpenActionPopup action returnFocus ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate169 -> { sliceHiveDetailUpdate169 | actionPopup = Just ( action, "" ), actionError = Nothing, actionReturnFocusTestId = returnFocus }) (model))
                , Cmd.none
                )

        CloseActionPopup ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate168 -> { sliceHiveDetailUpdate168 | actionPopup = Nothing, actionError = Nothing, actionReturnFocusTestId = Nothing }) (model))
                , case model.hiveDetail.actionReturnFocusTestId of
                    Just testId ->
                        jsFocusElement testId

                    Nothing ->
                        Cmd.none
                )

        UpdateFrameCount text ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate166 -> { sliceHiveDetailUpdate166 | actionPopup = case model.hiveDetail.actionPopup of
                                        Just ( action, _ ) ->
                                            Just ( action, text )

                                        Nothing ->
                                            Nothing, actionError = Nothing }) (model))
                , Cmd.none
                )

        SaveAction apiaryId hiveId action frameCountInput ->
            if isFrameAction action then
                case validateFrameCount frameCountInput of
                    Just count ->
                        Just
                            ( saveNote model apiaryId hiveId action (Just count) )

                    Nothing ->
                        Just
                            ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate163 -> { sliceHiveDetailUpdate163 | actionPopup = Just ( action, frameCountInput ), actionError = Just (frameCountError model.shell.language) }) (model))
                            , Cmd.none
                            )

            else
                Just
                    ( saveNote model apiaryId hiveId action Nothing )

        _ ->
            Nothing


validateFrameCount : String -> Maybe Int
validateFrameCount input =
    case String.trim input of
        "" ->
            Nothing

        trimmed ->
            case String.toInt trimmed of
                Just n ->
                    if n >= 1 then
                        Just n

                    else
                        Nothing

                Nothing ->
                    Nothing


saveNote : Model -> String -> String -> HiveAction -> Maybe Int -> ( Model, Cmd Msg )
saveNote model apiaryId hiveId action maybeCount =
    let
        authorEmail =
            case model.shell.authState of
                LoggedIn user ->
                    user.email

                LoggedOut ->
                    ""

        authorIdValue =
            case model.shell.authState of
                LoggedIn user ->
                    user.uid

                LoggedOut ->
                    ""

        text =
            buildNoteText model.shell.language model.shell.currentDate action maybeCount authorEmail

        tag =
            actionTag action

        accumulatedText =
            appendDraftLine model.hiveDetail.newNoteText text

        accumulatedTags =
            case NoteTags.addTag tag model.hiveDetail.draftNoteTags of
                Ok tags ->
                    tags

                Err _ ->
                    model.hiveDetail.draftNoteTags
    in
    ( ModelUpdate.updateHiveDetail
        (\hiveDetail ->
            { hiveDetail
                | actionPopup = Nothing
                , actionError = Nothing
                , newNoteText = accumulatedText
                , draftNoteTags = accumulatedTags
            }
        )
        model
    , Cmd.none
    )


actionTag : HiveAction -> String
actionTag action =
    case action of
        Miodobranie ->
            "przeglad"

        _ ->
            "matka"


appendDraftLine : String -> String -> String
appendDraftLine draft addition =
    case ( String.trim draft, String.trim addition ) of
        ( "", cleanAddition ) ->
            cleanAddition

        ( cleanDraft, "" ) ->
            cleanDraft

        ( cleanDraft, cleanAddition ) ->
            cleanDraft ++ "\n" ++ cleanAddition


buildNoteText : Language -> String -> HiveAction -> Maybe Int -> String -> String
buildNoteText language currentDate action maybeCount authorEmail =
    let
        lines =
            [ "[BeeLog akcja ula]"
            , "[AKCJA] " ++ hiveActionLabel language action
            , "[DATA] " ++ currentDate
            ]
            ++ frameLine maybeCount
            ++ [ "[AUTOR] " ++ authorEmail ]

        frameLine countMaybe =
            case countMaybe of
                Just n ->
                    [ "[RAMEK] " ++ String.fromInt n ]

                Nothing ->
                    []
    in
    String.join "\n" lines


frameCountError : Language -> String
frameCountError language =
    if language == EN then
        "Number of frames must be a whole number of 1 or more."

    else
        "Liczba ramek musi być liczbą całkowitą większą lub równą 1."
