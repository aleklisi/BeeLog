module HiveActionsTest exposing (suite)

import ModelUpdate
import Expect
import Main exposing (Flags, init)
import Test exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (Language(..))
import Types.User exposing (AuthState(..), User)
import Url
import Update.HiveActions exposing (updateHiveActions, validateFrameCount, buildNoteText)


rootUrl : Url.Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/"
    , query = Nothing
    , fragment = Nothing
    }


baseFlags : Flags
baseFlags =
    { darkMode = False
    , language = "pl"
    , baseUrl = "https://example.test/"
    , consentDecided = True
    , consentAnalytics = False
    }


baseModel : Model
baseModel =
    let
        model =
            Tuple.first (init baseFlags rootUrl)
    in
    (ModelUpdate.updateShell (\sliceShellUpdate905 -> { sliceShellUpdate905 | currentDate = "2026-06-10", authState = LoggedIn { uid = "user-1", email = "user@example.test" }, language = PL }) (model))


apply : Msg -> Model -> Model
apply msg model =
    case updateHiveActions msg model of
        Just ( updatedModel, _ ) ->
            updatedModel

        Nothing ->
            model


suite : Test
suite =
    describe "hive actions"
        [ describe "action labels"
            [ test "Polish label for OdkladBezMatki" <|
                \_ ->
                    Expect.equal "Odkład bez matki" (hiveActionLabel PL OdkladBezMatki)

            , test "English label for OdkladBezMatki" <|
                \_ ->
                    Expect.equal "Split without queen" (hiveActionLabel EN OdkladBezMatki)

            , test "Polish label for Miodobranie" <|
                \_ ->
                    Expect.equal "Miodobranie" (hiveActionLabel PL Miodobranie)

            , test "English label for Miodobranie" <|
                \_ ->
                    Expect.equal "Honey harvest" (hiveActionLabel EN Miodobranie)

            , test "Polish label for ScinanieMatecznikow" <|
                \_ ->
                    Expect.equal "Ścinanie mateczników" (hiveActionLabel PL ScinanieMatecznikow)

            , test "English label for ScinanieMatecznikow" <|
                \_ ->
                    Expect.equal "Queen cell cutting" (hiveActionLabel EN ScinanieMatecznikow)
            ]
        , describe "frame action detection"
            [ test "Odkład bez matki is a frame action" <|
                \_ ->
                    Expect.equal True (isFrameAction OdkladBezMatki)

            , test "Zsyaniec is not a frame action" <|
                \_ ->
                    Expect.equal False (isFrameAction Zsyaniec)

            , test "Scinanie matecznikow is not a frame action" <|
                \_ ->
                    Expect.equal False (isFrameAction ScinanieMatecznikow)
            ]
        , describe "frame count validation"
            [ test "accepts 1" <|
                \_ ->
                    Expect.equal (Just 1) (validateFrameCount "1")

            , test "accepts 5" <|
                \_ ->
                    Expect.equal (Just 5) (validateFrameCount "5")

            , test "rejects 0" <|
                \_ ->
                    Expect.equal Nothing (validateFrameCount "0")

            , test "rejects negative" <|
                \_ ->
                    Expect.equal Nothing (validateFrameCount "-3")

            , test "rejects empty" <|
                \_ ->
                    Expect.equal Nothing (validateFrameCount "")

            , test "rejects non-numeric" <|
                \_ ->
                    Expect.equal Nothing (validateFrameCount "abc")

            , test "ignores surrounding whitespace" <|
                \_ ->
                    Expect.equal (Just 3) (validateFrameCount "  3  ")
            ]
        , describe "note text"
            [ test "frame action note contains all keys" <|
                \_ ->
                    Expect.equal
                        "[BeeLog akcja ula]\n[AKCJA] Odkład bez matki\n[DATA] 2026-06-10\n[RAMEK] 5\n[AUTOR] user@example.test"
                        (buildNoteText PL "2026-06-10" OdkladBezMatki (Just 5) "user@example.test")

            , test "non-frame action note omits RAMEK" <|
                \_ ->
                    Expect.equal
                        "[BeeLog akcja ula]\n[AKCJA] Zsyaniec\n[DATA] 2026-06-10\n[AUTOR] user@example.test"
                        (buildNoteText PL "2026-06-10" Zsyaniec Nothing "user@example.test")

            , test "English frame action note uses English action label" <|
                \_ ->
                    Expect.equal
                        "[BeeLog akcja ula]\n[AKCJA] Honey harvest\n[DATA] 2026-06-10\n[RAMEK] 4\n[AUTOR] user@example.test"
                        (buildNoteText EN "2026-06-10" Miodobranie (Just 4) "user@example.test")
            ]
        , describe "update"
            [ test "OpenActionPopup opens the popup with empty input" <|
                \_ ->
                    let
                        model =
                            apply (OpenActionPopup OdkladBezMatki Nothing) baseModel
                    in
                    Expect.equal (Just ( OdkladBezMatki, "" )) model.hiveDetail.actionPopup

            , test "OpenActionPopup stores the return-focus test id" <|
                \_ ->
                    let
                        model =
                            apply (OpenActionPopup Miodobranie (Just "hive-action-miodobranie")) baseModel
                    in
                    Expect.equal (Just "hive-action-miodobranie") model.hiveDetail.actionReturnFocusTestId

            , test "CloseActionPopup closes the popup and clears error" <|
                \_ ->
                    let
                        opened =
                            apply (OpenActionPopup OdkladZMatka Nothing) baseModel

                        closed =
                            apply CloseActionPopup opened
                    in
                    Expect.equal Nothing closed.hiveDetail.actionPopup

            , test "UpdateFrameCount updates the popup input" <|
                \_ ->
                    let
                        opened =
                            apply (OpenActionPopup OdkladBezMatki Nothing) baseModel

                        updated =
                            apply (UpdateFrameCount "7") opened
                    in
                    Expect.equal (Just ( OdkladBezMatki, "7" )) updated.hiveDetail.actionPopup

            , test "SaveAction with valid frame count closes popup and saves" <|
                \_ ->
                    let
                        opened =
                            apply (OpenActionPopup OdkladBezMatki Nothing) baseModel

                        saved =
                            apply (SaveAction "apiary-1" "hive-1" OdkladBezMatki "3") opened
                    in
                    Expect.all
                        [ \_ -> Expect.equal Nothing saved.hiveDetail.actionPopup
                        , \_ -> Expect.equal (buildNoteText PL "2026-06-10" OdkladBezMatki (Just 3) "user@example.test") saved.hiveDetail.newNoteText
                        , \_ -> Expect.equal [ "matka" ] saved.hiveDetail.draftNoteTags
                        ]
                        ()

            , test "quick actions append to the current draft and deduplicate tags" <|
                \_ ->
                    let
                        existing =
                            ModelUpdate.updateHiveDetail (\detail -> { detail | newNoteText = "Własna notatka", draftNoteTags = [ "matka" ] }) baseModel

                        saved =
                            apply (SaveAction "apiary-1" "hive-1" OdkladZMatka "4") existing
                    in
                    Expect.all
                        [ \_ -> Expect.equal ("Własna notatka\n" ++ buildNoteText PL "2026-06-10" OdkladZMatka (Just 4) "user@example.test") saved.hiveDetail.newNoteText
                        , \_ -> Expect.equal [ "matka" ] saved.hiveDetail.draftNoteTags
                        ]
                        ()

            , test "SaveAction with invalid frame count keeps popup open and sets error" <|
                \_ ->
                    let
                        opened =
                            apply (OpenActionPopup OdkladBezMatki Nothing) baseModel

                        saved =
                            apply (SaveAction "apiary-1" "hive-1" OdkladBezMatki "0") opened
                    in
                    Expect.equal
                        ( Just ( OdkladBezMatki, "0" )
                        , Just "Liczba ramek musi być liczbą całkowitą większą lub równą 1."
                        )
                        ( saved.hiveDetail.actionPopup, saved.hiveDetail.actionError )

            , test "SaveAction for non-frame action closes popup directly" <|
                \_ ->
                    let
                        saved =
                            apply (SaveAction "apiary-1" "hive-1" Zsyaniec "") baseModel
                    in
                    Expect.all
                        [ \_ -> Expect.equal Nothing saved.hiveDetail.actionPopup
                        , \_ -> Expect.equal [ "matka" ] saved.hiveDetail.draftNoteTags
                        ]
                        ()

            , test "honey harvest quick action adds the inspection tag" <|
                \_ ->
                    let
                        saved =
                            apply (SaveAction "apiary-1" "hive-1" Miodobranie "2") baseModel
                    in
                    Expect.equal [ "przeglad" ] saved.hiveDetail.draftNoteTags

            , test "unhandled message leaves model unchanged" <|
                \_ ->
                    Expect.equal baseModel (apply CloseActionPopup baseModel)
            ]
        ]
