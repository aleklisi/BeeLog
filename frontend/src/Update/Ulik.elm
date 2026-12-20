module Update.Ulik exposing (updateUlik)

import Analytics exposing (..)
import Hive.Snapshot exposing (..)
import I18n exposing (translationsFor)
import Json.Encode as Encode
import ModelSync exposing (..)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation)
import Ports exposing (..)
import Types.Core exposing (..)
import Update.Apiary exposing (initApiaryDraft)
import Types.Language exposing (..)
import Types.Helpers exposing (..)
import Types.TrutowskZapotrzebowanie
import Types.Ulik exposing (..)


isMirroredUlikField : String -> Bool
isMirroredUlikField field =
    field == "expectedHatchDate"
        || field == "expectedMatingDate"
        || field == "hasQueen"
        || field == "state"
        || String.startsWith "queen." field


resolveActiveChamberId : Model -> List Chamber -> Maybe String
resolveActiveChamberId model chambers =
    let
        requested =
            model.activeUlikChamber
                |> Maybe.withDefault (List.head chambers |> Maybe.map .id |> Maybe.withDefault "")
    in
    if List.any (\c -> c.id == requested) chambers then
        Just requested

    else
        List.head chambers |> Maybe.map .id


syncActiveChamber : Model -> UlikWeselny -> UlikWeselny
syncActiveChamber model u =
    let
        activeId =
            resolveActiveChamberId model u.chambers
                |> Maybe.withDefault ""
    in
    { u | chambers = List.map (\c -> if c.id == activeId then { c | state = u.state, queen = u.queen, expectedHatchDate = u.expectedHatchDate, expectedMatingDate = u.expectedMatingDate, history = u.history } else c) u.chambers }


updateUlik : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateUlik msg model =
    case msg of
        SetUlikFilter filter ->
            Just
                ( { model | ulikFilter = filter }, Cmd.none )

        ToggleUlikActionRequiredOnly ->
            Just
                ( { model | ulikActionRequiredOnly = not model.ulikActionRequiredOnly }, Cmd.none )

        SetUlikDetailTab tab ->
            Just ( { model | ulikDetailTab = tab }, Cmd.none )

        SetActiveUlikChamber maybeChamber ->
            Just ( { model | activeUlikChamber = maybeChamber }, Cmd.none )

        OpenNewUlikModal ->
            Just
                (let
                    defaultType =
                        case List.head model.ulikTypes of
                            Just ut ->
                                ut.name

                            Nothing ->
                                ""

                    defaultChambers =
                        case List.head model.ulikTypes of
                            Just ut ->
                                ut.chambers

                            Nothing ->
                                1
                in
                { model | showNewUlikModal = True, newUlikName = "", newUlikError = Nothing, newUlikHiveType = defaultType, newUlikTypeChambers = defaultChambers |> max 1 |> min 4 }, Cmd.none )

        CloseNewUlikModal ->
            Just
                ( { model | showNewUlikModal = False, newUlikError = Nothing }, Cmd.none )

        UpdateNewUlikName name ->
            Just
                ( { model | newUlikName = name, newUlikError = Nothing }, Cmd.none )

        UpdateNewUlikHiveType ht ->
            Just
                (let
                    chambers =
                        case List.head (List.filter (\ut -> ut.name == ht) model.ulikTypes) of
                            Just ut ->
                                ut.chambers

                            Nothing ->
                                1
                in
                { model | newUlikHiveType = ht, newUlikTypeChambers = chambers |> max 1 |> min 4 }, Cmd.none )

        UpdateNewUlikChambers n ->
            Just
                ( { model | newUlikTypeChambers = n |> max 1 |> min 4 }, Cmd.none )

        SubmitCreateUlik apiaryId ->
            Just
                (if String.isEmpty (String.trim model.newUlikName) then
                    ( { model | newUlikError = Just "Nazwa uliku jest wymagana" }, Cmd.none )

                else
                    ( { model | showNewUlikModal = False, newUlikError = Nothing }
                    , Cmd.batch
                        [ jsCreateUlik { apiaryId = apiaryId, name = model.newUlikName, hiveType = model.newUlikHiveType, chambers = List.map encodeChamber (defaultChambers (model.newUlikTypeChambers |> max 1 |> min 4)), chambersCount = model.newUlikTypeChambers |> max 1 |> min 4 }
                        , trackFeatureUsedCmd "mating_hives" "create_mating_hive"
                        ]
                    )
                )

        UpdateUlikField apiaryId ulikId field value ->
            Just
                (let
                    updatedUliki =
                        List.map
                            (\u ->
                                if u.id == ulikId then
                                    if field == "expectedHatchDate" then
                                        { u | expectedHatchDate = value, expectedMatingDate = addDaysToDateString model.hatchingToMatingDays value }

                                    else if field == "expectedMatingDate" then
                                        { u | expectedMatingDate = value }

                                    else if field == "name" then
                                        { u | name = value }

                                    else if field == "hiveType" then
                                        { u | hiveType = value }

                                    else if field == "chambersCount" then
                                        let
                                            newCount =
                                                String.toInt value
                                                    |> Maybe.withDefault 1
                                                    |> max 1
                                                    |> min 4

                                            oldChambers =
                                                u.chambers

                                            newChambers =
                                                List.indexedMap
                                                    (\i _ ->
                                                        if i < List.length oldChambers then
                                                            List.head (List.drop i oldChambers)
                                                                |> Maybe.withDefault (defaultChamber i)

                                                        else
                                                            defaultChamber i
                                                    )
                                                    (List.range 0 (newCount - 1))
                                        in
                                        syncActiveChamber model { u | chambersCount = newCount, chambers = newChambers }

                                    else if field == "hasQueen" then
                                        { u | hasQueen = String.toLower value == "true" }

                                    else if String.startsWith "queen." field then
                                        let
                                            q =
                                                u.queen

                                            qField =
                                                String.dropLeft 6 field

                                            newQ =
                                                if qField == "breedLine" then
                                                    { q | breedLine = value }

                                                else if qField == "hasOpalit" then
                                                    { q | hasOpalit = String.toLower value == "true" }

                                                else if qField == "color" then
                                                    { q | color = value }

                                                else if qField == "number" then
                                                    { q | number = value }

                                                else
                                                    q
                                        in
                                        { u | queen = newQ }

                                    else if field == "state" then
                                        { u | state = value }

                                    else
                                        u

                                else
                                    u
                            )
                            model.uliki

                    targetUlik =
                        List.head (List.filter (\u -> u.id == ulikId) updatedUliki)

                    syncedTarget =
                        Maybe.map (syncActiveChamber model) targetUlik

                    syncedUliki =
                        if isMirroredUlikField field then
                            List.map
                                (\u ->
                                    if u.id == ulikId then
                                        Maybe.withDefault u syncedTarget

                                    else
                                        u
                                )
                                updatedUliki

                        else
                            updatedUliki

                    activeAfterCount =
                        case targetUlik of
                            Just u -> resolveActiveChamberId model u.chambers |> Maybe.withDefault ""
                            Nothing -> ""

                    cmds =
                        if field == "chambersCount" then
                            case targetUlik of
                                Just u ->
                                    [ jsUpdateUlikFull
                                        { apiaryId = apiaryId
                                        , ulikId = ulikId
                                        , fields =
                                            Encode.object
                                                [ ( "chambersCount", Encode.int u.chambersCount )
                                                , ( "chambers", Encode.list encodeChamber u.chambers )
                                                ]
                                        }
                                    ]

                                Nothing ->
                                    []

                        else if isMirroredUlikField field then
                            case syncedTarget of
                                Just u ->
                                    [ jsUpdateUlikFull { apiaryId = apiaryId, ulikId = ulikId, fields = encodeUlikFields u } ]

                                Nothing ->
                                    []

                        else
                            [ jsUpdateUlik { apiaryId = apiaryId, ulikId = ulikId, field = field, value = value } ]

                    updatedModel =
                        { model
                            | uliki = syncedUliki
                            , apiaries = syncApiaryContents { model | uliki = syncedUliki }
                            , activeUlikChamber =
                                if field == "chambersCount" then
                                    if String.isEmpty activeAfterCount then
                                        model.activeUlikChamber
                                    else
                                        Just activeAfterCount
                                else
                                    model.activeUlikChamber
                            , performanceCacheKey = ""
                        }
                 in
                 let
                    ( evaluatedModel, autoCmd ) =
                        evaluateModelUliki updatedModel
                 in
                 ( refreshTodo evaluatedModel, Cmd.batch (trackFeatureUsedCmd "mating_hives" "update_queen_status" :: cmds ++ [ autoCmd ]) )
                )

        UpdateUlikQueenIntroducedAt apiaryId ulikId maybeDate ->
            Just
                (let
                    normalizedDate =
                        case maybeDate of
                            Just d ->
                                if String.trim d == "" then
                                    Nothing

                                else
                                    Just (String.trim d)

                            Nothing ->
                                Nothing

                    isFuture =
                        case normalizedDate of
                            Just d ->
                                model.currentDate /= "" && d > model.currentDate

                            Nothing ->
                                False
                 in
                 if isFuture then
                    ( { model
                        | ulikIntroDateError =
                            Just
                                (if model.language == EN then
                                    "Introduction date cannot be in the future"

                                 else
                                    "Data podłożenia nie może być w przyszłości"
                                )
                      }
                    , Cmd.none
                    )

                 else
                    let
                        timestamp =
                            if model.currentDate /= "" then
                                model.currentDate

                            else
                                "2026-11-03"

                        updateOne u =
                            if u.id == ulikId then
                                let
                                    desc =
                                        case normalizedDate of
                                            Just d ->
                                                "Ustawiono datę podłożenia matki: " ++ d

                                            Nothing ->
                                                "Wyczyszczono datę podłożenia matki"

                                    historyEntry =
                                        { timestamp = timestamp
                                        , prevState = u.state
                                        , state = u.state
                                        , description = desc
                                        , breedLine = u.queen.breedLine
                                        , expectedHatchDate = u.expectedHatchDate
                                        , expectedMatingDate = u.expectedMatingDate
                                        , hasOpalit = u.queen.hasOpalit
                                        , color = u.queen.color
                                        , number = u.queen.number
                                        }
                                in
                                { u
                                    | queenIntroducedAt = normalizedDate
                                    , history = List.take model.maxUlikHistoryLimit (historyEntry :: u.history)
                                }

                            else
                                u

                        updatedUliki =
                            List.map updateOne model.uliki
                                |> List.map (\u -> if u.id == ulikId then syncActiveChamber model u else u)

                        maybeUpdated =
                            List.head (List.filter (\u -> u.id == ulikId) updatedUliki)

                        cmds =
                            case maybeUpdated of
                                Just u ->
                                    [ jsUpdateUlikFull { apiaryId = apiaryId, ulikId = ulikId, fields = encodeUlikFields u }
                                    , trackFeatureUsedCmd "mating_hives" "update_queen_status"
                                    ]

                                Nothing ->
                                    []
                    in
                    ( refreshTodo { model | uliki = updatedUliki, apiaries = syncApiaryContents { model | uliki = updatedUliki }, performanceCacheKey = "", ulikIntroDateError = Nothing }, Cmd.batch cmds )
                )

        OpenUlikModal apiaryId ulikId modalType ->
            Just
                ( { model
                    | activeUlikModal = Just { apiaryId = apiaryId, ulikId = ulikId, modalType = modalType }
                    , modalBreedLine = Maybe.withDefault "" (List.head model.breedLines)
                    , modalHatchDate =
                        if model.currentDate /= "" then
                            model.currentDate

                        else
                            "2026-11-03"
                    , modalIntroducedDate =
                        if model.currentDate /= "" then
                            model.currentDate

                        else
                            "2026-11-03"
                    , modalIsOpalitkovana = "Nie"
                    , modalOpalitColor = "Biały"
                    , modalOpalitNumber = ""
                  }
                , Cmd.none
                )

        CloseUlikModal ->
            Just
                ( { model | activeUlikModal = Nothing }, Cmd.none )

        UpdateModalBreedLine val ->
            Just
                ( { model | modalBreedLine = val }, Cmd.none )

        UpdateModalHatchDate val ->
            Just
                ( { model | modalHatchDate = val }, Cmd.none )

        UpdateModalIntroducedDate val ->
            Just
                ( { model | modalIntroducedDate = val }, Cmd.none )

        UpdateModalIsOpalitkovana val ->
            Just
                ( { model | modalIsOpalitkovana = val }, Cmd.none )

        UpdateModalOpalitColor val ->
            Just
                ( { model | modalOpalitColor = val }, Cmd.none )

        UpdateModalOpalitNumber val ->
            Just
                ( { model | modalOpalitNumber = val }, Cmd.none )

        UpdateZapotrzebowanieLiczbaMatek val ->
            Just
                ( { model | zapotrzebowanieLiczbaMatek = val, zapotrzebowanieBlad = Nothing }, Cmd.none )

        SetZapotrzebowanieTryb val ->
            Just
                ( { model
                    | zapotrzebowanieTryb = val
                    , zapotrzebowaniePunc = model.zapotrzebowaniePunc && val == "szukajMatkiCzerwi"
                    , zapotrzebowanieBlad = Nothing
                  }
                , Cmd.none
                )

        ToggleZapotrzebowanieGrupa ->
            Just
                ( { model | zapotrzebowanieGrupa = not model.zapotrzebowanieGrupa, zapotrzebowanieBlad = Nothing }, Cmd.none )

        ToggleZapotrzebowaniePunc ->
            Just
                ( { model | zapotrzebowaniePunc = not model.zapotrzebowaniePunc, zapotrzebowanieBlad = Nothing }, Cmd.none )

        ZapotrzebowanieSearch ->
            Just
                (let
                    t =
                        translationsFor model.language

                    liczbaMatek =
                        String.trim model.zapotrzebowanieLiczbaMatek

                    grupa =
                        model.zapotrzebowanieGrupa

                    punc =
                        model.zapotrzebowaniePunc
                 in
                 case ( String.toInt liczbaMatek, Types.TrutowskZapotrzebowanie.searchModeFromString model.zapotrzebowanieTryb ) of
                    ( Nothing, _ ) ->
                        ( { model | zapotrzebowanieBlad = Just (t.matingApiary.localize "Liczba matek jest wymagana"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }, Cmd.none )

                    ( Just n, _ ) ->
                        if n <= 0 then
                            ( { model | zapotrzebowanieBlad = Just (t.matingApiary.localize "Podaj liczbę większą od zera"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }, Cmd.none )

                        else
                            case Types.TrutowskZapotrzebowanie.searchModeFromString model.zapotrzebowanieTryb of
                                Nothing ->
                                    ( { model | zapotrzebowanieBlad = Just (t.matingApiary.localize "Wybierz tryb wyszukiwania"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }, Cmd.none )

                                Just searchMode ->
                                    let
                                        input =
                                            { liczbaMatek = n
                                            , searchMode = searchMode
                                            , grupaPoTrutowiskach = grupa
                                            , uwzglednijPunc = punc && searchMode == Types.TrutowskZapotrzebowanie.SzukajMatkiCzerwi
                                            }

                                        allTrutowiskoUliki =
                                            model.apiaries
                                                |> List.filter (\a -> a.apiaryType == "trutowisko")
                                                |> List.concatMap
                                                    (\a ->
                                                        List.map
                                                            (\u ->
                                                                if u.apiaryId == "" then
                                                                    { u | apiaryId = a.id }

                                                                else
                                                                    u
                                                            )
                                                            a.uliki
                                                    )

                                        result =
                                            Types.TrutowskZapotrzebowanie.calculateDemand input allTrutowiskoUliki

                                        entries =
                                            List.map
                                                (\entry ->
                                                    { ulikId = entry.ulik.id
                                                    , ulikName = entry.ulik.name
                                                    , apiaryId = entry.ulik.apiaryId
                                                    , reason = entry.matchReason
                                                    , breedLine =
                                                        if entry.ulik.hasQueen then
                                                            String.trim entry.ulik.queen.breedLine

                                                        else
                                                            ""
                                                    }
                                                )
                                                (Types.TrutowskZapotrzebowanie.flat result)
                                    in
                                    ( { model | zapotrzebowanieWynik = entries, zapotrzebowanieBlad = Nothing, zapotrzebowanieSearched = True }, Cmd.none )
                )

        SetTrutowskActiveTab tab ->
            Just
                ( { model | trutowskActiveTab = tab }, Cmd.none )

        ToggleMatingSubView subView ->
            Just
                (let
                    apiaryId =
                        case model.viewState of
                            UlikListView info ->
                                info.apiaryId

                            _ ->
                                ""

                    draftMatches =
                        Maybe.map .id model.showEditApiaryModal == Just apiaryId
                 in
                 case subView of
                    MatingSubViewSettings ->
                        case List.head (List.filter (\a -> a.id == apiaryId) model.apiaries) of
                            Just apiary ->
                                if draftMatches then
                                    ( { model | matingApiarySubView = subView }, Cmd.none )

                                else
                                    ( initApiaryDraft apiary { model | matingApiarySubView = subView }, Cmd.none )

                            Nothing ->
                                ( model, Cmd.none )

                    MatingSubViewUliki ->
                        ( (if draftMatches then
                            { model | matingApiarySubView = subView }

                           else
                            { model | matingApiarySubView = subView, showEditApiaryModal = Nothing }
                          )
                        , Cmd.none
                        )
                )

        SubmitUlikModal apiaryId ulikId modalType ->
            Just
                (let
                    maybeUlik =
                        List.head (List.filter (\u -> u.id == ulikId) model.uliki)
                 in
                 case maybeUlik of
                    Just u ->
                        let
                            timestamp =
                                if model.currentDate /= "" then
                                    model.currentDate

                                else
                                    "2026-11-03"

                            transition =
                                case modalType of
                                    ModalPoddajMatecznik ->
                                        { stateStr = "z_matecznikiem", desc = "Poddano matecznik", hasQueen = True, queen = { breedLine = model.modalBreedLine, hasOpalit = False, color = "", number = "" }, expectedHatchDate = model.modalHatchDate, expectedMatingDate = addDaysToDateString model.hatchingToMatingDays model.modalHatchDate }

                                    ModalPoddajMatkeNieunasiennioną ->
                                        let
                                            hasOpalit =
                                                model.modalIsOpalitkovana == "Tak"
                                        in
                                        { stateStr = "matka_wygryziona"
                                        , desc = "Poddano matkę nieunasiennioną"
                                        , hasQueen = True
                                        , queen =
                                            { breedLine = model.modalBreedLine
                                            , hasOpalit = hasOpalit
                                            , color =
                                                if hasOpalit then
                                                    model.modalOpalitColor

                                                else
                                                    ""
                                            , number =
                                                if hasOpalit then
                                                    model.modalOpalitNumber

                                                else
                                                    ""
                                            }
                                        , expectedHatchDate = model.modalHatchDate
                                        , expectedMatingDate = addDaysToDateString model.hatchingToMatingDays model.modalHatchDate
                                        }

                                    ModalZaopalitkuj ->
                                        { stateStr = u.state, desc = "Zaopalitkowano matkę", hasQueen = True, queen = { breedLine = u.queen.breedLine, hasOpalit = True, color = model.modalOpalitColor, number = model.modalOpalitNumber }, expectedHatchDate = u.expectedHatchDate, expectedMatingDate = u.expectedMatingDate }

                            historyEntry =
                                { timestamp = timestamp
                                , prevState = u.state
                                , state = transition.stateStr
                                , description = transition.desc
                                , breedLine = transition.queen.breedLine
                                , expectedHatchDate = transition.expectedHatchDate
                                , expectedMatingDate = transition.expectedMatingDate
                                , hasOpalit = transition.queen.hasOpalit
                                , color = transition.queen.color
                                , number = transition.queen.number
                                }

                            updatedUlik =
                                { u
                                    | state = transition.stateStr
                                    , hasQueen = transition.hasQueen
                                    , queen = transition.queen
                                    , expectedHatchDate = transition.expectedHatchDate
                                    , expectedMatingDate = transition.expectedMatingDate
                                    , queenIntroducedAt =
                                        if modalType == ModalPoddajMatecznik then
                                            if String.trim model.modalIntroducedDate == "" then
                                                Nothing

                                            else
                                                Just (String.trim model.modalIntroducedDate)

                                        else
                                            u.queenIntroducedAt
                                    , history = List.take model.maxUlikHistoryLimit (historyEntry :: u.history)
                                }

                            updatedUlikWithChamber =
                                syncActiveChamber model updatedUlik

                            updatedUliki =
                                List.map
                                    (\x ->
                                        if x.id == ulikId then
                                            updatedUlikWithChamber

                                        else
                                            x
                                    )
                                    model.uliki
                        in
                        ( refreshTodo { model | uliki = updatedUliki, apiaries = applyUlikStateDelta apiaryId u.state updatedUlikWithChamber.state (syncApiaryContents { model | uliki = updatedUliki }), performanceCacheKey = "", activeUlikModal = Nothing }
                        , Cmd.batch
                            [ jsUpdateUlikFull { apiaryId = apiaryId, ulikId = ulikId, fields = encodeUlikFields updatedUlikWithChamber }
                            , trackFeatureUsedCmd "mating_hives" "update_queen_status"
                            ]
                        )

                    Nothing ->
                        ( { model | activeUlikModal = Nothing }, Cmd.none )
                )

        TransitionUlikState apiaryId ulikId newState ->
            Just
                (let
                    maybeUlik =
                        List.head (List.filter (\u -> u.id == ulikId) model.uliki)
                 in
                 case maybeUlik of
                    Just u ->
                        let
                            timestamp =
                                if model.currentDate /= "" then
                                    model.currentDate

                                else
                                    "2026-11-03"

                            ( updatedUlik, _ ) =
                                applyUlikTransition timestamp model.maxUlikHistoryLimit newState u

                            updatedUlikWithChamber =
                                syncActiveChamber model updatedUlik

                            updatedUliki =
                                List.map
                                    (\x ->
                                        if x.id == ulikId then
                                            updatedUlikWithChamber

                                        else
                                            x
                                    )
                                    model.uliki
                        in
                        ( refreshTodo { model | uliki = updatedUliki, apiaries = applyUlikStateDelta apiaryId u.state updatedUlikWithChamber.state (syncApiaryContents { model | uliki = updatedUliki }), performanceCacheKey = "" }
                        , Cmd.batch
                            [ jsUpdateUlikFull { apiaryId = apiaryId, ulikId = ulikId, fields = encodeUlikFields updatedUlikWithChamber }
                            , trackFeatureUsedCmd "mating_hives" "update_queen_status"
                            ]
                        )

                    Nothing ->
                        ( model, Cmd.none )
                )

        OpenRenameUlikModal apiaryId ulik ->
            Just
                ( { model | showRenameUlikModal = Just { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name }, renameUlikInput = ulik.name }, Cmd.none )

        CloseRenameUlikModal ->
            Just
                ( { model | showRenameUlikModal = Nothing, renameUlikInput = "" }, Cmd.none )

        UpdateRenameUlikInput val ->
            Just
                ( { model | renameUlikInput = val }, Cmd.none )

        SubmitRenameUlik apiaryId ulikId ->
            Just
                ( { model | showRenameUlikModal = Nothing, renameUlikInput = "" }
                , jsUpdateUlikName { apiaryId = apiaryId, ulikId = ulikId, newName = model.renameUlikInput }
                )

        OpenDeleteUlikModal apiaryId ulik ->
            Just
                ( { model | showDeleteUlikModal = Just { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name } }, Cmd.none )

        CloseDeleteUlikModal ->
            Just
                ( { model | showDeleteUlikModal = Nothing }, Cmd.none )

        SubmitDeleteUlik apiaryId ulikId ->
            Just
                ( { model | showDeleteUlikModal = Nothing }
                , jsDeleteUlik { apiaryId = apiaryId, ulikId = ulikId }
                )

        OpenMoveUlikModal sourceApiaryId ulik ->
            Just
                (let
                    otherTrutowiska =
                        List.filter (\a -> a.apiaryType == "trutowisko" && a.id /= sourceApiaryId) model.apiaries

                    firstId =
                        case otherTrutowiska of
                            a :: _ ->
                                a.id

                            [] ->
                                ""
                 in
                 ( { model | showMoveUlikModal = Just { sourceApiaryId = sourceApiaryId, ulikId = ulik.id, ulikName = ulik.name }, moveUlikTargetApiaryId = firstId }, Cmd.none )
                )

        CloseMoveUlikModal ->
            Just
                ( { model | showMoveUlikModal = Nothing, moveUlikTargetApiaryId = "" }, Cmd.none )

        SelectMoveUlikTargetApiary targetId ->
            Just
                ( { model | moveUlikTargetApiaryId = targetId }, Cmd.none )

        SubmitMoveUlik sourceApiaryId ulikId targetApiaryId ->
            Just
                (if targetApiaryId == "" then
                    ( model, Cmd.none )

                 else
                    let
                        apiaryName =
                            case List.head (List.filter (\a -> a.id == sourceApiaryId) model.apiaries) of
                                Just a ->
                                    a.name

                                Nothing ->
                                    "Trutowisko"

                        ( updatedModel, navCmd ) =
                            applyNavigation ReplaceCurrent (UlikListView { apiaryId = sourceApiaryId, apiaryName = apiaryName }) { model | showMoveUlikModal = Nothing, moveUlikTargetApiaryId = "" }
                    in
                    ( updatedModel
                    , Cmd.batch
                        [ navCmd
                        , jsMoveUlik { sourceApiaryId = sourceApiaryId, targetApiaryId = targetApiaryId, ulikId = ulikId }
                        ]
                    )
                )

        _ ->
            Nothing
