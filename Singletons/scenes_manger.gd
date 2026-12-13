extends Node

var HIT : PackedScene = load("uid://ft2bdoy2745a")
var ENEMY_DIE : PackedScene = load("uid://cedat8ba3bdhr")
var ENEMY : PackedScene = load("uid://mojg34dby3gw")
var MAIN_MENU : PackedScene = load("uid://bbg7c6tc36rq1")


var levels : Dictionary[String,PackedScene] = {
	"level1": load("uid://6n1214c35mu4"),
	"level2": load("uid://bk1vh0oryyo7r"),
	"level3": load("uid://db0f0psquuhsi"),
	"level4": load("uid://oo8wbprhwm7l"),
	"level5": load("uid://p1fsv1pcwon4"),
	"level6": load("uid://cjjrnbxdgfgsy"),
	"level7": load("uid://c6f81irp7fn2y"),
	"level8": load("uid://oy1cs2740yuu"),
	"level9": load("uid://dkrfc3o8p8b1c"),
	"level10": load("uid://hn7t8bsy7o35"),
	"level11": load("uid://b718ihhvt0m70"),
}

var blobs : Dictionary[String,PackedScene] = {
	"blue": load("uid://d20sehblhd1r"),
	"green": load("uid://djmry7iqp62fv"),
	"red": load("uid://nm2rky1julq3"),
	"yellow": load("uid://b000dsces728g"),
	"orange": load("uid://cjcbf5dkgf08w"),
	"purple": load("uid://bujpjmty3dsmp")
}
