extends Node

signal locale_changed(new_locale: String)

const SETTINGS_PATH := "user://settings.cfg"
const SUPPORTED_LOCALES: Array[String] = ["en", "zh_CN", "zh_TW"]
const LOCALE_LABELS: Dictionary = {
	"en": "ENGLISH",
	"zh_CN": "简体中文",
	"zh_TW": "繁體中文",
}

const TRANSLATIONS: Dictionary = {
	"en": {
		# Common
		"lvl_fmt": "LVL %d",
		"on": "ON",
		"off": "OFF",
		"save": "SAVE",
		"cancel": "CANCEL",
		"close": "CLOSE",
		"save_and_close": "SAVE & CLOSE",
		"back": "BACK",
		"coming_soon": "Coming soon in the next update.",
		"private_room": "PRIVATE ROOM",
		"private_room_btn": "PRIVATE\nROOM",
		"shop": "SHOP",
		"stats": "STATS",
		"duel": "DUEL",
		"ranks": "RANKS",
		"vs_ai": "VS AI",
		"online": "ONLINE",
		"offline": "OFFLINE",

		# Main Lobby & Modals
		"search_title": "MATCHMAKING",
		"search_sub": "Searching ranked queue for a\nmatching opponent...",
		"search_timer_fmt": "Elapsed: %ds  |  Bot in %ds",
		"stats_title": "RECENT DUELS",
		"stats_loading": "Loading recent duels...",
		"stats_empty": "No completed duels yet.",
		"ranks_title": "LEADERBOARD",
		"ranks_loading": "Loading top traders...",
		"ranks_empty": "No rankings available yet.",
		"profile_title": "EDIT PROFILE",
		"display_name": "DISPLAY NAME",
		"profile_image": "PROFILE IMAGE",
		"avatar_bull": "BULL",
		"avatar_bear": "BEAR",
		"err_name_short": "Name must be at least 2 characters.",
		"err_profile_update": "Could not update profile.",
		"settings_title": "SETTINGS",
		"backend_fmt": "BACKEND: %s",
		"login_register": "LOGIN / REGISTER",
		"log_out": "LOG OUT",
		"api_url": "API URL",
		"version_fmt": "VERSION v%s",
		"sfx_fmt": "SFX: %s",
		"music_fmt": "MUSIC: %s",
		"language": "LANGUAGE",
		"login": "LOGIN",
		"register": "REGISTER",
		"username": "USERNAME",
		"username_placeholder": "e.g. BullTrader",
		"email": "EMAIL",
		"password": "PASSWORD",
		"password_placeholder": "Min. 8 characters",
		"create_account": "CREATE ACCOUNT",
		"sign_in": "SIGN IN",
		"continue_google": "CONTINUE WITH GOOGLE",
		"err_email_pass": "Please enter email and password.",
		"err_auth_failed": "Authentication failed.",
		"err_enter_username": "Please enter a username.",
		"google_ready": "Google Sign In ready (client ID configured).",
		"tier_basement_garage": "THE BASEMENT\nGARAGE",
		"tier_basement_garage_inline": "THE BASEMENT GARAGE",
		"tier_exchange_floor": "THE EXCHANGE\nFLOOR",
		"tier_exchange_floor_inline": "THE EXCHANGE FLOOR",

		# Matchmaking VS
		"match_word": "MATCH",
		"found_word": "FOUND!",
		"arena_fmt": "ARENA: %s",
		"player_1": "PLAYER 1",
		"ready": "READY",
		"ready_exclaim": "READY!",
		"not_ready": "NOT READY",
		"preparing_charts_fmt": "PREPARING CHARTS...  %d",
		"waiting_for_rival": "WAITING FOR RIVAL...",
		"rival_ready_tap": "RIVAL IS READY! TAP READY",
		"tap_ready_start": "TAP READY TO START",

		# Duel Prep
		"phase_preparation": "PREPARATION",
		"asset_label": "ASSET",
		"asset_title_fmt": "%s - ASSET %d/%d",
		"cv_fmt": "CV: %.3f (%s)",
		"cv_valid": "VALID",
		"cv_too_flat": "TOO FLAT",
		"cv_err_all_fmt": "All 4 charts need CV >= %.2f!",
		"chart_too_flat": "Chart too flat!",
		"waiting_rival_charts": "WAITING FOR RIVAL CHARTS...",
		"status_ready": "READY",
		"status_flat": "FLAT",
		"validation_chips_dock": "VALIDATION CHIPS DOCK",
		"preset_templates_rail": "PRESET TEMPLATES RAIL",
		"preset_bull_run": "BULL RUN",
		"preset_crash": "CRASH",
		"preset_sawtooth": "SAWTOOTH",
		"preset_reversal": "REVERSAL",
		"reset": "RESET",
		"lock_charts": "LOCK CHARTS",

		# Duel Board
		"phase_turn_fmt": "TURN %d/%d",
		"price": "PRICE",
		"chg_24h": "24H CHG",
		"capital_allocation": "CAPITAL ALLOCATION",
		"cash_fmt": "CASH: %s",
		"insufficient_funds": "INSUFFICIENT FUNDS",
		"entry_fmt": "ENTRY %s",
		"buy_btn": "LONG/\nBUY",
		"short_btn": "SHORT/\nSELL",
		"sell_close_btn": "SELL/\nCLOSE",
		"cover_close_btn": "COVER/\nCLOSE",
		"lock_turn_btn": "LOCK\nTURN",
		"order_failed": "Order failed",
		"waiting_rival": "WAITING FOR RIVAL...",
		"pos_flat": "FLAT",
		"pos_long": "LONG",
		"pos_short": "SHORT",
		"final_turn_fmt": "FINAL TURN %d/%d",
		"match_complete": "MATCH COMPLETE!",
		"victory_banner": "VICTORY!",
		"defeat_banner": "DEFEAT",
		"calculating_scorecard": "Calculating final scorecard...",
		"sig_sma_above": "SMA: ABOVE ↑",
		"sig_sma_below": "SMA: BELOW ↓",
		"sig_rsi_overbought_fmt": "RSI: OVERBOUGHT (%d)",
		"sig_rsi_oversold_fmt": "RSI: OVERSOLD (%d)",
		"sig_bb_upper": "BB: UPPER BAND",
		"sig_bb_lower": "BB: LOWER BAND",
		"sig_macd_bull": "MACD: BULLISH ↑",
		"sig_macd_bear": "MACD: BEARISH ↓",

		# Duel Result
		"roi": "ROI",
		"max_drawdown": "MAX DRAWDOWN",
		"sharpe_ratio": "SHARPE RATIO",
		"rewards": "REWARDS:",
		"rewards_fmt": "+%d XP | +%d COINS",
		"lvl_pct_fmt": "LVL %d: %d%%",
		"play_again_btn": "PLAY\nAGAIN",
		"lobby": "LOBBY",
	},
	"zh_CN": {
		# Common
		"lvl_fmt": "等级 %d",
		"on": "开",
		"off": "关",
		"save": "保存",
		"cancel": "取消",
		"close": "关闭",
		"save_and_close": "保存并关闭",
		"back": "返回",
		"coming_soon": "即将在下次更新中推出。",
		"private_room": "私人房间",
		"private_room_btn": "私人\n房间",
		"shop": "商店",
		"stats": "战绩",
		"duel": "对决",
		"ranks": "排行",
		"vs_ai": "人机",
		"online": "在线",
		"offline": "离线",

		# Main Lobby & Modals
		"search_title": "匹配中",
		"search_sub": "正在排位队列中寻找\n实力相当的对手...",
		"search_timer_fmt": "已等待 %ds  |  %ds 后匹配 AI",
		"stats_title": "最近对决",
		"stats_loading": "正在加载最近对决...",
		"stats_empty": "暂无已完成对决。",
		"ranks_title": "排行榜",
		"ranks_loading": "正在加载顶尖交易员...",
		"ranks_empty": "暂无排行数据。",
		"profile_title": "编辑资料",
		"display_name": "昵称",
		"profile_image": "头像",
		"avatar_bull": "多头牛",
		"avatar_bear": "空头熊",
		"err_name_short": "昵称至少需要 2 个字符。",
		"err_profile_update": "无法更新资料。",
		"settings_title": "设置",
		"backend_fmt": "后端: %s",
		"login_register": "登录 / 注册",
		"log_out": "退出登录",
		"api_url": "API 地址",
		"version_fmt": "版本 v%s",
		"sfx_fmt": "音效: %s",
		"music_fmt": "音乐: %s",
		"language": "语言",
		"login": "登录",
		"register": "注册",
		"username": "用户名",
		"username_placeholder": "例如: BullTrader",
		"email": "邮箱",
		"password": "密码",
		"password_placeholder": "至少 8 位字符",
		"create_account": "创建账号",
		"sign_in": "立即登录",
		"continue_google": "使用 Google 登录",
		"err_email_pass": "请输入邮箱和密码。",
		"err_auth_failed": "认证失败。",
		"err_enter_username": "请输入用户名。",
		"google_ready": "Google 登录已就绪。",
		"tier_basement_garage": "地下车库\n新星",
		"tier_basement_garage_inline": "地下车库新星",
		"tier_exchange_floor": "交易所\n大厅",
		"tier_exchange_floor_inline": "交易所大厅",

		# Matchmaking VS
		"match_word": "匹配",
		"found_word": "成功!",
		"arena_fmt": "竞技场: %s",
		"player_1": "玩家 1",
		"ready": "准备",
		"ready_exclaim": "已准备!",
		"not_ready": "未准备",
		"preparing_charts_fmt": "准备K线图中...  %d",
		"waiting_for_rival": "等待对手准备...",
		"rival_ready_tap": "对手已准备！请点击准备",
		"tap_ready_start": "点击准备开始",

		# Duel Prep
		"phase_preparation": "准备阶段",
		"asset_label": "标的",
		"asset_title_fmt": "%s - 标的 %d/%d",
		"cv_fmt": "波动率: %.3f (%s)",
		"cv_valid": "有效",
		"cv_too_flat": "太平坦",
		"cv_err_all_fmt": "全部 4 张图表波动率需 >= %.2f！",
		"chart_too_flat": "图表波动太平坦！",
		"waiting_rival_charts": "等待对手锁定图表...",
		"status_ready": "就绪",
		"status_flat": "平坦",
		"validation_chips_dock": "图表校验状态",
		"preset_templates_rail": "预设走势模板",
		"preset_bull_run": "牛市",
		"preset_crash": "暴跌",
		"preset_sawtooth": "震荡",
		"preset_reversal": "反转",
		"reset": "重置",
		"lock_charts": "锁定图表",

		# Duel Board
		"phase_turn_fmt": "回合 %d/%d",
		"price": "价格",
		"chg_24h": "24H 涨跌",
		"capital_allocation": "仓位分配",
		"cash_fmt": "可用资金: %s",
		"insufficient_funds": "资金不足",
		"entry_fmt": "入场 %s",
		"buy_btn": "做多/\n买入",
		"short_btn": "做空/\n卖出",
		"sell_close_btn": "卖出/\n平仓",
		"cover_close_btn": "平仓/\n买入",
		"lock_turn_btn": "锁定\n回合",
		"order_failed": "下单失败",
		"waiting_rival": "等待对手...",
		"pos_flat": "空仓",
		"pos_long": "做多",
		"pos_short": "做空",
		"final_turn_fmt": "最终回合 %d/%d",
		"match_complete": "对决结束!",
		"victory_banner": "胜利!",
		"defeat_banner": "失败",
		"calculating_scorecard": "正在结算最终成绩...",
		"sig_sma_above": "SMA: 上方 ↑",
		"sig_sma_below": "SMA: 下方 ↓",
		"sig_rsi_overbought_fmt": "RSI: 超买 (%d)",
		"sig_rsi_oversold_fmt": "RSI: 超卖 (%d)",
		"sig_bb_upper": "布林: 上轨",
		"sig_bb_lower": "布林: 下轨",
		"sig_macd_bull": "MACD: 看涨 ↑",
		"sig_macd_bear": "MACD: 看跌 ↓",

		# Duel Result
		"roi": "收益率",
		"max_drawdown": "最大回撤",
		"sharpe_ratio": "夏普比率",
		"rewards": "奖励:",
		"rewards_fmt": "+%d 经验 | +%d 金币",
		"lvl_pct_fmt": "等级 %d: %d%%",
		"play_again_btn": "再来\n一局",
		"lobby": "大厅",
	},
	"zh_TW": {
		# Common
		"lvl_fmt": "等級 %d",
		"on": "開",
		"off": "關",
		"save": "儲存",
		"cancel": "取消",
		"close": "關閉",
		"save_and_close": "儲存並關閉",
		"back": "返回",
		"coming_soon": "即將在下次更新中推出。",
		"private_room": "私人房間",
		"private_room_btn": "私人\n房間",
		"shop": "商店",
		"stats": "戰績",
		"duel": "對決",
		"ranks": "排行",
		"vs_ai": "人機",
		"online": "線上",
		"offline": "離線",

		# Main Lobby & Modals
		"search_title": "配對中",
		"search_sub": "正在排位佇列中尋找\n實力相當的對手...",
		"search_timer_fmt": "已等待 %ds  |  %ds 後配對 AI",
		"stats_title": "最近對決",
		"stats_loading": "正在載入最近對決...",
		"stats_empty": "暫無已完成對決。",
		"ranks_title": "排行榜",
		"ranks_loading": "正在載入頂尖交易員...",
		"ranks_empty": "暫無排行資料。",
		"profile_title": "編輯資料",
		"display_name": "暱稱",
		"profile_image": "頭像",
		"avatar_bull": "多頭牛",
		"avatar_bear": "空頭熊",
		"err_name_short": "暱稱至少需要 2 個字元。",
		"err_profile_update": "無法更新資料。",
		"settings_title": "設定",
		"backend_fmt": "後端: %s",
		"login_register": "登入 / 註冊",
		"log_out": "登出",
		"api_url": "API 位址",
		"version_fmt": "版本 v%s",
		"sfx_fmt": "音效: %s",
		"music_fmt": "音樂: %s",
		"language": "語言",
		"login": "登入",
		"register": "註冊",
		"username": "使用者名稱",
		"username_placeholder": "例如: BullTrader",
		"email": "電子郵件",
		"password": "密碼",
		"password_placeholder": "至少 8 位字元",
		"create_account": "建立帳號",
		"sign_in": "立即登入",
		"continue_google": "使用 Google 登入",
		"err_email_pass": "請輸入電子郵件與密碼。",
		"err_auth_failed": "驗證失敗。",
		"err_enter_username": "請輸入使用者名稱。",
		"google_ready": "Google 登入已就緒。",
		"tier_basement_garage": "地下車庫\n新星",
		"tier_basement_garage_inline": "地下車庫新星",
		"tier_exchange_floor": "交易所\n大廳",
		"tier_exchange_floor_inline": "交易所大廳",

		# Matchmaking VS
		"match_word": "配對",
		"found_word": "成功!",
		"arena_fmt": "競技場: %s",
		"player_1": "玩家 1",
		"ready": "準備",
		"ready_exclaim": "已準備!",
		"not_ready": "未準備",
		"preparing_charts_fmt": "準備K線圖中...  %d",
		"waiting_for_rival": "等待對手準備...",
		"rival_ready_tap": "對手已準備！請點擊準備",
		"tap_ready_start": "點擊準備開始",

		# Duel Prep
		"phase_preparation": "準備階段",
		"asset_label": "標的",
		"asset_title_fmt": "%s - 標的 %d/%d",
		"cv_fmt": "波動率: %.3f (%s)",
		"cv_valid": "有效",
		"cv_too_flat": "太平坦",
		"cv_err_all_fmt": "全部 4 張圖表波動率需 >= %.2f！",
		"chart_too_flat": "圖表波動太平坦！",
		"waiting_rival_charts": "等待對手鎖定圖表...",
		"status_ready": "就緒",
		"status_flat": "平坦",
		"validation_chips_dock": "圖表校驗狀態",
		"preset_templates_rail": "預設走勢範本",
		"preset_bull_run": "牛市",
		"preset_crash": "暴跌",
		"preset_sawtooth": "震盪",
		"preset_reversal": "反轉",
		"reset": "重置",
		"lock_charts": "鎖定圖表",

		# Duel Board
		"phase_turn_fmt": "回合 %d/%d",
		"price": "價格",
		"chg_24h": "24H 漲跌",
		"capital_allocation": "倉位分配",
		"cash_fmt": "可用資金: %s",
		"insufficient_funds": "資金不足",
		"entry_fmt": "入場 %s",
		"buy_btn": "做多/\n買入",
		"short_btn": "做空/\n賣出",
		"sell_close_btn": "賣出/\n平倉",
		"cover_close_btn": "平倉/\n買入",
		"lock_turn_btn": "鎖定\n回合",
		"order_failed": "下單失敗",
		"waiting_rival": "等待對手...",
		"pos_flat": "空倉",
		"pos_long": "做多",
		"pos_short": "做空",
		"final_turn_fmt": "最終回合 %d/%d",
		"match_complete": "對決結束!",
		"victory_banner": "勝利!",
		"defeat_banner": "失敗",
		"calculating_scorecard": "正在結算最終成績...",
		"sig_sma_above": "SMA: 上方 ↑",
		"sig_sma_below": "SMA: 下方 ↓",
		"sig_rsi_overbought_fmt": "RSI: 超買 (%d)",
		"sig_rsi_oversold_fmt": "RSI: 超賣 (%d)",
		"sig_bb_upper": "布林: 上軌",
		"sig_bb_lower": "布林: 下軌",
		"sig_macd_bull": "MACD: 看漲 ↑",
		"sig_macd_bear": "MACD: 看跌 ↓",

		# Duel Result
		"roi": "收益率",
		"max_drawdown": "最大回撤",
		"sharpe_ratio": "夏普比率",
		"rewards": "獎勵:",
		"rewards_fmt": "+%d 經驗 | +%d 金幣",
		"lvl_pct_fmt": "等級 %d: %d%%",
		"play_again_btn": "再來\n一局",
		"lobby": "大廳",
	},
}

var current_locale: String = "en"


func _ready() -> void:
	_load_locale()


func _load_locale() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		var saved := str(cfg.get_value("ui", "locale", "en"))
		if saved in SUPPORTED_LOCALES:
			current_locale = saved
			return
	current_locale = "en"


func set_locale(new_locale: String) -> void:
	if not (new_locale in SUPPORTED_LOCALES):
		return
	if current_locale == new_locale:
		return
	current_locale = new_locale
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("ui", "locale", current_locale)
	cfg.save(SETTINGS_PATH)
	locale_changed.emit(current_locale)


func locale_display_name(code: String) -> String:
	return str(LOCALE_LABELS.get(code, code))


func t(key: String, fallback: String = "") -> String:
	var table: Dictionary = TRANSLATIONS.get(current_locale, TRANSLATIONS["en"])
	if table.has(key):
		return str(table[key])
	var en_table: Dictionary = TRANSLATIONS["en"]
	if en_table.has(key):
		return str(en_table[key])
	return fallback if not fallback.is_empty() else key


func tf(key: String, args: Array) -> String:
	var pattern := t(key)
	return pattern % args


func localize_tier(raw_tier: String, multiline: bool = false) -> String:
	var upper := raw_tier.strip_edges().to_upper().replace("\n", " ")
	if upper.contains("BASEMENT"):
		return t("tier_basement_garage" if multiline else "tier_basement_garage_inline")
	if upper.contains("EXCHANGE"):
		return t("tier_exchange_floor" if multiline else "tier_exchange_floor_inline")
	return raw_tier.replace(" ", "\n") if multiline else raw_tier
