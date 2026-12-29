module Views.Header exposing (headerView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Todo.Rules as TodoRules
import Ui.Components as Ui
import Views.PublicHeader exposing (publicHeaderView)
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)

headerView : CommonTranslations -> Model -> Html Msg
headerView t model =
    let
        menuItem emoji label action =
            button
                [ class "ui-btn-menu-item"
                , onClick action
                ]
                [ text (emoji ++ label) ]

        topRow attrs children =
            div ([ style "display" "flex", style "align-items" "center", style "gap" "12px" ] ++ attrs) children

        offlineBanner =
            if model.shell.isOffline then
                div
                    [ attribute "role" "status"
                    , attribute "aria-live" "polite"
                    , attribute "data-testid" "offline-status-banner"
                    , class "mt-2 flex flex-wrap items-center justify-between gap-2 rounded-lg border border-amber-300 bg-amber-50 px-3 py-2 text-sm text-amber-900 dark:border-amber-700 dark:bg-amber-950/60 dark:text-amber-100"
                    ]
                    [ span [] [ text ("📡 " ++ t.offlineBanner) ]
                    , if model.shell.hasPendingWrites then
                        span
                            [ attribute "data-testid" "pending-writes-indicator"
                            , class "rounded-full bg-amber-200 px-2 py-0.5 text-xs font-medium text-amber-950 dark:bg-amber-800 dark:text-amber-100"
                            ]
                            [ text t.pendingWritesStatus ]

                      else
                        text ""
                    ]

            else if model.shell.hasPendingWrites then
                div
                    [ attribute "role" "status"
                    , attribute "aria-live" "polite"
                    , attribute "data-testid" "pending-writes-indicator"
                    , class "mt-2 flex items-center gap-2 rounded-lg border border-sky-200 bg-sky-50 px-3 py-1.5 text-xs font-medium text-sky-900 dark:border-sky-800 dark:bg-sky-950/60 dark:text-sky-100"
                    ]
                    [ text ("🔄 " ++ t.pendingWritesStatus) ]

            else
                text ""

        swUpdateBanner =
            if model.shell.swUpdateAvailable then
                div
                    [ attribute "role" "status"
                    , attribute "aria-live" "polite"
                    , attribute "data-testid" "sw-update-banner"
                    , class "mt-2 flex flex-wrap items-center justify-between gap-2 rounded-lg border border-emerald-300 bg-emerald-50 px-3 py-2 text-sm text-emerald-950 dark:border-emerald-700 dark:bg-emerald-950/60 dark:text-emerald-100"
                    ]
                    [ span [] [ text ("✨ " ++ t.swUpdateBanner) ]
                    , div [ class "flex items-center gap-2" ]
                        [ Ui.compactButton Ui.Primary
                            [ onClick ApplySwUpdate
                            , attribute "data-testid" "sw-update-refresh"
                            ]
                            [ text t.swUpdateRefresh ]
                        , Ui.compactButton Ui.Neutral
                            [ onClick DismissSwUpdate
                            , attribute "aria-label" t.dismiss
                            , attribute "data-testid" "sw-update-dismiss"
                            ]
                            [ text "✕" ]
                        ]
                    ]

            else
                text ""
    in
    div [ style "margin-bottom" "20px" ]
        [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "border-bottom" "1px solid #ddd", style "padding-bottom" "10px" ]
            [ case model.shell.authState of
            LoggedIn user ->
                topRow []
                    [ div [ style "position" "relative" ]
                        [ Ui.compactButton Ui.Neutral
                            [ onClick ToggleMainMenu
                            , attribute "aria-label" t.menu
                            , attribute "aria-expanded"
                                (if model.shell.menuExpanded then
                                    "true"

                                 else
                                    "false"
                                )
                            , attribute "aria-controls" "main-navigation"
                            , attribute "data-testid" "main-menu-toggle"
                            , style "font-size" "20px"
                            ]
                            [ text (t.localize "☰") ]
                        , if model.shell.menuExpanded then
                            nav
                                [ id "main-navigation"
                                , attribute "aria-label" t.mainNavigation
                                , style "position" "absolute"
                                , style "left" "0"
                                , style "top" "44px"
                                , style "z-index" "5"
                                , style "min-width" "220px"
                                , style "padding" "8px"
                                , style "background"
                                    (if model.shell.darkMode then
                                        "#2d2d2d"

                                     else
                                        "white"
                                    )
                                , style "box-shadow" "0 2px 8px #0004"
                                , style "border-radius" "6px"
                                ]
                                [ if model.config.enableQueenRearing then
                                    menuItem "👑 " t.queenRearing (NavigateTo QueenRearingView)

                                  else
                                    text (t.localize "")
                                , if model.config.enableTrutowiska then
                                    menuItem "🐝 " t.matingApiaries (NavigateTo MatingApiariesView)

                                  else
                                    text (t.localize "")
                                , if model.config.enablePasieczyskaTowarowe then
                                    menuItem "🏢 " t.commercialApiaries (NavigateTo CommercialApiariesView)

                                  else
                                    text (t.localize "")
                                , let
                                      urgentCount =
                                          if model.todo.todoLoaded then
                                              model.todo.todoUrgentCount

                                          else
                                              (TodoRules.todoResult
                                                  { apiaries = model.data.apiaries
                                                  , hives = model.data.hives
                                                  , notesByHive = model.data.notesByHive
                                                  , uliki = model.data.uliki
                                                  , currentDate = model.shell.currentDate
                                                  , currentEpoch = model.shell.currentEpoch
                                                  , queenRearingData = model.data.queenRearingData
                                                  , language = model.shell.language
                                                  }
                                              ).urgentCount

                                      badgeLabel =
                                          if urgentCount > 99 then
                                              "99+"

                                          else
                                              String.fromInt urgentCount

                                      badge =
                                          if urgentCount == 0 then
                                              text ""

                                          else
                                              span
                                                  [ attribute "data-testid" "menu-todo-badge"
                                                  , style "display" "inline-block"
                                                  , style "min-width" "18px"
                                                  , style "height" "18px"
                                                  , style "padding" "0 4px"
                                                  , style "border-radius" "9px"
                                                  , style "background" "#e74c3c"
                                                  , style "color" "#ffffff"
                                                  , style "font-size" "11px"
                                                  , style "font-weight" "700"
                                                  , style "text-align" "center"
                                                  , style "line-height" "18px"
                                                  , style "margin-left" "6px"
                                                  ]
                                                  [ text badgeLabel ]

                                      badgeAria =
                                          if urgentCount == 0 then
                                              ""

                                          else
                                              " (" ++ String.fromInt urgentCount ++ " " ++ (if model.shell.language == EN then "urgent" else "pilne") ++ ")"
                                  in
                                  button
                                      [ class "ui-btn-menu-item"
                                      , onClick (NavigateTo TodoView)
                                      , attribute "aria-label" (t.toDo ++ badgeAria)
                                      , attribute "data-testid" "menu-todo"
                                      ]
                                      [ text "📋 "
                                      , text t.toDo
                                      , badge
                                      ]
                                , menuItem "📊 " (if model.shell.language == EN then "Performance" else "Wydajność") (OpenPerformance "apiaries" Nothing)
                                , menuItem "" t.settings (NavigateTo SettingsView)
                                , menuItem "🚪 " t.logout ClickLogout
                                ]

                          else
                            text (t.localize "")
                        ]
                    , span
                        [ style "font-size" "14px"
                        , style "color"
                            (if model.shell.darkMode then
                                "#b0b0b0"

                             else
                                "#666"
                            )
                        ]
                        [ text user.email ]
                    ]

            LoggedOut ->
                publicHeaderView t model
            ]
        , offlineBanner
        , swUpdateBanner
        ]
