class_name CharNames
extends RefCounted
## M1b.2c playtest (DESIGN/15 §12): Chinese names in pinyin, surname first ("Lin Mo": Lin is the surname).

const SURNAMES := ["Li", "Wang", "Zhang", "Liu", "Chen", "Yang", "Huang", "Zhao", "Wu", "Zhou", "Xu", "Sun", "Zhu", "Hu", "Guo",
	"He", "Lin", "Gao", "Luo", "Zheng", "Liang", "Xie", "Song", "Tang", "Han", "Feng", "Deng", "Cheng", "Peng", "Zeng",
	"Xiao", "Tian", "Yuan", "Jiang", "Cai", "Shen", "Lu", "Ye", "Su", "Wei", "Ding", "Ren", "Yao", "Fang", "Shi", "Gu",
	"Meng", "Qin", "Bai", "Mu", "Ning", "Qiu", "Yun", "Chu",
	"Ouyang", "Sima", "Shangguan", "Zhuge", "Murong", "Dongfang", "Nangong", "Ximen", "Situ", "Linghu"]
const MALE := ["Mo", "Chen", "Feng", "Yuan", "Zhe", "Hao", "Ran", "Xuan", "Jin", "Ming", "Yu", "Tian", "Zhan", "Kai", "Rui",
	"Heng", "Ze", "Qingyun", "Changqing", "Wuya", "Zhiyuan", "Jingyu", "Yichen", "Zixuan", "Mingyuan", "Haoran", "Yifeng",
	"Yanzhi", "Chuyang", "Beichen", "Wenyuan", "Anlan", "Cangyun", "Hanzhou", "Lingfeng", "Xingye", "Yunfei", "Jianqiu",
	"Qiuming", "Shaoqing", "Muyun", "Tingzhou"]
const FEMALE := ["Xue", "Ling", "Yue", "Qing", "Ying", "Xin", "Lan", "Rou", "Yan", "Shuang", "Yao", "Zhi", "Ruoxi", "Yuqing",
	"Wanqing", "Yuerong", "Qingxue", "Lingshan", "Mengyao", "Zihan", "Shiyu", "Ruoshui", "Ningshuang", "Jingyi", "Ziyan",
	"Xiaoyu", "Yunxi", "Qingyi", "Suxin", "Anran", "Yifei", "Lingyun", "Bingyi", "Meiyin", "Chuxue", "Hanyan", "Wenxin",
	"Jiayi", "Xiyue", "Qianxue", "Ruyan", "Zhilan"]
## Well-known people of history and fiction: never rolled.
const TAKEN := ["Han Li", "Xiao Yan", "Ye Fan", "Lin Dong", "Tang San", "Wang Lin", "Meng Hao", "Qin Yu", "Shi Hao", "Luo Feng",
	"Chu Feng", "Su Ming", "Mu Chen", "Li Bai", "Zhao Yun", "Liu Bei", "Sun Quan", "Zhou Yu", "Lu Bu", "Yang Guo", "Guo Jing",
	"Huang Rong", "Xie Lian", "Shen Qingqiu", "Sima Yi", "Sima Qian", "Zhuge Liang", "Dongfang Qing", "Linghu Chong",
	"Murong Fu", "Lu Xun", "Zheng He", "Hu Yue"]

## A given name for this gender, other than `not_this`.
static func given_name(gender: String, rng: RandomNumberGenerator, not_this := "") -> String:
	var pool: Array = FEMALE if gender == "female" else MALE
	var g := not_this
	while g == not_this:
		g = String(pool[rng.randi_range(0, pool.size() - 1)])
	return g

## {surname, given}; never a well-known name, and never `current` (the full name you already have).
static func random(gender: String, rng: RandomNumberGenerator, current := "") -> Dictionary:
	while true:
		var surname := String(SURNAMES[rng.randi_range(0, SURNAMES.size() - 1)])
		var given := given_name(gender, rng)
		var full := "%s %s" % [surname, given]
		if full != current and not TAKEN.has(full):
			return {"surname": surname, "given": given}
	return {}
