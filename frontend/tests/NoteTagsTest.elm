module NoteTagsTest exposing (suite)

import ModelUpdate
import Expect
import Json.Decode as Decode
import Main exposing (Flags, init, update)
import Url
import Notes.Tags as NoteTags
import Test exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (..)
import Types.Decoders exposing (decodeNotes)


noteWithTags : String -> List String -> Note
noteWithTags id tags =
    { id = id
    , text = "notatka " ++ id
    , authorId = "user-1"
    , authorEmail = "user@example.test"
    , timestamp = "1.01.2026"
    , timestampEpoch = 1
    , timestampDate = "2026-01-01"
    , tags = tags
    , stripsRemoved = False
    , stripsRemovedDate = ""
    }



rootUrl : Url.Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/"
    , query = Nothing
    , fragment = Nothing
    }

baseFlags : Flags
baseFlags =
    { darkMode = False
    , language = "pl"
    , baseUrl = "https://example.test/"
    , consentDecided = True
    , consentAnalytics = False
    }


baseModel : Model
baseModel =
    Tuple.first (init baseFlags rootUrl)


modelWithNotes : List Note -> Model
modelWithNotes notes =
    (ModelUpdate.updateData (\sliceDataUpdate425 -> { sliceDataUpdate425 | notes = notes }) (baseModel))


applyTo : Model -> List Msg -> Model
applyTo model msgs =
    List.foldl (\msg m -> Tuple.first (update msg m)) model msgs


suite : Test
suite =
    describe "hive note tagging"
        [ describe "Notes.Tags normalization and resolution"
            [ test "cleanTag trims and collapses whitespace preserving case" <|
                \_ ->
                    NoteTags.cleanTag "  Wiosna   2026 "
                        |> Expect.equal "Wiosna 2026"
            , test "normalize lowercases for comparisons" <|
                \_ ->
                    NoteTags.normalize "  WIOSNA   2026 "
                        |> Expect.equal "wiosna 2026"
            , test "predefinedTags includes the weather tag" <|
                \_ ->
                    NoteTags.predefinedTags
                        |> Expect.equal [ "warroza", "karmienie", "matka", "przeglad", "leczenie", "pylek", "todo", "pogoda" ]
            , test "resolveTag maps keys and PL/EN labels to stable keys" <|
                \_ ->
                    [ ( "warroza", Just "warroza" )
                    , ( "Warroza", Just "warroza" )
                    , ( "Varroa", Just "warroza" )
                    , ( "VARROA", Just "warroza" )
                    , ( "Karmienie", Just "karmienie" )
                    , ( "feeding", Just "karmienie" )
                    , ( "Matka", Just "matka" )
                    , ( "Queen", Just "matka" )
                    , ( "Przegląd", Just "przeglad" )
                    , ( "przeglad", Just "przeglad" )
                    , ( "Inspection", Just "przeglad" )
                    , ( "Leczenie", Just "leczenie" )
                    , ( "Treatment", Just "leczenie" )
                    , ( "pylek", Just "pylek" )
                    , ( "Pyłek", Just "pylek" )
                    , ( "Pollen", Just "pylek" )
                    , ( "Todo", Just "todo" )
                    , ( "todo", Just "todo" )
                    , ( "To do", Just "todo" )
                    , ( "Do zrobienia", Just "todo" )
                    , ( "Weather", Just "pogoda" )
                    , ( "Pogoda", Just "pogoda" )
                    , ( "Inne", Nothing )
                    , ( "Other", Nothing )
                    , ( "Wiosna 2026", Nothing )
                    , ( "inne", Nothing )
                    ]
                        |> List.map (\( input, expected ) -> ( input, NoteTags.resolveTag input, expected ))
                        |> List.filter (\( _, actual, expected ) -> actual /= expected)
                        |> Expect.equal []
            , test "tagColorClass maps predefined tags to their color classes" <|
                \_ ->
                    [ NoteTags.tagColorClass "warroza"
                    , NoteTags.tagColorClass "Varroa"
                    , NoteTags.tagColorClass "karmienie"
                    , NoteTags.tagColorClass "matka"
                    , NoteTags.tagColorClass "przeglad"
                    , NoteTags.tagColorClass "leczenie"
                    , NoteTags.tagColorClass "pylek"
                    , NoteTags.tagColorClass "Pollen"
                    , NoteTags.tagColorClass "todo"
                    , NoteTags.tagColorClass "Do zrobienia"
                    , NoteTags.tagColorClass "Pogoda"
                    , NoteTags.tagColorClass "Ramka pracy"
                    ]
                        |> Expect.equal
                            [ "note-tag-" ++ "warroza"
                            , "note-tag-" ++ "warroza"
                            , "note-tag-karmienie"
                            , "note-tag-matka"
                            , "note-tag-przeglad"
                            , "note-tag-leczenie"
                            , "note-tag-pylek"
                            , "note-tag-pylek"
                            , "note-tag-todo"
                            , "note-tag-todo"
                            , "note-tag-pogoda"
                            , "note-tag-legacy"
                            ]
            ]
        , describe "Notes.Tags addTag"
            [ test "predefined label becomes the stable key" <|
                \_ ->
                    Expect.all
                        [ \_ -> NoteTags.addTag "Varroa" [] |> Expect.equal (Ok [ "warroza" ])
                        , \_ -> NoteTags.addTag "Karmienie" [] |> Expect.equal (Ok [ "karmienie" ])
                        , \_ -> NoteTags.addTag "przeglad" [] |> Expect.equal (Ok [ "przeglad" ])
                        , \_ -> NoteTags.addTag "Pyłek" [] |> Expect.equal (Ok [ "pylek" ])
                        , \_ -> NoteTags.addTag "Pollen" [] |> Expect.equal (Ok [ "pylek" ])
                        , \_ -> NoteTags.addTag "To do" [] |> Expect.equal (Ok [ "todo" ])
                        , \_ -> NoteTags.addTag "Do zrobienia" [] |> Expect.equal (Ok [ "todo" ])
                        ]
                        ""
            , test "custom and inne tags are rejected as unknown" <|
                \_ ->
                    [ NoteTags.addTag "Wiosna 2026" []
                    , NoteTags.addTag "inne" []
                    , NoteTags.addTag "Inne" []
                    , NoteTags.addTag "Ramka pracy" []
                    ]
                        |> Expect.equal [ Err "unknown", Err "unknown", Err "unknown", Err "unknown" ]
            , test "empty tag is rejected" <|
                \_ ->
                    NoteTags.addTag "   " []
                        |> Expect.equal (Err "empty")
            , test "duplicates are rejected case-insensitively through labels" <|
                \_ ->
                    [ NoteTags.addTag "karmienie" [ "karmienie" ]
                    , NoteTags.addTag " KARMIENIE " [ "karmienie" ]
                    , NoteTags.addTag "Varroa" [ "warroza" ]
                    , NoteTags.addTag "Feeding" [ "karmienie" ]
                    ]
                        |> Expect.equal [ Err "duplicate", Err "duplicate", Err "duplicate", Err "duplicate" ]
            , test "ninth tag is rejected at the limit" <|
                \_ ->
                    NoteTags.addTag "warroza" [ "a", "b", "c", "d", "e", "f", "g", "h" ]
                        |> Expect.equal (Err "limit")
            , test "togglePredefinedTag adds and removes" <|
                \_ ->
                    [ NoteTags.togglePredefinedTag "warroza" []
                    , NoteTags.togglePredefinedTag "warroza" [ "warroza" ]
                    , NoteTags.togglePredefinedTag "matka" [ "warroza", "karmienie", "matka", "przeglad", "leczenie", "todo" ]
                    , NoteTags.togglePredefinedTag "todo" [ "warroza", "karmienie", "matka", "przeglad", "leczenie", "todo" ]
                    , NoteTags.togglePredefinedTag "inne" []
                    ]
                        |> Expect.equal
                            [ Ok [ "warroza" ]
                            , Ok []
                            , Ok [ "warroza", "karmienie", "przeglad", "leczenie", "todo" ]
                            , Ok [ "warroza", "karmienie", "matka", "przeglad", "leczenie" ]
                            , Err "unknown"
                            ]
            , test "removeTag matches predefined labels case-insensitively" <|
                \_ ->
                    NoteTags.removeTag "Varroa" [ "warroza", "Wiosna" ]
                        |> Expect.equal [ "Wiosna" ]
            , test "sortTags orders predefined tags first in fixed order" <|
                \_ ->
                    NoteTags.sortTags [ "inne", "Wiosna", "warroza", "Karmienie", "Do zrobienia" ]
                        |> Expect.equal [ "warroza", "karmienie", "todo", "inne", "Wiosna" ]
            ]
        , describe "Notes.Tags filtering"
            [ test "distinctTags collects loaded tags in predefined order" <|
                \_ ->
                    NoteTags.distinctTags
                        [ noteWithTags "1" [ "karmienie" ]
                        , noteWithTags "2" [ "warroza", "Wiosna" ]
                        , noteWithTags "3" [ "warroza" ]
                        , noteWithTags "4" []
                        ]
                        |> Expect.equal [ "warroza", "karmienie", "Wiosna" ]
            , test "filterNotes filters by one canonical tag" <|
                \_ ->
                    let
                        notes =
                            [ noteWithTags "1" [ "warroza" ]
                            , noteWithTags "2" [ "karmienie" ]
                            , noteWithTags "3" [ "Varroa", "Wiosna" ]
                            , noteWithTags "4" []
                            ]
                    in
                    Expect.all
                        [ \ns -> List.map .id (NoteTags.filterNotes Nothing ns) |> Expect.equal [ "1", "2", "3", "4" ]
                        , \ns -> List.map .id (NoteTags.filterNotes (Just "warroza") ns) |> Expect.equal [ "1", "3" ]
                        , \ns -> List.map .id (NoteTags.filterNotes (Just "wiosna") ns) |> Expect.equal [ "3" ]
                        , \ns -> NoteTags.filterNotes (Just "leczenie") ns |> Expect.equal []
                        ]
                        notes
            , test "hasTodoTag detects todo in note tags including label aliases" <|
                \_ ->
                    Expect.all
                        [ \_ -> NoteTags.hasTodoTag [] |> Expect.equal False
                        , \_ -> NoteTags.hasTodoTag [ noteWithTags "1" [], noteWithTags "2" [ "warroza" ] ] |> Expect.equal False
                        , \_ -> NoteTags.hasTodoTag [ noteWithTags "1" [ "todo" ] ] |> Expect.equal True
                        , \_ -> NoteTags.hasTodoTag [ noteWithTags "1" [ "Do zrobienia" ] ] |> Expect.equal True
                        ]
                        ()
            ]
        , describe "decodeNotes"
            [ test "note without tags field decodes with empty list" <|
                \_ ->
                    Decode.decodeString decodeNotes
                        """[{"id":"1","text":"stara","authorId":"u","authorEmail":"e","timestamp":"t","timestampEpoch":1,"timestampDate":"2026-01-01"}]"""
                        |> Result.map (List.map .tags)
                        |> Expect.equal (Ok [ [] ])
            , test "note with tags decodes them" <|
                \_ ->
                    Decode.decodeString decodeNotes
                        """[{"id":"1","text":"nowa","authorId":"u","authorEmail":"e","timestamp":"t","timestampEpoch":1,"timestampDate":"2026-01-01","tags":["warroza","Wiosna 2026"]}]"""
                        |> Result.map (List.map .tags)
                        |> Expect.equal (Ok [ [ "warroza", "Wiosna 2026" ] ])
            ]
        , describe "Main update tag picker and card actions"
            [ test "picker toggles open and closed per note" <|
                \_ ->
                    let
                        model =
                            modelWithNotes [ noteWithTags "n1" [], noteWithTags "n2" [] ]

                        opened =
                            applyTo model [ ToggleNoteTagPicker "n1" ]

                        switched =
                            applyTo opened [ ToggleNoteTagPicker "n2" ]

                        closed =
                            applyTo switched [ ToggleNoteTagPicker "n2" ]
                    in
                    Expect.all
                        [ \m -> m.hiveDetail.noteTagPickerNoteId |> Expect.equal (Just "n1")
                        ]
                        opened
                        |> (\_ ->
                                Expect.all
                                    [ \m -> m.hiveDetail.noteTagPickerNoteId |> Expect.equal (Just "n2") ]
                                    switched
                                    |> (\_ -> Expect.equal Nothing closed.hiveDetail.noteTagPickerNoteId)
                           )
            , test "add tag to existing note updates its tag list" <|
                \_ ->
                    let
                        model =
                            modelWithNotes [ noteWithTags "n1" [ "karmienie" ] ]

                        updated =
                            applyTo model [ ToggleNoteTagPicker "n1", AddTagToNote "a1" "h1" "n1" "warroza" ]
                    in
                    Expect.all
                        [ \m -> List.map .tags m.data.notes |> Expect.equal [ [ "warroza", "karmienie" ] ]
                        , \m -> m.hiveDetail.noteTagPickerNoteId |> Expect.equal (Just "n1")
                        ]
                        updated
            , test "add unknown or duplicate tag leaves the note unchanged" <|
                \_ ->
                    let
                        model =
                            modelWithNotes [ noteWithTags "n1" [ "karmienie" ] ]

                        updated =
                            applyTo model
                                [ AddTagToNote "a1" "h1" "n1" "Wiosna 2026"
                                , AddTagToNote "a1" "h1" "n1" "Feeding"
                                , AddTagToNote "a1" "h1" "missing" "warroza"
                                ]
                    in
                    List.map .tags updated.data.notes
                        |> Expect.equal [ [ "karmienie" ] ]
            , test "remove tag from note by key and by label" <|
                \_ ->
                    let
                        model =
                            modelWithNotes [ noteWithTags "n1" [ "warroza", "karmienie", "Wiosna" ] ]

                        byKey =
                            applyTo model [ RemoveTagFromNote "a1" "h1" "n1" "karmienie" ]

                        byLabel =
                            applyTo model [ RemoveTagFromNote "a1" "h1" "n1" "Varroa" ]
                    in
                    Expect.all
                        [ \m -> List.map .tags m.data.notes |> Expect.equal [ [ "warroza", "Wiosna" ] ] ]
                        byKey
                        |> (\_ -> List.map .tags byLabel.data.notes |> Expect.equal [ [ "karmienie", "Wiosna" ] ])
            , test "start edit does not change note tags and closes picker" <|
                \_ ->
                    let
                        note =
                            noteWithTags "n1" [ "przeglad" ]

                        model =
                            modelWithNotes [ note ]

                        editing =
                            applyTo model [ ToggleNoteTagPicker "n1", StartEditNote note ]

                        cancelled =
                            applyTo editing [ CancelEditNote ]
                    in
                    Expect.all
                        [ \m -> m.hiveDetail.editingNoteId |> Expect.equal (Just "n1")
                        , \m -> m.hiveDetail.noteTagPickerNoteId |> Expect.equal Nothing
                        , \m -> m.data.notes |> Expect.equal [ note ]
                        ]
                        editing
                        |> (\_ ->
                                Expect.all
                                    [ \m -> m.hiveDetail.editingNoteId |> Expect.equal Nothing
                                    , \m -> m.hiveDetail.editNoteText |> Expect.equal ""
                                    , \m -> m.data.notes |> Expect.equal [ note ]
                                    ]
                                    cancelled
                           )
            , test "submit save clears the draft text and tags" <|
                \_ ->
                    let
                        filled =
                            applyTo baseModel [ UpdateNewNoteText "treść" ]
                                |> ModelUpdate.updateHiveDetail (\detail -> { detail | draftNoteTags = [ "matka", "pogoda" ] })

                        saved =
                            Tuple.first (update (SubmitSaveNote "a1" "h1" "treść" "user-1" "user@example.test") filled)
                    in
                    Expect.equal ( "", [] ) ( saved.hiveDetail.newNoteText, saved.hiveDetail.draftNoteTags )
            , test "ending dictation keeps the draft for explicit save" <|
                \_ ->
                    let
                        dictating =
                            applyTo baseModel
                                [ UpdateNewNoteText "Szkic notatki"
                                , StartSpeechDictation "a1" "h1" "user-1" "user@example.test"
                                , SpeechResultReceived "dopisana fraza"
                                ]

                        stopped =
                            applyTo dictating [ SpeechRecognitionEnded ]
                    in
                    Expect.all
                        [ \_ -> Expect.equal False stopped.hiveDetail.isDictating
                        , \_ -> Expect.equal "Szkic notatki dopisana fraza" stopped.hiveDetail.newNoteText
                        , \_ -> Expect.equal Nothing stopped.hiveDetail.dictationContext
                        ]
                        ()
            , test "tag filter and picker reset when navigating to another hive" <|
                \_ ->
                    applyTo baseModel
                        [ SetNoteTagFilter (Just "warroza")
                        , ToggleNoteTagPicker "n1"
                        , NavigateTo (HiveDetailView { apiaryId = "a1", hiveId = "h2", hiveName = "Ul 2" })
                        ]
                        |> (\m -> ( m.hiveDetail.noteTagFilter, m.hiveDetail.noteTagPickerNoteId ))
                        |> Expect.equal ( Nothing, Nothing )
            ]
        ]
