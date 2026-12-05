module PublicRoutes exposing (normalizePath, resolve)

import PublicProfile exposing (validSlug)
import Types.Core exposing (ViewState(..))


normalizePath : String -> String
normalizePath path =
    let
        trimmed =
            if String.endsWith "/" path && path /= "/" then
                String.dropRight 1 path

            else
                path
    in
    if trimmed == "" then "/" else trimmed


resolve : String -> Maybe ViewState
resolve path =
    let
        normalized =
            normalizePath path
    in
    case normalized of
        "/" ->
            Just PublicLandingView

        "/login" ->
            Just LoginView

        "/nasze-pasieki" ->
            Just PublicDirectoryView

        _ ->
            if String.startsWith "/" normalized && normalized /= "/" then
                let
                    slug =
                        String.dropLeft 1 normalized
                in
                if not (String.contains "/" slug) && validSlug slug then
                    Just (PublicProfileView slug)

                else
                    Nothing

            else
                Nothing