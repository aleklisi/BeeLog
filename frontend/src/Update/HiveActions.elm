module Update.HiveActions exposing (updateHiveActions, validateFrameCount, buildNoteText)

import Ports exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (Language(..))
import Types.User exposing (AuthState(..))


updateHiveActions : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateHiveActions msg model =
    case msg of
        OpenActionPopup action returnFocus ->
            Just
                ( { model | actionPopup = Just ( action, "" ), actionError = Nothing, actionReturnFocusTestId = returnFocus }
                , Cmd.none
                )

        CloseActionPopup ->
            Just
                ( { model | actionPopup = Nothing, actionError = Nothing, actionReturnFocusTestId = Nothing }
                , case model.actionReturnFocusTestId of
                    Just testId ->
                        jsFocusElement testId

                    Nothing ->
                        Cmd.none
                )

        UpdateFrameCount text ->
            Just
                ( { model
                    | actionPopup = case model.actionPopup of
                                        Just ( action, _ ) ->
                                            Just ( action, text )

                                        Nothing ->
                                            Nothing
                  , actionError = Nothing
                  }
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
                            ( { model
                                | actionPopup = Just ( action, frameCountInput )
                                , actionError = Just (frameCountError model.language)
                              }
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
            case model.authState of
                LoggedIn user ->
                    user.email

                LoggedOut ->
                    ""

        authorIdValue =
            case model.authState of
                LoggedIn user ->
                    user.uid

                LoggedOut ->
                    ""

        text =
            buildNoteText model.language model.currentDate action maybeCount authorEmail
    in
    ( { model | actionPopup = Nothing, actionError = Nothing }
    , jsSaveNote
        { apiaryId = apiaryId
        , hiveId = hiveId
        , text = text
        , authorId = authorIdValue
        , authorEmail = authorEmail
        , tags = []
        }
    )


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
