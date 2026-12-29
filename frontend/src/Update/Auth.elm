module Update.Auth exposing (updateAuth)

import ModelUpdate
import Dict
import ModelSync exposing (isPublicView)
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
                ( (ModelUpdate.updateData (\sliceDataUpdate29 -> { sliceDataUpdate29 | apiaries = [], notes = [], notesByHive = Dict.empty }) (ModelUpdate.updateShell (\sliceShellUpdate72 -> { sliceShellUpdate72 | authState = LoggedOut, authResolved = True, viewState = LoginView, viewHistory = [], accessEmail = "", accessAdminEmail = "" }) (model)))
                , Cmd.batch [ jsLogout (), pushPathCmd model "/login" ]
                )

        AccessDeniedReceived { email, adminEmail } ->
            Just (restrictedAccess model email adminEmail AccessDeniedView)

        AccessConfigErrorReceived { email, adminEmail } ->
            Just (restrictedAccess model email adminEmail AccessConfigErrorView)

        OpenPrivacyPolicy ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate71 -> { sliceShellUpdate71 | showPrivacyPolicy = True }) (model)), Cmd.none )

        ClosePrivacyPolicy ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate69 -> { sliceShellUpdate69 | showPrivacyPolicy = False }) (model)), Cmd.none )

        SetConsent consent ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate66 -> { sliceShellUpdate66 | consentDecided = True, consentAnalytics = consent.analytics }) (model))
                , jsSaveConsent { necessary = consent.necessary, analytics = consent.analytics }
                )

        ToggleConsentAnalytics ->
            Just
                (let
                    newAnalytics =
                        not model.shell.consentAnalytics
                 in
                 ( (ModelUpdate.updateShell (\sliceShellUpdate62 -> { sliceShellUpdate62 | consentAnalytics = newAnalytics }) (model))
                 , jsSaveConsent { necessary = True, analytics = newAnalytics }
                 )
                )

        OpenAccountDeletion ->
            Just
                ( (ModelUpdate.updateSettings (\sliceSettingsUpdate36 -> { sliceSettingsUpdate36 | showAccountDeletion = True, deletionPhrase = "", deletionError = Nothing }) (model)), Cmd.none )

        CloseAccountDeletion ->
            Just
                (if model.settings.deletionBusy then
                    ( model, Cmd.none )

                 else
                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate35 -> { sliceSettingsUpdate35 | showAccountDeletion = False, deletionError = Nothing }) (model)), Cmd.none )
                )

        UpdateDeletionPhrase phrase ->
            Just
                ( (ModelUpdate.updateSettings (\sliceSettingsUpdate33 -> { sliceSettingsUpdate33 | deletionPhrase = phrase, deletionError = Nothing }) (model)), Cmd.none )

        SubmitAccountDeletion ->
            Just
                (if model.settings.deletionBusy then
                    ( model, Cmd.none )

                 else if model.settings.deletionPhrase /= "Tak, usuwam konto!" then
                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate30 -> { sliceSettingsUpdate30 | deletionError = Just "Wpisana fraza jest nieprawidłowa." }) (model)), Cmd.none )

                 else
                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate26 -> { sliceSettingsUpdate26 | deletionBusy = True, deletionError = Nothing }) (model)), jsDeleteAccount model.settings.deletionPhrase )
                )

        AccountDeletionFinished result ->
            Just
                (case result of
                    Ok _ ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate57 -> { sliceShellUpdate57 | authState = LoggedOut, authResolved = True, viewState = LoginView, viewHistory = [], successMessage = Just
                                    (if model.shell.language == EN then
                                        "Your account and data were deleted."

                                     else
                                        "Konto i dane zostały usunięte."
                                    ) }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate21 -> { sliceSettingsUpdate21 | showAccountDeletion = False, deletionBusy = False }) (model))))
                        , jsLogout ()
                        )

                    Err err ->
                        ( (ModelUpdate.updateSettings (\sliceSettingsUpdate15 -> { sliceSettingsUpdate15 | deletionBusy = False, deletionError = Just err }) (model)), Cmd.none )
                )

        _ ->
            Nothing


restrictedAccess : Model -> String -> String -> ViewState -> ( Model, Cmd Msg )
restrictedAccess model email adminEmail restrictedView =
    ( (ModelUpdate.updateData (\sliceDataUpdate23 -> { sliceDataUpdate23 | apiaries = [], apiariesLoaded = False, hives = [], uliki = [], notes = [], notesByHive = Dict.empty, queenRearingLoaded = False }) (ModelUpdate.updateShell (\sliceShellUpdate51 -> { sliceShellUpdate51 | authState = LoggedOut, authResolved = True, viewState = if isPublicView model.shell.viewState then
                model.shell.viewState

            else
                restrictedView, viewHistory = [], accessEmail = email, accessAdminEmail = adminEmail }) ((ModelUpdate.updateTodo (\sliceTodoUpdate2 -> { sliceTodoUpdate2 | todoItems = [], todoTotalCount = 0, todoUrgentCount = 0, todoLoaded = False }) (model)))))
    , Cmd.none
    )
