module Update.Weather exposing (updateWeather)

import ModelUpdate
import Notes.Tags as NoteTags
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.Weather exposing (WeatherResponse)
import Weather


updateWeather : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateWeather msg model =
    case msg of
        AddWeather target apiaryId ->
            Just (requestWeather target apiaryId model)

        UpdateVarroaWeatherLine value ->
            Just
                ( (ModelUpdate.updateCommercialHive (\commercial -> { commercial | varroaWeatherLine = value, varroaWeatherError = Nothing }) model)
                , Cmd.none
                )

        WeatherReceived result ->
            Just (applyWeatherResult result model)

        _ ->
            Nothing


ownerAddress : Model -> String
ownerAddress model =
    model.publicProfile.publicProfile
        |> Maybe.map .addressText
        |> Maybe.withDefault ""
        |> String.trim


weatherDateFor : String -> String -> Model -> String
weatherDateFor target apiaryId model =
    if target == "varroa" then
        let
            method =
                model.data.apiaries
                    |> List.filter (\apiary -> apiary.id == apiaryId)
                    |> List.head
                    |> Maybe.map .varroaMonitoringMethod
                    |> Maybe.withDefault "osyp"

            rawDate =
                if method == "na100pszczol" then
                    model.commercialHive.varroaFormInsertionDate

                else
                    model.commercialHive.varroaFormRemovalDate

            trimmedDate =
                String.trim rawDate
        in
        if trimmedDate == "" then
            model.shell.currentDate

        else
            trimmedDate

    else
        model.shell.currentDate


requestWeather : String -> String -> Model -> ( Model, Cmd Msg )
requestWeather target apiaryId model =
    let
        address =
            ownerAddress model

        dateIso =
            weatherDateFor target apiaryId model
    in
    if address == "" then
        ( setWeatherState target False (Just "no-address") model, Cmd.none )

    else
        ( setWeatherState target True Nothing model
        , jsFetchWeather { target = target, address = address, dateIso = dateIso }
        )


setWeatherState : String -> Bool -> Maybe String -> Model -> Model
setWeatherState target loading error model =
    if target == "varroa" then
        ModelUpdate.updateCommercialHive
            (\commercial ->
                { commercial
                    | varroaWeatherLoading = loading
                    , varroaWeatherError = error
                }
            )
            model

    else
        ModelUpdate.updateHiveDetail
            (\hiveDetail ->
                { hiveDetail
                    | noteWeatherLoading = loading
                    , noteWeatherError = error
                }
            )
            model


applyWeatherResult : Result String WeatherResponse -> Model -> ( Model, Cmd Msg )
applyWeatherResult result model =
    case result of
        Err _ ->
            let
                noteFailed =
                    if model.hiveDetail.noteWeatherLoading then
                        ModelUpdate.updateHiveDetail
                            (\hiveDetail ->
                                { hiveDetail
                                    | noteWeatherLoading = False
                                    , noteWeatherError = Just "parse"
                                }
                            )
                            model

                    else
                        model

                varroaFailed =
                    if model.commercialHive.varroaWeatherLoading then
                        ModelUpdate.updateCommercialHive
                            (\commercial ->
                                { commercial
                                    | varroaWeatherLoading = False
                                    , varroaWeatherError = Just "parse"
                                }
                            )
                            noteFailed

                    else
                        noteFailed
            in
            ( varroaFailed, Cmd.none )

        Ok response ->
            if String.toLower (String.trim response.target) == "varroa" then
                applyVarroaWeather response model

            else
                applyNoteWeather response model


applyNoteWeather : WeatherResponse -> Model -> ( Model, Cmd Msg )
applyNoteWeather response model =
    if not model.hiveDetail.noteWeatherLoading then
        ( model, Cmd.none )

    else
        case response.data of
            Ok weather ->
                let
                    tags =
                        case NoteTags.addTag "pogoda" model.hiveDetail.draftNoteTags of
                            Ok updated ->
                                updated

                            Err _ ->
                                model.hiveDetail.draftNoteTags
                in
                ( ModelUpdate.updateHiveDetail
                    (\hiveDetail ->
                        { hiveDetail
                            | noteWeatherLoading = False
                            , noteWeatherError = Nothing
                            , newNoteText = Weather.upsertWeatherLine (Weather.formatLine model.shell.language weather) hiveDetail.newNoteText
                            , draftNoteTags = tags
                        }
                    )
                    model
                , Cmd.none
                )

            Err reason ->
                ( ModelUpdate.updateHiveDetail
                    (\hiveDetail ->
                        { hiveDetail
                            | noteWeatherLoading = False
                            , noteWeatherError = Just reason
                        }
                    )
                    model
                , Cmd.none
                )


applyVarroaWeather : WeatherResponse -> Model -> ( Model, Cmd Msg )
applyVarroaWeather response model =
    if not model.commercialHive.varroaWeatherLoading then
        ( model, Cmd.none )

    else
        case response.data of
            Ok weather ->
                ( ModelUpdate.updateCommercialHive
                    (\commercial ->
                        { commercial
                            | varroaWeatherLoading = False
                            , varroaWeatherError = Nothing
                            , varroaWeatherLine = Weather.upsertWeatherLine (Weather.formatLine model.shell.language weather) commercial.varroaWeatherLine
                        }
                    )
                    model
                , Cmd.none
                )

            Err reason ->
                ( ModelUpdate.updateCommercialHive
                    (\commercial ->
                        { commercial
                            | varroaWeatherLoading = False
                            , varroaWeatherError = Just reason
                        }
                    )
                    model
                , Cmd.none
                )
