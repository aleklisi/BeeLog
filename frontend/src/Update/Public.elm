module Update.Public exposing (updatePublic)

import Types.Core exposing (Model, Msg(..), PublicProfile, ViewState(..))
import Ports exposing (..)
import PublicProfile as PublicProfile
import Analytics exposing (..)


updatePublic : Msg -> Model -> Maybe ( Model, Cmd Msg )
updatePublic msg model =
    case msg of
        NavigatePublicPath path ->
            if path == model.url.path then
                Just ( model, Cmd.none )
            else
                Just ( model, pushPathCmd model path )

        PublicProfileReceived result ->
            case result of
                Ok maybeProfile ->
                    Just
                        ( { model
                            | publicProfile = maybeProfile
                            , publicProfileLoading = False
                            , publicProfileError = Nothing
                            , publicProfileMarkdownHtml = ""
                          }
                        , maybeProfile |> Maybe.map (.descriptionMarkdown >> jsRenderPublicMarkdown) |> Maybe.withDefault Cmd.none
                        )

                Err error ->
                    Just ( { model | publicProfileLoading = False, publicProfileError = Just error }, Cmd.none )

        OwnerProfileReceived result ->
            case result of
                Ok maybeProfile ->
                    Just
                        ( { model
                            | publicProfile = maybeProfile
                            , publicProfileLoading = False
                            , publicProfileError = Nothing
                            , publicProfileSlugInput = maybeProfile |> Maybe.map .slug |> Maybe.withDefault ""
                            , publicProfileNameInput = maybeProfile |> Maybe.map .displayName |> Maybe.withDefault ""
                            , publicProfileDescriptionInput = maybeProfile |> Maybe.map .descriptionMarkdown |> Maybe.withDefault ""
                            , publicProfileAddressInput = maybeProfile |> Maybe.map .addressText |> Maybe.withDefault ""
                            , publicProfilePhoneInput = maybeProfile |> Maybe.map .phoneOptional |> Maybe.withDefault ""
                            , publicProfilePublishedInput = maybeProfile |> Maybe.map .published |> Maybe.withDefault False
                            , publicProfileMarkdownHtml = ""
                          }
                        , maybeProfile |> Maybe.map (.descriptionMarkdown >> jsRenderPublicMarkdown) |> Maybe.withDefault Cmd.none
                        )

                Err error ->
                    Just ( { model | publicProfileLoading = False, publicProfileError = Just error }, Cmd.none )

        PublicProfileInput field value ->
            Just
                ( case field of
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
                , Cmd.none
                )

        PublicProfilePublishedChanged published ->
            Just ( { model | publicProfilePublishedInput = published }, Cmd.none )

        SavePublicProfile ->
            case model.authState of
                LoggedIn user ->
                    let
                        profile =
                            { slug = model.publicProfileSlugInput
                            , displayName = model.publicProfileNameInput
                            , descriptionMarkdown = model.publicProfileDescriptionInput
                            , addressText = model.publicProfileAddressInput
                            , phoneOptional = model.publicProfilePhoneInput
                            , published = model.publicProfilePublishedInput
                            , photoUrl = Nothing
                            }
                    in
                    Just ( model, jsSavePublicProfile { uid = user.uid, profile = profile } )

                _ ->
                    Just ( model, Cmd.none )

        DeletePublicProfile ->
            case model.authState of
                LoggedIn user ->
                    Just ( model, jsDeletePublicProfile user.uid )

                _ ->
                    Just ( model, Cmd.none )

        ConfirmPublicProfileSlugChange ->
            Just ( { model | confirmPublicProfileSlugChange = True }, Cmd.none )

        CancelPublicProfileSlugChange ->
            Just ( { model | confirmPublicProfileSlugChange = False }, Cmd.none )

        PublicProfilePhotoProcessed result ->
            case result of
                Ok photoUrl ->
                    Just ( { model | publicProfilePhotoInput = photoUrl, publicProfilePhotoChanged = True }, Cmd.none )

                Err error ->
                    Just ( { model | publicProfileError = Just error }, Cmd.none )

        ApiaryMapLocationsReceived result ->
            case result of
                Ok snapshot ->
                    Just ( { model | publicDirectoryMapLocations = snapshot.locations, publicDirectoryMapPending = 0 }, Cmd.none )

                Err _ ->
                    Just ( { model | publicDirectoryMapFailed = model.publicDirectoryMapFailed + 1 }, Cmd.none )

        CopyPublicProfileLink ->
            case model.publicProfile of
                Just profile ->
                    Just ( model, jsCopyText (model.baseUrl ++ "/profil/" ++ profile.slug) )

                Nothing ->
                    Just ( model, Cmd.none )

        PublicDirectoryReceived result ->
            case result of
                Ok profiles ->
                    Just ( { model | publicDirectory = profiles, publicDirectoryLoading = False, publicDirectoryError = Nothing }, Cmd.none )

                Err error ->
                    Just ( { model | publicDirectoryLoading = False, publicDirectoryError = Just error }, Cmd.none )

        _ ->
            Nothing


pushPathCmd : Model -> String -> Cmd Msg
pushPathCmd model path =
    case model.key of
        Just key ->
            Browser.Navigation.pushUrl key path

        Nothing ->
            Cmd.none