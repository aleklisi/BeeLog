module Update.Auth exposing (updateAuth)

import Types.Core exposing (Model, Msg(..), AuthState(..), ViewState(..), Language(..))
import Ports exposing (..)
import Analytics exposing (..)


updateAuth : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateAuth msg model =
    case msg of
        ClickLogout ->
            Just ( { model | authState = LoggedOut, viewState = PublicLandingView }, jsLogout () )

        OpenPrivacyPolicy ->
            Just ( { model | showPrivacyPolicy = True }, Cmd.none )

        ClosePrivacyPolicy ->
            Just ( { model | showPrivacyPolicy = False }, Cmd.none )

        SetConsent consent ->
            let
                updatedModel =
                    { model
                        | consentDecided = consent.necessary
                        , consentAnalytics = consent.analytics
                    }

                cmd =
                    jsSaveConsent { necessary = consent.necessary, analytics = consent.analytics }
            in
            Just ( updatedModel, cmd )

        ToggleConsentAnalytics ->
            let
                newAnalytics = not model.consentAnalytics

                updatedModel =
                    { model | consentAnalytics = newAnalytics }

                cmd =
                    jsSaveConsent { necessary = model.consentDecided, analytics = newAnalytics }
            in
            Just ( updatedModel, cmd )

        OpenAccountDeletion ->
            Just ( { model | showAccountDeletion = True, deletionPhrase = "", deletionError = Nothing }, Cmd.none )

        CloseAccountDeletion ->
            Just ( { model | showAccountDeletion = False, deletionPhrase = "", deletionError = Nothing }, Cmd.none )

        UpdateDeletionPhrase phrase ->
            Just ( { model | deletionPhrase = phrase, deletionError = Nothing }, Cmd.none )

        SubmitAccountDeletion ->
            if model.deletionPhrase == "USUŃ KONTO" || model.deletionPhrase == "DELETE ACCOUNT" then
                case model.authState of
                    LoggedIn user ->
                        Just ( { model | deletionBusy = True, deletionError = Nothing }, jsDeleteAccount user.uid )

                    _ ->
                        Just ( { model | deletionError = Just "Nie jesteś zalogowany." }, Cmd.none )
            else
                Just ( { model | deletionError = Just (if model.language == EN then "Type DELETE ACCOUNT to confirm" else "Wpisz USUŃ KONTO aby potwierdzić") }, Cmd.none )

        AccountDeletionFinished result ->
            case result of
                Ok _ ->
                    Just ( { model | authState = LoggedOut, viewState = PublicLandingView, showAccountDeletion = False, deletionBusy = False, deletionPhrase = "" }, jsLogout () )

                Err error ->
                    Just ( { model | deletionBusy = False, deletionError = Just error }, Cmd.none )

        _ ->
            Nothing