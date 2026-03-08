# frozen_string_literal: true

# name: discourse-zh-localization-fix
# about: Fix Discourse content localization so zh_CN and zh_TW are treated as distinct locales
# version: 0.1
# authors: Hoothin

enabled_site_setting :zh_locale_split_fix_enabled

after_initialize do
  module ::ZhLocalizationFix
    SIMPLIFIED = %w[
      zh_cn
      zh_sg
      zh_hans
      zh_hans_cn
      zh_hans_sg
    ].freeze

    TRADITIONAL = %w[
      zh_tw
      zh_hk
      zh_mo
      zh_hant
      zh_hant_tw
      zh_hant_hk
      zh_hant_mo
    ].freeze

    def self.normalize(locale)
      locale.to_s.strip.downcase.tr("-", "_")
    end

    # 可选：
    # 是否把裸 zh 归到简体。默认不归类，避免误伤。
    def self.treat_plain_zh_as_simplified?
      SiteSetting.zh_locale_split_fix_plain_zh_is_simplified
    end

    def self.simplified?(locale)
      l = normalize(locale)
      return true if SIMPLIFIED.include?(l)
      return true if l == "zh" && treat_plain_zh_as_simplified?
      false
    end

    def self.traditional?(locale)
      TRADITIONAL.include?(normalize(locale))
    end

    def self.zh_conflict?(locale1, locale2)
      l1 = normalize(locale1)
      l2 = normalize(locale2)
      return false if l1.blank? || l2.blank?

      (simplified?(l1) && traditional?(l2)) ||
        (traditional?(l1) && simplified?(l2))
    end

    def self.same_locale_string?(locale1, locale2)
      normalize(locale1) == normalize(locale2)
    end
  end

  module ::ZhLocalizationFixLocalizablePatch
    def get_localization(locale = I18n.locale)
      locale_str = locale.to_s.sub("-", "_")

      # 1) 先走核心原本的精确匹配
      if match = localizations.find { |l| l.locale == locale_str }
        return match
      end

      # 2) 如果是简繁冲突，禁止模糊匹配把 zh_CN / zh_TW 视为 same
      unless SiteSetting.zh_locale_split_fix_enabled &&
               ::ZhLocalizationFix.zh_conflict?(self.locale, locale_str)
        if match = localizations.find { |l| LocaleNormalizer.is_same?(l.locale, locale_str) }
          return match
        end
      end

      # 3) 默认 locale 回退也要避免简繁互串
      if SiteSetting.content_localization_use_default_locale_when_unsupported
        default_locale = SiteSetting.default_locale.to_s.sub("-", "_")

        localizations.find do |l|
          if SiteSetting.zh_locale_split_fix_enabled &&
               ::ZhLocalizationFix.zh_conflict?(l.locale, locale_str)
            false
          else
            LocaleNormalizer.is_same?(l.locale, default_locale)
          end
        end
      end
    end

    def in_user_locale?
      return super unless SiteSetting.zh_locale_split_fix_enabled

      # 当前内容 locale 与用户 locale 是简繁冲突时，强制视为“不是用户语言”
      return false if ::ZhLocalizationFix.zh_conflict?(locale, I18n.locale)

      super
    end
  end

  Localizable.prepend(::ZhLocalizationFixLocalizablePatch)
end