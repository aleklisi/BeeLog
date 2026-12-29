module ModelSync exposing (isPublicView, savePublicProfile, syncApiaryContents, refreshTodo, applyUlikStateDelta, applyHiveFrameTypeDelta, evaluateModelUliki, openApiaryDeepLink, saveSettings)

import ModelUpdate
import Basics exposing (max)
import Dict exposing (..)
import Json.Encode as Encode
import List exposing (..)
import Maybe exposing (Maybe, withDefault)
import Ports exposing (..)
import String exposing (..)
import Todo.Rules as TodoRules
import Tuple exposing (..)
import Types.Core exposing (..)
import Types.Ulik exposing (UlikWeselny)
import Types.Language exposing (..)
import Types.User exposing (..)
import PublicProfile exposing (validSlug)
import Types.Helpers exposing (evaluateUlikDateTransitions)
import Hive.Snapshot exposing (encodeUlikFields)
import Varroa.Thresholds as VarroaThresholds

isPublicView : ViewState -> Bool
isPublicView viewState =
    case viewState of
        PublicLandingView ->
            True

        PublicDirectoryView ->
            True

        PublicProfileView _ ->
            True

        _ ->
            False


encodeUlikType : Types.Core.UlikType -> Encode.Value
encodeUlikType ut =
    Encode.object
        [ ( "name", Encode.string ut.name )
        , ( "chambers", Encode.int ut.chambers )
        ]


saveSettings : User -> Model -> Cmd Msg
saveSettings user model =
    jsSaveUserSettings
        { uid = user.uid
        , email = user.email
        , frameTypes = model.config.frameTypes
        , ulikTypes = Encode.list encodeUlikType model.config.ulikTypes
        , breedLines = model.config.breedLines
        , darkMode = model.shell.darkMode
        , language = languageToString model.shell.language
        , hatchingToMatingDays = model.config.hatchingToMatingDays
        , maxUlikHistoryLimit = model.config.maxUlikHistoryLimit
        , enableTrutowiska = model.config.enableTrutowiska
        , enablePasieczyskaTowarowe = model.config.enablePasieczyskaTowarowe
        , enableQueenRearing = model.config.enableQueenRearing
        , enableBreedingEvaluation = model.config.enableBreedingEvaluation
        , enableFeedingWintering = model.config.enableFeedingWintering
        , enableVarroaMonitoring = model.config.enableVarroaMonitoring
        , enablePollenTrapping = model.config.enablePollenTrapping
        , varroaThresholds = VarroaThresholds.encode model.config.varroaThresholds
        , defaultGraftCount = model.config.defaultGraftCount
        , starterDurationDays = model.config.starterDurationDays
        , isolationDay = model.config.isolationDay
        , emergenceDay = model.config.emergenceDay
        , trelloApiKey = model.config.trelloApiKey
        , trelloToken = model.config.trelloToken
        , trelloBoardUrl = model.config.trelloBoardUrl
        , trelloBoardId = model.config.trelloBoardId
        , trelloListId = model.config.trelloListId
        , trelloListStarterId = model.config.trelloListStarterId
        , trelloListFinisherId = model.config.trelloListFinisherId
        , trelloListIncubatorId = model.config.trelloListIncubatorId
        , trelloListCompletedId = model.config.trelloListCompletedId
        }


savePublicProfile : Model -> Bool -> ( Model, Cmd Msg )
savePublicProfile model confirmedSlugChange =
    let
        oldSlug =
            model.publicProfile.publicProfile |> Maybe.map .slug |> Maybe.withDefault ""

        slug =
            String.trim model.publicProfile.publicProfileSlugInput

        error text =
            ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate9 -> { slicePublicProfileUpdate9 | publicProfileError = Just text, confirmPublicProfileSlugChange = False }) (model)), Cmd.none )

        english =
            model.shell.language == EN
    in
    if oldSlug /= "" && oldSlug /= slug && not confirmedSlugChange then
        ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate8 -> { slicePublicProfileUpdate8 | confirmPublicProfileSlugChange = True, publicProfileError = Nothing }) (model)), Cmd.none )

    else if not (validSlug slug) then
        error (if english then "Use 3–40 lowercase letters, numbers, or single hyphens. This address is reserved or invalid." else "Użyj 3–40 małych liter, cyfr lub pojedynczych myślników. Ten adres jest zarezerwowany albo nieprawidłowy.")

    else if model.publicProfile.publicProfilePublishedInput && String.trim model.publicProfile.publicProfileNameInput == "" then
        error (if english then "A display name is required to publish." else "Nazwa wyświetlana jest wymagana do publikacji.")

    else if String.length model.publicProfile.publicProfileDescriptionInput > 2000 then
        error (if english then "The description may contain at most 2,000 characters." else "Opis może mieć maksymalnie 2000 znaków.")

    else
        case model.shell.authState of
            LoggedIn user ->
                ( (ModelUpdate.updatePublicProfile (\slicePublicProfileUpdate6 -> { slicePublicProfileUpdate6 | publicProfileLoading = True, publicProfileError = Nothing, confirmPublicProfileSlugChange = False }) (model))
                , jsSavePublicProfile
                    { uid = user.uid
                    , oldSlug = oldSlug
                    , slug = slug
                    , displayName = String.trim model.publicProfile.publicProfileNameInput
                    , descriptionMarkdown = model.publicProfile.publicProfileDescriptionInput
                    , photoDataUrl = if model.publicProfile.publicProfilePhotoChanged then model.publicProfile.publicProfilePhotoInput else model.publicProfile.publicProfile |> Maybe.map .photoDataUrl |> Maybe.withDefault ""
                    , addressText = String.trim model.publicProfile.publicProfileAddressInput
                    , phone = String.trim model.publicProfile.publicProfilePhoneInput
                    , published = model.publicProfile.publicProfilePublishedInput
                    }
                )

            LoggedOut ->
                error (if english then "Sign in to manage your public profile." else "Zaloguj się, aby zarządzać profilem publicznym.")


openApiaryDeepLink : String -> Model -> ( Model, Cmd Msg )
openApiaryDeepLink apiaryId model =
    case List.filter (\apiary -> apiary.id == apiaryId) model.data.apiaries |> List.head of
        Just apiary ->
            let
                nextView =
                    if apiary.apiaryType == "trutowisko" then
                        UlikListView { apiaryId = apiary.id, apiaryName = apiary.name }

                    else
                        HiveListView { apiaryId = apiary.id, apiaryName = apiary.name }

                nextModel =
                    (ModelUpdate.updateData (\sliceDataUpdate7 -> { sliceDataUpdate7 | hives = if apiary.apiaryType == "trutowisko" then [] else apiary.hives, uliki = if apiary.apiaryType == "trutowisko" then apiary.uliki else [], hivesHasMore = False, ulikiHasMore = False }) (ModelUpdate.updateShell (\sliceShellUpdate7 -> { sliceShellUpdate7 | pendingDeepLink = Nothing, viewState = nextView, errorMessage = Nothing }) (model)))

                ( activeKeys, loadCmd ) =
                    if apiary.apiaryType == "trutowisko" then
                        ( [ "uliki:" ++ apiary.id ], jsLoadUliki { apiaryId = apiary.id, deepLinkId = "" } )

                    else
                        ( [ "hives:" ++ apiary.id ], jsLoadHives { apiaryId = apiary.id, deepLinkId = "" } )
            in
            ( refreshTodo nextModel
            , Cmd.batch [ jsSetActiveView activeKeys, loadCmd ]
            )

        Nothing ->
            ( (ModelUpdate.updateShell (\sliceShellUpdate6 -> { sliceShellUpdate6 | pendingDeepLink = Nothing, errorMessage = Just (if model.shell.language == EN then "Apiary not found." else "Nie znaleziono pasieczyska.") }) (model)), Cmd.none )


syncUlikChambers : String -> Int -> Maybe String -> UlikWeselny -> ( UlikWeselny, Bool )
syncUlikChambers currentDate maxHistoryLimit maybeActiveId u =
    case u.chambers of
        [] ->
            evaluateUlikDateTransitions currentDate maxHistoryLimit u

        [ singleChamber ] ->
            let
                ( evaluated, changed ) =
                    evaluateUlikDateTransitions currentDate maxHistoryLimit u

                syncedChamber =
                    { singleChamber
                        | state = evaluated.state
                        , queen = evaluated.queen
                        , expectedHatchDate = evaluated.expectedHatchDate
                        , expectedMatingDate = evaluated.expectedMatingDate
                        , history = evaluated.history
                    }

                syncedUlik =
                    { evaluated | chambers = [ syncedChamber ] }
            in
            ( syncedUlik, changed || syncedUlik /= u )

        _ ->
            let
                evaluateChamber c =
                    let
                        asUlik =
                            { u
                                | state = c.state
                                , queen = c.queen
                                , expectedHatchDate = c.expectedHatchDate
                                , expectedMatingDate = c.expectedMatingDate
                                , history = c.history
                            }

                        ( evaluated, changed ) =
                            evaluateUlikDateTransitions currentDate maxHistoryLimit asUlik

                        nextChamber =
                            { c
                                | state = evaluated.state
                                , queen = evaluated.queen
                                , expectedHatchDate = evaluated.expectedHatchDate
                                , expectedMatingDate = evaluated.expectedMatingDate
                                , history = evaluated.history
                            }
                    in
                    ( nextChamber, changed )

                chamberResults =
                    List.map evaluateChamber u.chambers

                evaluatedChambers =
                    List.map Tuple.first chamberResults

                anyChamberChanged =
                    List.any Tuple.second chamberResults

                activeChamberId =
                    case maybeActiveId of
                        Just id ->
                            if List.any (\c -> c.id == id) evaluatedChambers then
                                Just id

                            else
                                List.head evaluatedChambers |> Maybe.map .id

                        Nothing ->
                            List.head evaluatedChambers |> Maybe.map .id

                mirrorActiveChamber chambers =
                    case activeChamberId of
                        Just id ->
                            case List.filter (\c -> c.id == id) chambers of
                                c :: _ ->
                                    { u
                                        | chambers = chambers
                                        , state = c.state
                                        , queen = c.queen
                                        , expectedHatchDate = c.expectedHatchDate
                                        , expectedMatingDate = c.expectedMatingDate
                                        , history = c.history
                                    }

                                [] ->
                                    { u | chambers = chambers }

                        Nothing ->
                            { u | chambers = chambers }

                syncedUlik =
                    mirrorActiveChamber evaluatedChambers
            in
            ( syncedUlik, anyChamberChanged || syncedUlik /= u )


evaluateModelUliki : Model -> ( Model, Cmd Msg )
evaluateModelUliki model =
    if model.shell.currentDate == "" then
        ( model, Cmd.none )

    else
        let
            resolveApiaryId u =
                if u.apiaryId /= "" then
                    u.apiaryId

                else
                    case model.shell.viewState of
                        UlikListView info ->
                            info.apiaryId

                        UlikDetailView info ->
                            info.apiaryId

                        _ ->
                            ""

            syncedResults =
                List.map
                    (\u ->
                        let
                            ( syncedU, changed ) =
                                syncUlikChambers model.shell.currentDate model.config.maxUlikHistoryLimit model.ulikDetail.activeUlikChamber u
                        in
                        ( syncedU, changed || syncedU /= u )
                    )
                    model.data.uliki

            anyChanged =
                List.any Tuple.second syncedResults

            evaluatedUliki =
                List.map Tuple.first syncedResults

            persistCmds =
                List.filterMap
                    (\( u, changed ) ->
                        let
                            aid =
                                resolveApiaryId u
                        in
                        if changed && aid /= "" then
                            Just (jsUpdateUlikFull { apiaryId = aid, ulikId = u.id, fields = encodeUlikFields u })

                        else
                            Nothing
                    )
                    syncedResults
        in
        if anyChanged then
            let
                nextModel =
                    (ModelUpdate.updateData (\sliceDataUpdate5 -> { sliceDataUpdate5 | uliki = evaluatedUliki }) (model))

                updatedApiaries =
                    syncApiaryContents nextModel
            in
            ( (ModelUpdate.updateData (\sliceDataUpdate3 -> { sliceDataUpdate3 | apiaries = updatedApiaries }) (nextModel)), Cmd.batch persistCmds )

        else
            ( model, Cmd.none )


applyUlikStateDelta : String -> String -> String -> List Apiary -> List Apiary
applyUlikStateDelta apiaryId previousState nextState apiaries =
    let
        change state amount counts =
            Dict.update state
                (\current -> Just (max 0 (withDefault 0 current + amount)))
                counts
    in
    List.map
        (\apiary ->
            if apiary.id == apiaryId && previousState /= nextState && not (Dict.isEmpty apiary.ulikStateCounts) then
                { apiary
                    | ulikStateCounts =
                        change nextState 1 (change previousState -1 apiary.ulikStateCounts)
                }

            else
                apiary
        )
        apiaries


applyHiveFrameTypeDelta : String -> String -> String -> List Apiary -> List Apiary
applyHiveFrameTypeDelta apiaryId previousFrameType nextFrameType apiaries =
    let
        change frameType amount counts =
            if frameType == "" then
                counts

            else
                Dict.update frameType
                    (\current -> Just (Basics.max 0 (Maybe.withDefault 0 current + amount)))
                    counts
    in
    List.map
        (\apiary ->
            if apiary.id == apiaryId && previousFrameType /= nextFrameType && not (Dict.isEmpty apiary.frameTypeCounts) then
                { apiary
                    | frameTypeCounts =
                        change nextFrameType 1 (change previousFrameType -1 apiary.frameTypeCounts)
                }

            else
                apiary
        )
        apiaries


refreshTodo : Model -> Model
refreshTodo model =
    let
        res =
            TodoRules.todoResult
                { apiaries = model.data.apiaries
                , hives = model.data.hives
                , notesByHive = model.data.notesByHive
                , uliki = model.data.uliki
                , currentDate = model.shell.currentDate
                , currentEpoch = model.shell.currentEpoch
                , queenRearingData = model.data.queenRearingData
                , language = model.shell.language
                }
    in
    (ModelUpdate.updateTodo (\sliceTodoUpdate1 -> { sliceTodoUpdate1 | todoItems = res.items, todoTotalCount = res.totalCount, todoUrgentCount = res.urgentCount, todoLoaded = True }) (model))


syncApiaryContents : Model -> List Apiary
syncApiaryContents model =
    let
        mergeHives existing updated =
            let
                replaced =
                    List.map
                        (\hive ->
                            updated
                                |> List.filter (\candidate -> candidate.id == hive.id)
                                |> List.head
                                |> Maybe.withDefault hive
                        )
                        existing

                additions =
                    List.filter (\hive -> not (List.any (\cached -> cached.id == hive.id) existing)) updated
            in
            replaced ++ additions

        mergeUliki existing updated =
            let
                replaced =
                    List.map
                        (\ulik ->
                            updated
                                |> List.filter (\candidate -> candidate.id == ulik.id)
                                |> List.head
                                |> Maybe.withDefault ulik
                        )
                        existing

                additions =
                    List.filter (\ulik -> not (List.any (\cached -> cached.id == ulik.id) existing)) updated
            in
            replaced ++ additions

        syncAllHives apiaries =
            List.map
                (\apiary ->
                    { apiary | hives = mergeHives apiary.hives model.data.hives }
                )
                apiaries

        syncAllUliki apiaries =
            List.map
                (\apiary ->
                    { apiary | uliki = mergeUliki apiary.uliki model.data.uliki }
                )
                apiaries
    in
    case model.shell.viewState of
        HiveListView info ->
            List.map
                (\apiary ->
                    if apiary.id == info.apiaryId then
                        { apiary | hives = model.data.hives }

                    else
                        apiary
                )
                model.data.apiaries

        HiveDetailView info ->
            List.map
                (\apiary ->
                    if apiary.id == info.apiaryId then
                        { apiary | hives = mergeHives apiary.hives model.data.hives }

                    else
                        apiary
                )
                model.data.apiaries

        UlikListView info ->
            List.map
                (\apiary ->
                    if apiary.id == info.apiaryId then
                        { apiary | uliki = model.data.uliki }

                    else
                        apiary
                )
                model.data.apiaries

        UlikDetailView info ->
            List.map
                (\apiary ->
                    if apiary.id == info.apiaryId then
                        { apiary | uliki = mergeUliki apiary.uliki model.data.uliki }

                    else
                        apiary
                )
                model.data.apiaries

        _ ->
            syncAllUliki (syncAllHives model.data.apiaries)
