module Update.Public exposing (updatePublic)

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
                        { model | url = url }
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
                                        ( { urlModel
                                            | publicDirectoryLoading = True
                                            , publicDirectoryError = Nothing
                                            , publicDirectoryMapLocations = []
                                            , publicDirectoryMapPending = 0
                                            , publicDirectoryMapFailed = 0
                                          }
                                        , Cmd.batch [ jsInitApiaryMap (), jsLoadPublicDirectory () ]
                                        )

                                    Route.PublicProfile slug ->
                                        ( { urlModel | publicProfileLoading = True, publicProfileError = Nothing }
                                        , Cmd.batch [ jsClearApiaryMap (), jsLoadPublicProfile slug ]
                                        )

                                    Route.Landing ->
                                        ( urlModel, jsClearApiaryMap () )

                                    Route.Login ->
                                        ( urlModel, jsClearApiaryMap () )

                                    _ ->
                                        ( urlModel, Cmd.none )

                            ( nextModel, navCmd ) =
                                if Route.sameViewTarget target model.viewState then
                                    ( targetModel, Cmd.none )

                                else
                                    case model.viewHistory of
                                        head :: rest ->
                                            if Route.sameViewTarget head target then
                                                applyNavigation KeepHistory target { targetModel | viewHistory = rest }

                                            else
                                                applyNavigation RecordView target targetModel

                                        [] ->
                                            applyNavigation RecordView target targetModel
                        in
                        ( nextModel, Cmd.batch [ navCmd, routeCmd ] )
                )

        NavigatePublicPath path ->
            if path == model.url.path then
                updatePublic (UrlChanged model.url) model

            else
                Just ( model, pushPathCmd model path )

        PublicProfileReceived result ->
            Just
                (case result of
                    Ok maybeProfile ->
                        ( { model | publicProfile = maybeProfile, publicProfileLoading = False, publicProfileError = Nothing, publicProfileMarkdownHtml = "" }
                        , maybeProfile |> Maybe.map (.descriptionMarkdown >> jsRenderPublicMarkdown) |> Maybe.withDefault Cmd.none
                        )

                    Err error ->
                        ( { model | publicProfileLoading = False, publicProfileError = Just error }, Cmd.none )
                )

        OwnerProfileReceived result ->
            Just
                (case result of
                    Ok maybeProfile ->
                        ( { model
                            | publicProfile = maybeProfile
                            , publicProfileLoading = False
                            , publicProfileError = Nothing
                            , publicProfileSlugInput = maybeProfile |> Maybe.map .slug |> Maybe.withDefault ""
                            , publicProfileNameInput = maybeProfile |> Maybe.map .displayName |> Maybe.withDefault ""
                            , publicProfileDescriptionInput = maybeProfile |> Maybe.map .descriptionMarkdown |> Maybe.withDefault ""
                            , publicProfileAddressInput = maybeProfile |> Maybe.map .addressText |> Maybe.withDefault ""
                            , publicProfilePhoneInput = maybeProfile |> Maybe.map .phone |> Maybe.withDefault ""
                            , publicProfilePublishedInput = maybeProfile |> Maybe.map .published |> Maybe.withDefault False
                            , publicProfilePhotoInput = ""
                            , publicProfilePhotoChanged = False
                          }
                        , maybeProfile |> Maybe.map (.descriptionMarkdown >> jsRenderPublicMarkdown) |> Maybe.withDefault Cmd.none
                        )

                    Err error ->
                        ( { model | publicProfileLoading = False, publicProfileError = Just error }, Cmd.none )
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
                        ( { model
                            | publicDirectory = profiles
                            , publicDirectoryLoading = False
                            , publicDirectoryError = Nothing
                            , publicDirectoryMapLocations = []
                            , publicDirectoryMapPending = List.length candidates
                            , publicDirectoryMapFailed = 0
                          }
                        , geocodeCmd
                        )

                    Err error ->
                        ( { model | publicDirectoryLoading = False, publicDirectoryError = Just error }, Cmd.none )
                )

        ApiaryMapLocationsReceived result ->
            Just
                (case result of
                    Ok snapshot ->
                        ( { model
                            | publicDirectoryMapLocations = snapshot.locations
                            , publicDirectoryMapPending = snapshot.pending
                            , publicDirectoryMapFailed = snapshot.failed
                          }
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
                                { model | publicProfileSlugInput = value }

                            "name" ->
                                { model | publicProfileNameInput = value }

                            "description" ->
                                { model | publicProfileDescriptionInput = value }

                            "address" ->
                                { model | publicProfileAddressInput = value }

                            "phone" ->
                                { model | publicProfilePhoneInput = value }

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
                ( { model | publicProfilePublishedInput = published }, Cmd.none )

        PublicProfilePhotoProcessed result ->
            Just
                (case result of
                    Ok dataUrl ->
                        ( { model | publicProfilePhotoInput = dataUrl, publicProfilePhotoChanged = True, publicProfileError = Nothing }, Cmd.none )

                    Err error ->
                        ( { model | publicProfileError = Just error }, Cmd.none )
                )

        SavePublicProfile ->
            Just
                (savePublicProfile model False)

        ConfirmPublicProfileSlugChange ->
            Just
                (savePublicProfile model True)

        CancelPublicProfileSlugChange ->
            Just
                ( { model | confirmPublicProfileSlugChange = False }, Cmd.none )

        CopyPublicProfileLink ->
            Just
                ( model, jsCopyPublicProfileLink model.publicProfileSlugInput )

        DeletePublicProfile ->
            Just
                (case ( model.authState, model.publicProfile ) of
                    ( LoggedIn user, Just profile ) ->
                        ( { model | publicProfileLoading = True, publicProfileError = Nothing }, jsDeletePublicProfile { uid = user.uid, slug = profile.slug } )

                    _ ->
                        ( { model
                            | publicProfileError =
                                Just
                                    (if model.language == EN then
                                        "Sign in to manage your public profile."

                                     else
                                        "Zaloguj się, aby zarządzać profilem publicznym."
                                    )
                          }
                        , Cmd.none
                        )
                )

        _ ->
            Nothing
