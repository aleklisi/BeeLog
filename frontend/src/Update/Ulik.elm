module Update.Ulik exposing (updateUlik)

import ModelUpdate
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
            model.ulikDetail.activeUlikChamber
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


mirrorChamberToUlik : String -> UlikWeselny -> UlikWeselny
mirrorChamberToUlik chamberId u =
    case List.filter (\c -> c.id == chamberId) u.chambers of
        c :: _ ->
            { u
                | state = c.state
                , queen = c.queen
                , expectedHatchDate = c.expectedHatchDate
                , expectedMatingDate = c.expectedMatingDate
                , history = c.history
            }

        [] ->
            u


mirrorChamberInOpenUlik : Model -> Maybe String -> List UlikWeselny -> List UlikWeselny
mirrorChamberInOpenUlik model maybeChamber uliki =
    case ( maybeChamber, model.shell.viewState ) of
        ( Just chamberId, UlikDetailView { apiaryId, ulikId } ) ->
            List.map
                (\u ->
                    if u.id == ulikId && u.apiaryId == apiaryId then
                        mirrorChamberToUlik chamberId u

                    else
                        u
                )
                uliki

        _ ->
            uliki


updateUlik : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateUlik msg model =
    case msg of
        SetUlikFilter filter ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate665 -> { sliceUlikListUpdate665 | ulikFilter = filter }) (model)), Cmd.none )

        ToggleUlikActionRequiredOnly ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate664 -> { sliceUlikListUpdate664 | ulikActionRequiredOnly = not model.ulikList.ulikActionRequiredOnly }) (model)), Cmd.none )

        SetUlikDetailTab tab ->
            Just ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate484 -> { sliceUlikDetailUpdate484 | ulikDetailTab = tab }) (model)), Cmd.none )

        SetActiveUlikChamber maybeChamber ->
            Just
                (let
                    withDetail =
                        ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate483 -> { sliceUlikDetailUpdate483 | activeUlikChamber = maybeChamber }) model

                    updatedUliki =
                        mirrorChamberInOpenUlik model maybeChamber model.data.uliki

                    withData =
                        ModelUpdate.updateData (\sliceDataUpdate3 -> { sliceDataUpdate3 | uliki = updatedUliki, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate2 -> { sliceDataUpdate2 | uliki = updatedUliki }) withDetail) }) withDetail
                 in
                 ( withData, Cmd.none )
                )

        OpenNewUlikModal ->
            Just
                (let
                    defaultType =
                        case List.head model.config.ulikTypes of
                            Just ut ->
                                ut.name

                            Nothing ->
                                ""

                    defaultChambers =
                        case List.head model.config.ulikTypes of
                            Just ut ->
                                ut.chambers

                            Nothing ->
                                1
                in
                (ModelUpdate.updateUlikList (\sliceUlikListUpdate658 -> { sliceUlikListUpdate658 | showNewUlikModal = True, newUlikName = "", newUlikError = Nothing, newUlikHiveType = defaultType, newUlikTypeChambers = defaultChambers |> max 1 |> min 4 }) (model)), Cmd.none )

        CloseNewUlikModal ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate655 -> { sliceUlikListUpdate655 | showNewUlikModal = False, newUlikError = Nothing }) (model)), Cmd.none )

        UpdateNewUlikName name ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate651 -> { sliceUlikListUpdate651 | newUlikName = name, newUlikError = Nothing }) (model)), Cmd.none )

        UpdateNewUlikHiveType ht ->
            Just
                (let
                    chambers =
                        case List.head (List.filter (\ut -> ut.name == ht) model.config.ulikTypes) of
                            Just ut ->
                                ut.chambers

                            Nothing ->
                                1
                in
                (ModelUpdate.updateUlikList (\sliceUlikListUpdate646 -> { sliceUlikListUpdate646 | newUlikHiveType = ht, newUlikTypeChambers = chambers |> max 1 |> min 4 }) (model)), Cmd.none )

        UpdateNewUlikChambers n ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate640 -> { sliceUlikListUpdate640 | newUlikTypeChambers = n |> max 1 |> min 4 }) (model)), Cmd.none )

        SubmitCreateUlik apiaryId ->
            Just
                (if String.isEmpty (String.trim model.ulikList.newUlikName) then
                    ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate633 -> { sliceUlikListUpdate633 | newUlikError = Just "Nazwa uliku jest wymagana" }) (model)), Cmd.none )

                else
                    ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate625 -> { sliceUlikListUpdate625 | showNewUlikModal = False, newUlikError = Nothing }) (model))
                    , Cmd.batch
                        [ jsCreateUlik { apiaryId = apiaryId, name = model.ulikList.newUlikName, hiveType = model.ulikList.newUlikHiveType, chambers = List.map encodeChamber (defaultChambers (model.ulikList.newUlikTypeChambers |> max 1 |> min 4)), chambersCount = model.ulikList.newUlikTypeChambers |> max 1 |> min 4 }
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
                                        { u | expectedHatchDate = value, expectedMatingDate = addDaysToDateString model.config.hatchingToMatingDays value }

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
                            model.data.uliki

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
                        (ModelUpdate.updateData (\sliceDataUpdate122 -> { sliceDataUpdate122 | uliki = syncedUliki, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate121 -> { sliceDataUpdate121 | uliki = syncedUliki }) (model)) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate144 -> { slicePerformanceUpdate144 | performanceCacheKey = "" }) (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate467 -> { sliceUlikDetailUpdate467 | activeUlikChamber = if field == "chambersCount" then
                                    if String.isEmpty activeAfterCount then
                                        model.ulikDetail.activeUlikChamber
                                    else
                                        Just activeAfterCount
                                else
                                    model.ulikDetail.activeUlikChamber }) (model)))))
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
                                model.shell.currentDate /= "" && d > model.shell.currentDate

                            Nothing ->
                                False
                 in
                 if isFuture then
                    ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate464 -> { sliceUlikDetailUpdate464 | ulikIntroDateError = Just
                                (if model.shell.language == EN then
                                    "Introduction date cannot be in the future"

                                 else
                                    "Data podłożenia nie może być w przyszłości"
                                ) }) (model))
                    , Cmd.none
                    )

                 else
                    let
                        timestamp =
                            if model.shell.currentDate /= "" then
                                model.shell.currentDate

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
                                    , history = List.take model.config.maxUlikHistoryLimit (historyEntry :: u.history)
                                }

                            else
                                u

                        updatedUliki =
                            List.map updateOne model.data.uliki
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
                    ( refreshTodo (ModelUpdate.updateData (\sliceDataUpdate120 -> { sliceDataUpdate120 | uliki = updatedUliki, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate118 -> { sliceDataUpdate118 | uliki = updatedUliki }) (model)) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate142 -> { slicePerformanceUpdate142 | performanceCacheKey = "" }) (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate460 -> { sliceUlikDetailUpdate460 | ulikIntroDateError = Nothing }) (model))))), Cmd.batch cmds )
                )

        OpenUlikModal apiaryId ulikId modalType ->
            Just
                ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate455 -> { sliceUlikDetailUpdate455 | activeUlikModal = Just { apiaryId = apiaryId, ulikId = ulikId, modalType = modalType }, modalBreedLine = Maybe.withDefault "" (List.head model.config.breedLines), modalHatchDate = if model.shell.currentDate /= "" then
                            model.shell.currentDate

                        else
                            "2026-11-03", modalIntroducedDate = if model.shell.currentDate /= "" then
                            model.shell.currentDate

                        else
                            "2026-11-03", modalIsOpalitkovana = "Nie", modalOpalitColor = "Biały", modalOpalitNumber = "" }) (model))
                , Cmd.none
                )

        CloseUlikModal ->
            Just
                ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate449 -> { sliceUlikDetailUpdate449 | activeUlikModal = Nothing }) (model)), Cmd.none )

        UpdateModalBreedLine val ->
            Just
                ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate442 -> { sliceUlikDetailUpdate442 | modalBreedLine = val }) (model)), Cmd.none )

        UpdateModalHatchDate val ->
            Just
                ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate434 -> { sliceUlikDetailUpdate434 | modalHatchDate = val }) (model)), Cmd.none )

        UpdateModalIntroducedDate val ->
            Just
                ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate425 -> { sliceUlikDetailUpdate425 | modalIntroducedDate = val }) (model)), Cmd.none )

        UpdateModalIsOpalitkovana val ->
            Just
                ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate415 -> { sliceUlikDetailUpdate415 | modalIsOpalitkovana = val }) (model)), Cmd.none )

        UpdateModalOpalitColor val ->
            Just
                ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate404 -> { sliceUlikDetailUpdate404 | modalOpalitColor = val }) (model)), Cmd.none )

        UpdateModalOpalitNumber val ->
            Just
                ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate392 -> { sliceUlikDetailUpdate392 | modalOpalitNumber = val }) (model)), Cmd.none )

        UpdateZapotrzebowanieLiczbaMatek val ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate517 -> { sliceUlikListUpdate517 | zapotrzebowanieLiczbaMatek = val, zapotrzebowanieBlad = Nothing }) (model)), Cmd.none )

        SetZapotrzebowanieTryb val ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate507 -> { sliceUlikListUpdate507 | zapotrzebowanieTryb = val, zapotrzebowaniePunc = model.ulikList.zapotrzebowaniePunc && val == "szukajMatkiCzerwi", zapotrzebowanieBlad = Nothing }) (model))
                , Cmd.none
                )

        ToggleZapotrzebowanieGrupa ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate496 -> { sliceUlikListUpdate496 | zapotrzebowanieGrupa = not model.ulikList.zapotrzebowanieGrupa, zapotrzebowanieBlad = Nothing }) (model)), Cmd.none )

        ToggleZapotrzebowaniePunc ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate484 -> { sliceUlikListUpdate484 | zapotrzebowaniePunc = not model.ulikList.zapotrzebowaniePunc, zapotrzebowanieBlad = Nothing }) (model)), Cmd.none )

        ZapotrzebowanieSearch ->
            Just
                (let
                    t =
                        translationsFor model.shell.language

                    liczbaMatek =
                        String.trim model.ulikList.zapotrzebowanieLiczbaMatek

                    grupa =
                        model.ulikList.zapotrzebowanieGrupa

                    punc =
                        model.ulikList.zapotrzebowaniePunc
                 in
                 case ( String.toInt liczbaMatek, Types.TrutowskZapotrzebowanie.searchModeFromString model.ulikList.zapotrzebowanieTryb ) of
                    ( Nothing, _ ) ->
                        ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate471 -> { sliceUlikListUpdate471 | zapotrzebowanieBlad = Just (t.matingApiary.localize "Liczba matek jest wymagana"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }) (model)), Cmd.none )

                    ( Just n, _ ) ->
                        if n <= 0 then
                            ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate457 -> { sliceUlikListUpdate457 | zapotrzebowanieBlad = Just (t.matingApiary.localize "Podaj liczbę większą od zera"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }) (model)), Cmd.none )

                        else
                            case Types.TrutowskZapotrzebowanie.searchModeFromString model.ulikList.zapotrzebowanieTryb of
                                Nothing ->
                                    ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate442 -> { sliceUlikListUpdate442 | zapotrzebowanieBlad = Just (t.matingApiary.localize "Wybierz tryb wyszukiwania"), zapotrzebowanieWynik = [], zapotrzebowanieSearched = False }) (model)), Cmd.none )

                                Just searchMode ->
                                    let
                                        input =
                                            { liczbaMatek = n
                                            , searchMode = searchMode
                                            , grupaPoTrutowiskach = grupa
                                            , uwzglednijPunc = punc && searchMode == Types.TrutowskZapotrzebowanie.SzukajMatkiCzerwi
                                            }

                                        allTrutowiskoUliki =
                                            model.data.apiaries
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
                                    ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate426 -> { sliceUlikListUpdate426 | zapotrzebowanieWynik = entries, zapotrzebowanieBlad = Nothing, zapotrzebowanieSearched = True }) (model)), Cmd.none )
                )

        SetTrutowskActiveTab tab ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate409 -> { sliceUlikListUpdate409 | trutowskActiveTab = tab }) (model)), Cmd.none )

        ToggleMatingSubView subView ->
            Just
                (let
                    apiaryId =
                        case model.shell.viewState of
                            UlikListView info ->
                                info.apiaryId

                            _ ->
                                ""

                    draftMatches =
                        Maybe.map .id model.apiaryList.showEditApiaryModal == Just apiaryId
                 in
                 case subView of
                    MatingSubViewSettings ->
                        case List.head (List.filter (\a -> a.id == apiaryId) model.data.apiaries) of
                            Just apiary ->
                                if draftMatches then
                                    ( (ModelUpdate.updateMatingApiary (\sliceMatingApiaryUpdate72 -> { sliceMatingApiaryUpdate72 | matingApiarySubView = subView }) (model)), Cmd.none )

                                else
                                    ( initApiaryDraft apiary (ModelUpdate.updateMatingApiary (\sliceMatingApiaryUpdate71 -> { sliceMatingApiaryUpdate71 | matingApiarySubView = subView }) (model)), Cmd.none )

                            Nothing ->
                                ( model, Cmd.none )

                    MatingSubViewUliki ->
                        ( (if draftMatches then
                            (ModelUpdate.updateMatingApiary (\sliceMatingApiaryUpdate69 -> { sliceMatingApiaryUpdate69 | matingApiarySubView = subView }) (model))

                           else
                            (ModelUpdate.updateMatingApiary (\sliceMatingApiaryUpdate66 -> { sliceMatingApiaryUpdate66 | matingApiarySubView = subView }) (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate409 -> { sliceApiaryListUpdate409 | showEditApiaryModal = Nothing }) (model)))
                          )
                        , Cmd.none
                        )
                )

        SubmitUlikModal apiaryId ulikId modalType ->
            Just
                (let
                    maybeUlik =
                        List.head (List.filter (\u -> u.id == ulikId) model.data.uliki)
                 in
                 case maybeUlik of
                    Just u ->
                        let
                            timestamp =
                                if model.shell.currentDate /= "" then
                                    model.shell.currentDate

                                else
                                    "2026-11-03"

                            transition =
                                case modalType of
                                    ModalPoddajMatecznik ->
                                        { stateStr = "z_matecznikiem", desc = "Poddano matecznik", hasQueen = True, queen = { breedLine = model.ulikDetail.modalBreedLine, hasOpalit = False, color = "", number = "" }, expectedHatchDate = model.ulikDetail.modalHatchDate, expectedMatingDate = addDaysToDateString model.config.hatchingToMatingDays model.ulikDetail.modalHatchDate }

                                    ModalPoddajMatkeNieunasiennioną ->
                                        let
                                            hasOpalit =
                                                model.ulikDetail.modalIsOpalitkovana == "Tak"
                                        in
                                        { stateStr = "matka_wygryziona"
                                        , desc = "Poddano matkę nieunasiennioną"
                                        , hasQueen = True
                                        , queen =
                                            { breedLine = model.ulikDetail.modalBreedLine
                                            , hasOpalit = hasOpalit
                                            , color =
                                                if hasOpalit then
                                                    model.ulikDetail.modalOpalitColor

                                                else
                                                    ""
                                            , number =
                                                if hasOpalit then
                                                    model.ulikDetail.modalOpalitNumber

                                                else
                                                    ""
                                            }
                                        , expectedHatchDate = model.ulikDetail.modalHatchDate
                                        , expectedMatingDate = addDaysToDateString model.config.hatchingToMatingDays model.ulikDetail.modalHatchDate
                                        }

                                    ModalZaopalitkuj ->
                                        { stateStr = u.state, desc = "Zaopalitkowano matkę", hasQueen = True, queen = { breedLine = u.queen.breedLine, hasOpalit = True, color = model.ulikDetail.modalOpalitColor, number = model.ulikDetail.modalOpalitNumber }, expectedHatchDate = u.expectedHatchDate, expectedMatingDate = u.expectedMatingDate }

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
                                            if String.trim model.ulikDetail.modalIntroducedDate == "" then
                                                Nothing

                                            else
                                                Just (String.trim model.ulikDetail.modalIntroducedDate)

                                        else
                                            u.queenIntroducedAt
                                    , history = List.take model.config.maxUlikHistoryLimit (historyEntry :: u.history)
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
                                    model.data.uliki
                        in
                        ( refreshTodo (ModelUpdate.updateData (\sliceDataUpdate116 -> { sliceDataUpdate116 | uliki = updatedUliki, apiaries = applyUlikStateDelta apiaryId u.state updatedUlikWithChamber.state (syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate113 -> { sliceDataUpdate113 | uliki = updatedUliki }) (model))) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate98 -> { slicePerformanceUpdate98 | performanceCacheKey = "" }) (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate210 -> { sliceUlikDetailUpdate210 | activeUlikModal = Nothing }) (model)))))
                        , Cmd.batch
                            [ jsUpdateUlikFull { apiaryId = apiaryId, ulikId = ulikId, fields = encodeUlikFields updatedUlikWithChamber }
                            , trackFeatureUsedCmd "mating_hives" "update_queen_status"
                            ]
                        )

                    Nothing ->
                        ( (ModelUpdate.updateUlikDetail (\sliceUlikDetailUpdate196 -> { sliceUlikDetailUpdate196 | activeUlikModal = Nothing }) (model)), Cmd.none )
                )

        TransitionUlikState apiaryId ulikId newState ->
            Just
                (let
                    maybeUlik =
                        List.head (List.filter (\u -> u.id == ulikId) model.data.uliki)
                 in
                 case maybeUlik of
                    Just u ->
                        let
                            timestamp =
                                if model.shell.currentDate /= "" then
                                    model.shell.currentDate

                                else
                                    "2026-11-03"

                            ( updatedUlik, _ ) =
                                applyUlikTransition timestamp model.config.maxUlikHistoryLimit newState u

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
                                    model.data.uliki
                        in
                        ( refreshTodo (ModelUpdate.updateData (\sliceDataUpdate110 -> { sliceDataUpdate110 | uliki = updatedUliki, apiaries = applyUlikStateDelta apiaryId u.state updatedUlikWithChamber.state (syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate106 -> { sliceDataUpdate106 | uliki = updatedUliki }) (model))) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate92 -> { slicePerformanceUpdate92 | performanceCacheKey = "" }) (model))))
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
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate265 -> { sliceUlikListUpdate265 | showRenameUlikModal = Just { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name }, renameUlikInput = ulik.name }) (model)), Cmd.none )

        CloseRenameUlikModal ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate246 -> { sliceUlikListUpdate246 | showRenameUlikModal = Nothing, renameUlikInput = "" }) (model)), Cmd.none )

        UpdateRenameUlikInput val ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate226 -> { sliceUlikListUpdate226 | renameUlikInput = val }) (model)), Cmd.none )

        SubmitRenameUlik apiaryId ulikId ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate205 -> { sliceUlikListUpdate205 | showRenameUlikModal = Nothing, renameUlikInput = "" }) (model))
                , jsUpdateUlikName { apiaryId = apiaryId, ulikId = ulikId, newName = model.ulikList.renameUlikInput }
                )

        OpenDeleteUlikModal apiaryId ulik ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate183 -> { sliceUlikListUpdate183 | showDeleteUlikModal = Just { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name } }) (model)), Cmd.none )

        CloseDeleteUlikModal ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate160 -> { sliceUlikListUpdate160 | showDeleteUlikModal = Nothing }) (model)), Cmd.none )

        SubmitDeleteUlik apiaryId ulikId ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate136 -> { sliceUlikListUpdate136 | showDeleteUlikModal = Nothing }) (model))
                , jsDeleteUlik { apiaryId = apiaryId, ulikId = ulikId }
                )

        OpenMoveUlikModal sourceApiaryId ulik ->
            Just
                (let
                    otherTrutowiska =
                        List.filter (\a -> a.apiaryType == "trutowisko" && a.id /= sourceApiaryId) model.data.apiaries

                    firstId =
                        case otherTrutowiska of
                            a :: _ ->
                                a.id

                            [] ->
                                ""
                 in
                 ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate111 -> { sliceUlikListUpdate111 | showMoveUlikModal = Just { sourceApiaryId = sourceApiaryId, ulikId = ulik.id, ulikName = ulik.name }, moveUlikTargetApiaryId = firstId }) (model)), Cmd.none )
                )

        CloseMoveUlikModal ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate85 -> { sliceUlikListUpdate85 | showMoveUlikModal = Nothing, moveUlikTargetApiaryId = "" }) (model)), Cmd.none )

        SelectMoveUlikTargetApiary targetId ->
            Just
                ( (ModelUpdate.updateUlikList (\sliceUlikListUpdate58 -> { sliceUlikListUpdate58 | moveUlikTargetApiaryId = targetId }) (model)), Cmd.none )

        SubmitMoveUlik sourceApiaryId ulikId targetApiaryId ->
            Just
                (if targetApiaryId == "" then
                    ( model, Cmd.none )

                 else
                    let
                        apiaryName =
                            case List.head (List.filter (\a -> a.id == sourceApiaryId) model.data.apiaries) of
                                Just a ->
                                    a.name

                                Nothing ->
                                    "Trutowisko"

                        ( updatedModel, navCmd ) =
                            applyNavigation ReplaceCurrent (UlikListView { apiaryId = sourceApiaryId, apiaryName = apiaryName }) (ModelUpdate.updateUlikList (\sliceUlikListUpdate30 -> { sliceUlikListUpdate30 | showMoveUlikModal = Nothing, moveUlikTargetApiaryId = "" }) (model))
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
