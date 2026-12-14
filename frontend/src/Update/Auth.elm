module Update.Auth exposing (updateAuth)

import Dict
import Navigation exposing (pushPathCmd)
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)


updateAuth : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateAuth msg model =
    case msg of
        ClickLogout ->
            Just
                ( { model | authState = LoggedOut, viewState = LoginView, apiaries = [], notes = [], notesByHive = Dict.empty, viewHistory = [] }
                , Cmd.batch [ jsLogout (), pushPathCmd model "/login" ]
                )

        OpenPrivacyPolicy ->
            Just
                ( { model | showPrivacyPolicy = True }, Cmd.none )

        ClosePrivacyPolicy ->
            Just
                ( { model | showPrivacyPolicy = False }, Cmd.none )

        SetConsent consent ->
            Just
                ( { model | consentDecided = True, consentAnalytics = consent.analytics }
                , jsSaveConsent { necessary = consent.necessary, analytics = consent.analytics }
                )

        ToggleConsentAnalytics ->
            Just
                (let
                    newAnalytics =
                        not model.consentAnalytics
                 in
                 ( { model | consentAnalytics = newAnalytics }
                 , jsSaveConsent { necessary = True, analytics = newAnalytics }
                 )
                )

        OpenAccountDeletion ->
            Just
                ( { model | showAccountDeletion = True, deletionPhrase = "", deletionError = Nothing }, Cmd.none )

        CloseAccountDeletion ->
            Just
                (if model.deletionBusy then
                    ( model, Cmd.none )

                 else
                    ( { model | showAccountDeletion = False, deletionError = Nothing }, Cmd.none )
                )

        UpdateDeletionPhrase phrase ->
            Just
                ( { model | deletionPhrase = phrase, deletionError = Nothing }, Cmd.none )

        SubmitAccountDeletion ->
            Just
                (if model.deletionBusy then
                    ( model, Cmd.none )

                 else if model.deletionPhrase /= "Tak, usuwam konto!" then
                    ( { model | deletionError = Just "Wpisana fraza jest nieprawidłowa." }, Cmd.none )

                 else
                    ( { model | deletionBusy = True, deletionError = Nothing }, jsDeleteAccount model.deletionPhrase )
                )

        AccountDeletionFinished result ->
            Just
                (case result of
                    Ok _ ->
                        ( { model
                            | showAccountDeletion = False
                            , deletionBusy = False
                            , authState = LoggedOut
                            , viewState = LoginView
                            , viewHistory = []
                            , successMessage =
                                Just
                                    (if model.language == EN then
                                        "Your account and data were deleted."

                                     else
                                        "Konto i dane zostały usunięte."
                                    )
                          }
                        , jsLogout ()
                        )

                    Err err ->
                        ( { model | deletionBusy = False, deletionError = Just err }, Cmd.none )
                )

        _ ->
            Nothing
