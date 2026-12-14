module I18n exposing (Translations, allTranslationValues, translationsFor)

import I18n.ApiaryList exposing (ApiaryListTranslations)
import I18n.CommercialHives exposing (CommercialHivesTranslations)
import I18n.Common exposing (CommonTranslations)
import I18n.Errors
import I18n.HiveDetail exposing (HiveDetailTranslations)
import I18n.HiveActions exposing (HiveActionsTranslations)
import I18n.MatingApiary exposing (MatingApiaryTranslations)
import I18n.Modals exposing (ModalsTranslations)
import I18n.Settings exposing (SettingsTranslations)
import I18n.UlikDetail exposing (UlikDetailTranslations)
import Types.Language exposing (Language(..))


type alias Translations =
    { common : CommonTranslations
    , apiaryList : ApiaryListTranslations
    , hiveDetail : HiveDetailTranslations
    , hiveActions : HiveActionsTranslations
    , modals : ModalsTranslations
    , ulikDetail : UlikDetailTranslations
    , matingApiary : MatingApiaryTranslations
    , commercialHives : CommercialHivesTranslations
    , settings : SettingsTranslations
    }


translationsFor : Language -> Translations
translationsFor language =
    let
        pick polish english =
            case language of
                PL ->
                    polish

                EN ->
                    english

        commonRaw =
            pick I18n.Common.polish I18n.Common.english

        common =
            { commonRaw | localize = \value -> chainLocalize language commonRaw.localize commonRaw.localize value }

        wrapApiaryList raw =
            { raw | localize = chainLocalize language raw.localize commonRaw.localize, commercialApiaries = commonRaw.commercialApiaries, matingApiaries = commonRaw.matingApiaries, delete = commonRaw.delete, edit = commonRaw.edit }
        wrapHiveDetail raw =
            { raw | localize = chainLocalize language raw.localize commonRaw.localize, back = commonRaw.back }
        wrapHiveActions raw =
            { raw | localize = chainLocalize language raw.localize commonRaw.localize }
        wrapModals raw =
            { raw | localize = chainLocalize language raw.localize commonRaw.localize }
        wrapUlikDetail raw =
            { raw | localize = chainLocalize language raw.localize commonRaw.localize, back = commonRaw.back, moveMatingHive = commonRaw.moveMatingHive }
        wrapMatingApiary raw =
            { raw | localize = chainLocalize language raw.localize commonRaw.localize, back = commonRaw.back, delete = commonRaw.delete, edit = commonRaw.edit, moveMatingHive = commonRaw.moveMatingHive }
        wrapCommercialHives raw =
            { raw | localize = chainLocalize language raw.localize commonRaw.localize, back = commonRaw.back, delete = commonRaw.delete, frameType = commonRaw.frameType }
        wrapSettings raw =
            { raw | localize = chainLocalize language raw.localize commonRaw.localize, back = commonRaw.back, settings = commonRaw.settings, add = commonRaw.add, save = commonRaw.save, remove = commonRaw.remove, queenRearing = commonRaw.queenRearing }

        apiaryListRaw =
            pick I18n.ApiaryList.polish I18n.ApiaryList.english

        hiveDetailRaw =
            pick I18n.HiveDetail.polish I18n.HiveDetail.english

        hiveActionsRaw =
            pick I18n.HiveActions.polish I18n.HiveActions.english

        modalsRaw =
            pick I18n.Modals.polish I18n.Modals.english

        ulikDetailRaw =
            pick I18n.UlikDetail.polish I18n.UlikDetail.english

        matingApiaryRaw =
            pick I18n.MatingApiary.polish I18n.MatingApiary.english

        commercialHivesRaw =
            pick I18n.CommercialHives.polish I18n.CommercialHives.english

        settingsRaw =
            pick I18n.Settings.polish I18n.Settings.english
    in
    { common = common
    , apiaryList = wrapApiaryList apiaryListRaw
    , hiveDetail = wrapHiveDetail hiveDetailRaw
    , hiveActions = wrapHiveActions hiveActionsRaw
    , modals = wrapModals modalsRaw
    , ulikDetail = wrapUlikDetail ulikDetailRaw
    , matingApiary = wrapMatingApiary matingApiaryRaw
    , commercialHives = wrapCommercialHives commercialHivesRaw
    , settings = wrapSettings settingsRaw
    }


chainLocalize : Language -> (String -> String) -> (String -> String) -> String -> String
chainLocalize language primary fallback value =
    let
        first =
            primary value
    in
    if first /= value then
        first

    else
        let
            second =
                fallback value
        in
        if second /= value then
            second

        else
            I18n.Errors.localizeErrors language value


allTranslationValues : Translations -> List String
allTranslationValues t =
    I18n.Common.translationValues t.common
        ++ I18n.ApiaryList.translationValues t.apiaryList
        ++ I18n.HiveDetail.translationValues t.hiveDetail
        ++ I18n.HiveActions.translationValues t.hiveActions
        ++ I18n.Modals.translationValues t.modals
        ++ I18n.UlikDetail.translationValues t.ulikDetail
        ++ I18n.MatingApiary.translationValues t.matingApiary
        ++ I18n.CommercialHives.translationValues t.commercialHives
        ++ I18n.Settings.translationValues t.settings
