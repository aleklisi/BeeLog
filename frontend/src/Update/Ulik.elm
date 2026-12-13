module Update.Ulik exposing (updateUlik)

import Types.Core exposing (Model, Msg(..), User, ViewState(..), UlikWeselny, UlikState(..), UlikModalType(..), AuthState(..))
import Ports exposing (..)
import Analytics exposing (..)
import Types.TrutowskZapotrzebowanie as Z


updateUlik : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateUlik msg model =
    case msg of
        OpenNewUlikModal ->
            Just ( { model | showNewUlikModal = True, newUlikName = "", newUlikHiveType = "Mini plus" }, Cmd.none )

        CloseNewUlikModal ->
            Just ( { model | showNewUlikModal = False, newUlikName = "", newUlikHiveType = "Mini plus" }, Cmd.none )

        UpdateNewUlikName name ->
            Just ( { model | newUlikName = name }, Cmd.none )

        UpdateNewUlikHiveType hiveType ->
            Just ( { model | newUlikHiveType = hiveType }, Cmd.none )

        SubmitCreateUlik apiaryId ->
            if String.trim model.newUlikName /= "" then
                case model.authState of
                    LoggedIn user ->
                        let
                            ulik =
                                { name = String.trim model.newUlikName
                                , hiveType = model.newUlikHiveType
                                , queen = Nothing
                                , queenIntroducedAt = Nothing
                                , state = Bezmatek
                                , opalitColor = Nothing
                                , opalitNumber = Nothing
                                }
                        in
                        Just ( { model | showNewUlikModal = False }, jsCreateUlik { apiaryId = apiaryId, name = String.trim model.newUlikName, hiveType = model.newUlikHiveType } )

                    _ ->
                        Just ( model, Cmd.none )
            else
                Just ( model, Cmd.none )

        UpdateUlikField apiaryId ulikId field value ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedUliki = List.map (\u -> if u.id == ulikId then updateUlikField u field value else u) model.uliki
                        saveCmd = jsUpdateUlik { apiaryId = apiaryId, ulikId = ulikId, field = field, value = value }
                    in
                    Just ( { model | uliki = updatedUliki }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        UpdateUlikQueenIntroducedAt apiaryId ulikId date ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedUliki = List.map (\u -> if u.id == ulikId then { u | queenIntroducedAt = date } else u) model.uliki
                        saveCmd = jsUpdateUlik { apiaryId = apiaryId, ulikId = ulikId, field = "queenIntroducedAt", value = Maybe.withDefault "" date }
                    in
                    Just ( { model | uliki = updatedUliki }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        OpenUlikModal apiaryId ulikId modalType ->
            case List.filter (\u -> u.id == ulikId) model.uliki |> List.head of
                Just ulik ->
                    Just ( { model | activeUlikModal = Just { apiaryId = apiaryId, ulikId = ulikId, modalType = modalType }, modalBreedLine = ulik.queen.breedLine, modalHatchDate = ulik.expectedHatchDate, modalIntroducedDate = ulik.queenIntroducedAt |> Maybe.withDefault "", modalIsOpalitkovana = if ulik.queen.hasOpalit then "Tak" else "Nie", modalOpalitColor = ulik.queen.color, modalOpalitNumber = ulik.queen.number }, Cmd.none )

                Nothing ->
                    Just ( model, Cmd.none )

        CloseUlikModal ->
            Just ( { model | activeUlikModal = Nothing }, Cmd.none )

        UpdateModalBreedLine breedLine ->
            Just ( { model | modalBreedLine = breedLine }, Cmd.none )

        UpdateModalHatchDate date ->
            Just ( { model | modalHatchDate = date }, Cmd.none )

        UpdateModalIntroducedDate date ->
            Just ( { model | modalIntroducedDate = date }, Cmd.none )

        UpdateModalIsOpalitkovana value ->
            Just ( { model | modalIsOpalitkovana = value }, Cmd.none )

        UpdateModalOpalitColor color ->
            Just ( { model | modalOpalitColor = color }, Cmd.none )

        UpdateModalOpalitNumber number ->
            Just ( { model | modalOpalitNumber = number }, Cmd.none )

        SubmitUlikModal apiaryId ulikId modalType ->
            case model.authState of
                LoggedIn _ ->
                    let
                        ( field, value ) = case modalType of
                            ModalPoddajMatecznik ->
                                ( "queen", model.modalBreedLine )

                            ModalPoddajMatkeNieunasiennioną ->
                                ( "hatchDate", model.modalHatchDate )

                            ModalZaopalitkuj ->
                                ( "opalitkovana", model.modalIsOpalitkovana )
                    in
                    Just ( { model | activeUlikModal = Nothing }, jsUpdateUlik { apiaryId = apiaryId, ulikId = ulikId, field = field, value = value } )

                _ ->
                    Just ( { model | activeUlikModal = Nothing }, Cmd.none )

        TransitionUlikState apiaryId ulikId newState ->
            case model.authState of
                LoggedIn _ ->
                    Just ( model, jsUpdateUlik { apiaryId = apiaryId, ulikId = ulikId, field = "state", value = ulikStateToString newState } )

                _ ->
                    Just ( model, Cmd.none )

        OpenRenameUlikModal apiaryId ulik ->
            Just ( { model | showRenameUlikModal = Just { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name }, renameUlikInput = ulik.name }, Cmd.none )

        CloseRenameUlikModal ->
            Just ( { model | showRenameUlikModal = Nothing, renameUlikInput = "" }, Cmd.none )

        UpdateRenameUlikInput name ->
            Just ( { model | renameUlikInput = name }, Cmd.none )

        SubmitRenameUlik apiaryId ulikId ->
            if String.trim model.renameUlikInput /= "" then
                case model.authState of
                    LoggedIn user ->
                        Just ( { model | showRenameUlikModal = Nothing, renameUlikInput = "" }, jsUpdateUlikName { apiaryId = apiaryId, ulikId = ulikId, newName = String.trim model.renameUlikInput } )

                    _ ->
                        Just ( model, Cmd.none )
            else
                Just ( model, Cmd.none )

        OpenDeleteUlikModal apiaryId ulik ->
            Just ( { model | showDeleteUlikModal = Just { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name } }, Cmd.none )

        CloseDeleteUlikModal ->
            Just ( { model | showDeleteUlikModal = Nothing }, Cmd.none )

        SubmitDeleteUlik apiaryId ulikId ->
            case model.authState of
                LoggedIn _ ->
                    Just ( { model | showDeleteUlikModal = Nothing }, jsDeleteUlik { apiaryId = apiaryId, ulikId = ulikId } )

                _ ->
                    Just ( model, Cmd.none )

        OpenMoveUlikModal apiaryId ulik ->
            Just ( { model | showMoveUlikModal = Just { sourceApiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name }, moveUlikTargetApiaryId = "" }, Cmd.none )

        CloseMoveUlikModal ->
            Just ( { model | showMoveUlikModal = Nothing, moveUlikTargetApiaryId = "" }, Cmd.none )

        SelectMoveUlikTargetApiary apiaryId ->
            Just ( { model | moveUlikTargetApiaryId = apiaryId }, Cmd.none )

        SubmitMoveUlik apiaryId ulikId targetApiaryId ->
            case model.authState of
                LoggedIn _ ->
                    Just ( { model | showMoveUlikModal = Nothing, moveUlikTargetApiaryId = "" }, jsMoveUlik { sourceApiaryId = apiaryId, targetApiaryId = targetApiaryId, ulikId = ulikId } )

                _ ->
                    Just ( model, Cmd.none )

        SetUlikFilter filter ->
            Just ( { model | ulikFilter = filter }, Cmd.none )

        ToggleUlikActionRequiredOnly ->
            Just ( { model | ulikActionRequiredOnly = not model.ulikActionRequiredOnly }, Cmd.none )

        UpdateZapotrzebowanieLiczbaMatek input ->
            Just ( { model | zapotrzebowanieLiczbaMatek = input }, Cmd.none )

        SetZapotrzebowanieTryb tryb ->
            Just ( { model | zapotrzebowanieTryb = tryb }, Cmd.none )

        ToggleZapotrzebowanieGrupa ->
            Just ( { model | zapotrzebowanieGrupa = not model.zapotrzebowanieGrupa }, Cmd.none )

        ToggleZapotrzebowaniePunc ->
            Just ( { model | zapotrzebowaniePunc = not model.zapotrzebowaniePunc }, Cmd.none )

        ZapotrzebowanieSearch ->
            let
                liczbaMatek =
                    String.toInt model.zapotrzebowanieLiczbaMatek |> Maybe.withDefault 0

                tryb =
                    Z.searchModeFromString model.zapotrzebowanieTryb |> Maybe.withDefault Z.SzukajUlikiMateczniki

                input =
                    { liczbaMatek = liczbaMatek
                    , searchMode = tryb
                    , grupaPoTrutowiskach = model.zapotrzebowanieGrupa
                    , uwzglednijPunc = model.zapotrzebowaniePunc
                    }

                wynik =
                    Z.calculateDemand input model.uliki

                entries =
                    List.map
                        (\entry ->
                            { ulikId = entry.ulik.id
                            , ulikName = entry.ulik.name
                            , apiaryId = entry.ulik.apiaryId
                            , reason = entry.matchReason
                            , breedLine =
                                if entry.ulik.queen.breedLine /= "" then
                                    entry.ulik.queen.breedLine
                                else
                                    ""
                            }
                        )
                        (Z.flat wynik)
            in
            Just ( { model | zapotrzebowanieWynik = entries, zapotrzebowanieSearched = True, zapotrzebowanieBlad = Nothing, zapotrzebowanieExpanded = True }, Cmd.none )

        ToggleZapotrzebowanieSection ->
            Just ( { model | zapotrzebowanieExpanded = not model.zapotrzebowanieExpanded }, Cmd.none )

        _ ->
            Nothing


updateUlikField : UlikWeselny -> String -> String -> UlikWeselny
updateUlikField ulik field value =
    case field of
        "name" ->
            { ulik | name = value }

        "hiveType" ->
            { ulik | hiveType = value }

        "breedLine" ->
            let
                queen =
                    ulik.queen

                updatedQueen =
                    { queen | breedLine = value }
            in
            { ulik | queen = updatedQueen }

        "hatchDate" ->
            { ulik | expectedHatchDate = if value == "" then "" else value }

        "queenIntroducedAt" ->
            { ulik | queenIntroducedAt = if value == "" then Nothing else Just value }

        "state" ->
            { ulik | state = value }

        "opalitColor" ->
            let
                queen =
                    ulik.queen

                updatedQueen =
                    { queen | color = if value == "" then "Biały" else value }
            in
            { ulik | queen = updatedQueen }

        "opalitNumber" ->
            let
                queen =
                    ulik.queen

                updatedQueen =
                    { queen | number = value }
            in
            { ulik | queen = updatedQueen }

        "isOpalitkovana" ->
            let
                queen =
                    ulik.queen

                updatedQueen =
                    { queen | hasOpalit = value == "Tak" }
            in
            { ulik | queen = updatedQueen }

        _ ->
            ulik


stringToUlikState : String -> UlikState
stringToUlikState str =
    case str of
        "Bezmatek" -> Bezmatek
        "ZMatecznikiem" -> ZMatecznikiem
        "MatkaWygryziona" -> MatkaWygryziona
        "MatkaCzerwi" -> MatkaCzerwi
        "PustyUlik" -> PustyUlik
        "PotentiallyUnmated" -> PotentiallyUnmated
        "PotentiallyMatedLaying" -> PotentiallyMatedLaying
        _ -> Bezmatek


ulikStateToString : UlikState -> String
ulikStateToString state =
    case state of
        Bezmatek -> "Bezmatek"
        ZMatecznikiem -> "ZMatecznikiem"
        MatkaWygryziona -> "MatkaWygryziona"
        MatkaCzerwi -> "MatkaCzerwi"
        PustyUlik -> "PustyUlik"
        PotentiallyUnmated -> "PotentiallyUnmated"
        PotentiallyMatedLaying -> "PotentiallyMatedLaying"