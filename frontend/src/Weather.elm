module Weather exposing (errorMessage, formatFixed1, formatLine, isWeatherLine, upsertWeatherLine)

import Types.Language exposing (Language(..))
import Types.Weather exposing (WeatherData)


formatFixed1 : Float -> String
formatFixed1 value =
    let
        scaled =
            round (value * 10)

        absScaled =
            abs scaled

        whole =
            absScaled // 10

        fraction =
            modBy 10 absScaled

        sign =
            if scaled < 0 then
                "-"

            else
                ""
    in
    sign ++ String.fromInt whole ++ "." ++ String.fromInt fraction


formatLine : Language -> WeatherData -> String
formatLine language data =
    let
        prefix =
            case language of
                PL ->
                    "[POGODA]"

                EN ->
                    "[WEATHER]"

        windLabel =
            case language of
                PL ->
                    "wiatr"

                EN ->
                    "wind"

        precipLabel =
            case language of
                PL ->
                    "opady"

                EN ->
                    "precip"
        details =
            formatFixed1 data.tempC
                ++ "°C, "
                ++ windLabel
                ++ " "
                ++ String.fromInt (round data.windKmh)
                ++ " km/h, "
                ++ precipLabel
                ++ " "
                ++ formatFixed1 data.precipMm
                ++ " mm"

        cityLabel =
            String.trim data.city
    in
    if cityLabel == "" then
        prefix ++ " " ++ details

    else
        prefix ++ " " ++ cityLabel ++ ": " ++ details


isWeatherLine : String -> Bool
isWeatherLine line =
    let
        trimmed =
            String.trim line
    in
    String.startsWith "[POGODA]" trimmed || String.startsWith "[WEATHER]" trimmed


upsertWeatherLine : String -> String -> String
upsertWeatherLine newLine text =
    if String.trim text == "" then
        newLine

    else
        let
            lines =
                String.split "\n" text

            step line ( acc, replaced ) =
                if isWeatherLine line then
                    if replaced then
                        ( acc, True )

                    else
                        ( newLine :: acc, True )

                else
                    ( line :: acc, replaced )

            ( reversed, didReplace ) =
                List.foldl step ( [], False ) lines

            updated =
                List.reverse reversed
        in
        if didReplace then
            String.join "\n" updated

        else if String.endsWith "\n" text then
            text ++ newLine

        else
            text ++ "\n" ++ newLine


errorMessage : Language -> String -> String
errorMessage language reason =
    case language of
        PL ->
            case reason of
                "offline" ->
                    "Brak połączenia z siecią, a pogoda nie jest zapisana w pamięci. Możesz nadal zapisać notatkę."

                "timeout" ->
                    "Pobieranie pogody trwało zbyt długo. Możesz nadal zapisać notatkę."

                "no-address" ->
                    "Dodaj adres pasieki w profilu publicznym, aby pobrać pogodę."

                "geocode" ->
                    "Nie udało się ustalić współrzędnych adresu pasieki. Możesz nadal zapisać notatkę."

                "http" ->
                    "Serwer pogody zwrócił błąd. Możesz nadal zapisać notatkę."

                "parse" ->
                    "Nie udało się odczytać danych pogodowych. Możesz nadal zapisać notatkę."

                "invalid" ->
                    "Nieprawidłowa data pogody. Możesz nadal zapisać notatkę."

                "network" ->
                    "Nie udało się pobrać pogody. Możesz nadal zapisać notatkę."

                _ ->
                    "Nie udało się pobrać pogody. Możesz nadal zapisać notatkę."

        EN ->
            case reason of
                "offline" ->
                    "You are offline and no cached weather is available. You can still save the note."

                "timeout" ->
                    "Fetching weather timed out. You can still save the note."

                "no-address" ->
                    "Add the apiary address in your public profile to fetch weather."

                "geocode" ->
                    "Could not resolve the apiary address. You can still save the note."

                "http" ->
                    "The weather service returned an error. You can still save the note."

                "parse" ->
                    "Could not read the weather data. You can still save the note."

                "invalid" ->
                    "The weather date is invalid. You can still save the note."

                "network" ->
                    "Could not fetch weather. You can still save the note."

                _ ->
                    "Could not fetch weather. You can still save the note."
