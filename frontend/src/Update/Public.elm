module Update.Public exposing (updatePublic)

import ModelUpdate
import ApiaryMap
import Browser
import Browser.Navigation as Nav
import ModelSync exposing (..)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation, pushPathCmd)
import Ports exposing (..)
import Route
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Url


updatePublic : Msg -> Model -> Maybe ( Model, Cmd Msg )
updatePublic msg model =
    case msg of
        LinkClicked urlRequest ->
            Just
                (case urlRequest of
                    Browser.Internal url ->
                        ( model, pushPathCmd model (Url.toString url) )

                    Browser.External href ->
                        ( model, Nav.load href )
                )

        UrlChanged url ->
            Just
                (let
                    route =
                        Route.fromUrl url

                    urlModel =
                        (ModelUpdate.updateShell (\sliceShellUpdate394 -> { sliceShellUpdate394 | url = url }) (model))
                 in
                 case route of
                    Route.NotFound ->
                        ( urlModel, Cmd.none )

                    _ ->
                        let
                            target =
                                Route.viewStateForRoute route

                            ( targetModel, routeCmd ) =
                                case route of
                                    Route.PublicDirectory ->
                                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate219 -> { slicePublicProfileUpdate219 | publicDirectoryLoading = True, publicDirectoryError = Nothing, publicDirectoryMapLocations = [], publicDirectoryMapPending = 0, publicDirectoryMapFailed = 0 }) (urlModel))
                                        , Cmd.batch [ jsInitApiaryMap (), jsLoadPublicDirectory () ]
                                        )

                                    Route.PublicProfile slug ->
                                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate218 -> { slicePublicProfileUpdate218 | publicProfileLoading = True, publicProfileError = Nothing }) (urlModel))
                                        , Cmd.batch [ jsClearApiaryMap (), jsLoadPublicProfile slug ]
                                        )

                                    Route.Landing ->
                                        ( urlModel, jsClearApiaryMap () )

                                    Route.Login ->
                                        ( urlModel, jsClearApiaryMap () )

                                    _ ->
                                        ( urlModel, Cmd.none )

                            ( nextModel, navCmd ) =
                                if Route.sameViewTarget target model.shell.viewState then
                                    ( targetModel, Cmd.none )

                                else
                                    case model.shell.viewHistory of
                                        head :: rest ->
                                            if Route.sameViewTarget head target then
                                                applyNavigation KeepHistory target (ModelUpdate.updateShell (\sliceShellUpdate393 -> { sliceShellUpdate393 | viewHistory = rest }) (targetModel))

                                            else
                                                applyNavigation RecordView target targetModel

                                        [] ->
                                            applyNavigation RecordView target targetModel
                        in
                        ( nextModel, Cmd.batch [ navCmd, routeCmd ] )
                )

        NavigatePublicPath path ->
            if path == model.shell.url.path then
                updatePublic (UrlChanged model.shell.url) model

            else
                Just ( model, pushPathCmd model path )

        PublicProfileReceived result ->
            Just
                (case result of
                    Ok maybeProfile ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate216 -> { slicePublicProfileUpdate216 | publicProfile = maybeProfile, publicProfileLoading = False, publicProfileError = Nothing, publicProfileMarkdownHtml = "" }) (model))
                        , maybeProfile |> Maybe.map (.descriptionMarkdown >> jsRenderPublicMarkdown) |> Maybe.withDefault Cmd.none
                        )

                    Err error ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate213 -> { slicePublicProfileUpdate213 | publicProfileLoading = False, publicProfileError = Just error }) (model)), Cmd.none )
                )

        OwnerProfileReceived result ->
            Just
                (case result of
                    Ok maybeProfile ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate209 -> { slicePublicProfileUpdate209 | publicProfile = maybeProfile, publicProfileLoading = False, publicProfileError = Nothing, publicProfileSlugInput = maybeProfile |> Maybe.map .slug |> Maybe.withDefault "", publicProfileNameInput = maybeProfile |> Maybe.map .displayName |> Maybe.withDefault "", publicProfileDescriptionInput = maybeProfile |> Maybe.map .descriptionMarkdown |> Maybe.withDefault "", publicProfileAddressInput = maybeProfile |> Maybe.map .addressText |> Maybe.withDefault "", publicProfilePhoneInput = maybeProfile |> Maybe.map .phone |> Maybe.withDefault "", publicProfilePublishedInput = maybeProfile |> Maybe.map .published |> Maybe.withDefault False, publicProfilePhotoInput = "", publicProfilePhotoChanged = False }) (model))
                        , maybeProfile |> Maybe.map (.descriptionMarkdown >> jsRenderPublicMarkdown) |> Maybe.withDefault Cmd.none
                        )

                    Err error ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate204 -> { slicePublicProfileUpdate204 | publicProfileLoading = False, publicProfileError = Just error }) (model)), Cmd.none )
                )

        PublicDirectoryReceived result ->
            Just
                (case result of
                    Ok profiles ->
                        let
                            candidates =
                                ApiaryMap.candidatesFromProfiles profiles

                            geocodeCmd =
                                if List.isEmpty candidates then
                                    Cmd.batch [ jsInitApiaryMap (), jsUpdateApiaryMap [] ]

                                else
                                    Cmd.batch [ jsInitApiaryMap (), jsGeocodeApiaryAddresses candidates ]
                        in
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate198 -> { slicePublicProfileUpdate198 | publicDirectory = profiles, publicDirectoryLoading = False, publicDirectoryError = Nothing, publicDirectoryMapLocations = [], publicDirectoryMapPending = List.length candidates, publicDirectoryMapFailed = 0 }) (model))
                        , geocodeCmd
                        )

                    Err error ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate191 -> { slicePublicProfileUpdate191 | publicDirectoryLoading = False, publicDirectoryError = Just error }) (model)), Cmd.none )
                )

        ApiaryMapLocationsReceived result ->
            Just
                (case result of
                    Ok snapshot ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate183 -> { slicePublicProfileUpdate183 | publicDirectoryMapLocations = snapshot.locations, publicDirectoryMapPending = snapshot.pending, publicDirectoryMapFailed = snapshot.failed }) (model))
                        , jsUpdateApiaryMap snapshot.locations
                        )

                    Err _ ->
                        ( model, Cmd.none )
                )

        PublicProfileInput field value ->
            Just
                (let
                    updated =
                        case field of
                            "slug" ->
                                (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate174 -> { slicePublicProfileUpdate174 | publicProfileSlugInput = value }) (model))

                            "name" ->
                                (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate164 -> { slicePublicProfileUpdate164 | publicProfileNameInput = value }) (model))

                            "description" ->
                                (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate153 -> { slicePublicProfileUpdate153 | publicProfileDescriptionInput = value }) (model))

                            "address" ->
                                (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate141 -> { slicePublicProfileUpdate141 | publicProfileAddressInput = value }) (model))

                            "phone" ->
                                (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate128 -> { slicePublicProfileUpdate128 | publicProfilePhoneInput = value }) (model))

                            _ ->
                                model
                 in
                 ( updated
                 , if field == "description" then
                    jsRenderPublicMarkdown value

                   else
                    Cmd.none
                 )
                )

        PublicProfilePublishedChanged published ->
            Just
                ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate114 -> { slicePublicProfileUpdate114 | publicProfilePublishedInput = published }) (model)), Cmd.none )

        PublicProfilePhotoProcessed result ->
            Just
                (case result of
                    Ok dataUrl ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate99 -> { slicePublicProfileUpdate99 | publicProfilePhotoInput = dataUrl, publicProfilePhotoChanged = True, publicProfileError = Nothing }) (model)), Cmd.none )

                    Err error ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate83 -> { slicePublicProfileUpdate83 | publicProfileError = Just error }) (model)), Cmd.none )
                )

        SavePublicProfile ->
            Just
                (savePublicProfile model False)

        ConfirmPublicProfileSlugChange ->
            Just
                (savePublicProfile model True)

        CancelPublicProfileSlugChange ->
            Just
                ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate66 -> { slicePublicProfileUpdate66 | confirmPublicProfileSlugChange = False }) (model)), Cmd.none )

        CopyPublicProfileLink ->
            Just
                ( model, jsCopyPublicProfileLink model.publicProfile.publicProfileSlugInput )

        DeletePublicProfile ->
            Just
                (case ( model.shell.authState, model.publicProfile.publicProfile ) of
                    ( LoggedIn user, Just profile ) ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate48 -> { slicePublicProfileUpdate48 | publicProfileLoading = True, publicProfileError = Nothing }) (model)), jsDeletePublicProfile { uid = user.uid, slug = profile.slug } )

                    _ ->
                        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate29 -> { slicePublicProfileUpdate29 | publicProfileError = Just
                                    (if model.shell.language == EN then
                                        "Sign in to manage your public profile."

                                     else
                                        "Zaloguj się, aby zarządzać profilem publicznym."
                                    ) }) (model))
                        , Cmd.none
                        )
                )

        _ ->
            Nothing
