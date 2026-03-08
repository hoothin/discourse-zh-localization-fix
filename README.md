# discourse-zh-localization-fix

修复 Discourse 内容本地化（Content Localization）无法正确区分 `zh_CN` 与 `zh_TW` 的问题，避免简体中文与繁體中文被错误视为相同语言，导致翻译内容无法正常显示。

## 这个插件解决什么问题？

在部分 Discourse 站点中，启用内容本地化后，`zh_CN`（简体中文）和 `zh_TW`（繁體中文）可能会被当作“同一种语言”处理，导致本地化内容选择错误。

常见表现包括：

- 主题原始语言设为繁體中文，已经添加了简体中文本地化，但用户切换到简体中文后，仍然显示繁體原文
- 主题原始语言设为简体中文，已经添加了繁體中文本地化，但用户切换到繁體中文后，仍然显示简体原文
- 当主题原始语言是日语等其他语言时，简体中文与繁體中文又能正常显示

本插件通过修正 Discourse 的本地化选择逻辑，确保 `zh_CN` 与 `zh_TW` 被视为两个不同的 locale。

## 工作原理

该插件会 patch Discourse 当前用于内容本地化显示判断的核心逻辑，主要涉及：

- `get_localization`
- `in_user_locale?`

修复后将实现：

- 仍然优先使用精确 locale 匹配
- 不再把 `zh_CN` 与 `zh_TW` 当作可互相兼容的语言
- 不会错误地把简体中文内容视为繁體中文用户已匹配的语言，反之亦然
- 在 fallback 过程中避免简繁中文互相串用

## 功能特性

- 正确区分 `zh_CN` 与 `zh_TW`
- 修复简繁中文内容本地化显示错误
- 保持其他语言的 Discourse 核心行为不变
- 可选设置：将裸 `zh` 视为简体中文

## 安装方法

将插件克隆到 Discourse 的 `plugins` 目录中：

添加
```
- git clone https://github.com/hoothin/discourse-zh-localization-fix.git
```

```bash
./launcher rebuild app
```

## 插件设置

本插件新增以下站点设置：

### `zh_locale_split_fix_enabled`

是否启用本插件逻辑。

默认值：`true`

### `zh_locale_split_fix_plain_zh_is_simplified`

是否将裸 `zh` 视为简体中文。

默认值：`false`

之所以默认关闭，是因为 `zh` 在不同浏览器、操作系统和部署环境中可能代表不同中文变体，直接归类为简体中文可能会产生误判。

## 建议测试步骤

### 测试一：简体原文 -> 繁體本地化

1. 创建一个主题，原始语言设为 `zh_CN`
2. 添加一个 `zh_TW` 本地化版本
3. 将用户界面语言切换为繁體中文
4. 确认页面显示的是繁體中文本地化内容

### 测试二：繁體原文 -> 简体本地化

1. 创建一个主题，原始语言设为 `zh_TW`
2. 添加一个 `zh_CN` 本地化版本
3. 将用户界面语言切换为简体中文
4. 确认页面显示的是简体中文本地化内容

## 注意事项

* 本插件修复的是“本地化内容选择逻辑”
* 如果你在安装插件之前已经生成过错误的本地化记录，建议删除原有 `zh_CN` / `zh_TW` 本地化后重新创建，再进行测试
* 本插件面向使用 Discourse Content Localization 功能的站点

## 兼容性

本插件面向使用当前 `Localizable` 内容本地化流程的较新版本 Discourse。

由于本插件 patch 了内部逻辑，在升级 Discourse 后，建议重新验证兼容性。

## License

MIT