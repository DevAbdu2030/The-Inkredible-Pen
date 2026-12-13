extends Node

enum effects_types {
	NOTHING,
	POISON,
	FIRE,
	SLOWNESS,
	EXPLOSIVE,
	VENOM,
}

const blue : Color = Color("2d3d71ff")
const green : Color = Color("006a52ff")
const red : Color = Color("a3383aff")
const yellow : Color = Color("f6af2fff")
const orange : Color = Color("ec7c40ff")
const purple : Color = Color("5c446cff")

var ink_left: Dictionary[String,float] = {
	"blue": 40,
	"yellow": 30,
	"red": 20,
	"green": 35,
	"purple": 30,
	"orange": 25,
}

var ink_max: Dictionary[String,float] = {
	"blue": 40,
	"yellow": 30,
	"red": 20,
	"green": 35,
	"purple": 30,
	"orange": 25,
}

const brush_sizes: Dictionary[String,float] = {
	"small": 0.16,
	"medium": 0.32,
	"big": 0.64,
}

var blobs_count : int = 0

var current_ink : String = "blue"
var current_brush_size : String = "medium"
