module ModelUpdate exposing (updateApiaryList, updateCommercialHive, updateConfig, updateData, updateHiveDetail, updateHiveList, updateMatingApiary, updatePerformance, updatePublicProfile, updateQueenRearing, updateSettings, updateShell, updateTodo, updateUlikDetail, updateUlikList)

import Types.Core exposing (ApiaryListModel, CommercialHiveModel, ConfigModel, DataModel, HiveDetailModel, HiveListModel, MatingApiaryModel, Model, PerformanceModel, PublicProfileModel, QueenRearingModel, SettingsModel, ShellModel, TodoModel, UlikDetailModel, UlikListModel)


updateApiaryList : (ApiaryListModel -> ApiaryListModel) -> Model -> Model
updateApiaryList update model =
    { model | apiaryList = update model.apiaryList }


updateHiveList : (HiveListModel -> HiveListModel) -> Model -> Model
updateHiveList update model =
    { model | hiveList = update model.hiveList }


updateHiveDetail : (HiveDetailModel -> HiveDetailModel) -> Model -> Model
updateHiveDetail update model =
    { model | hiveDetail = update model.hiveDetail }


updateUlikList : (UlikListModel -> UlikListModel) -> Model -> Model
updateUlikList update model =
    { model | ulikList = update model.ulikList }


updateUlikDetail : (UlikDetailModel -> UlikDetailModel) -> Model -> Model
updateUlikDetail update model =
    { model | ulikDetail = update model.ulikDetail }


updateTodo : (TodoModel -> TodoModel) -> Model -> Model
updateTodo update model =
    { model | todo = update model.todo }


updateQueenRearing : (QueenRearingModel -> QueenRearingModel) -> Model -> Model
updateQueenRearing update model =
    { model | queenRearing = update model.queenRearing }


updatePerformance : (PerformanceModel -> PerformanceModel) -> Model -> Model
updatePerformance update model =
    { model | performance = update model.performance }


updatePublicProfile : (PublicProfileModel -> PublicProfileModel) -> Model -> Model
updatePublicProfile update model =
    { model | publicProfile = update model.publicProfile }


updateSettings : (SettingsModel -> SettingsModel) -> Model -> Model
updateSettings update model =
    { model | settings = update model.settings }


updateCommercialHive : (CommercialHiveModel -> CommercialHiveModel) -> Model -> Model
updateCommercialHive update model =
    { model | commercialHive = update model.commercialHive }


updateMatingApiary : (MatingApiaryModel -> MatingApiaryModel) -> Model -> Model
updateMatingApiary update model =
    { model | matingApiary = update model.matingApiary }


updateShell : (ShellModel -> ShellModel) -> Model -> Model
updateShell update model =
    { model | shell = update model.shell }


updateData : (DataModel -> DataModel) -> Model -> Model
updateData update model =
    { model | data = update model.data }


updateConfig : (ConfigModel -> ConfigModel) -> Model -> Model
updateConfig update model =
    { model | config = update model.config }
