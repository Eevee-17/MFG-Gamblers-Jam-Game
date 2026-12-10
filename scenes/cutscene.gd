extends Node2D


@export var cutscene: int = 0
@export var cutscene_frame: int = 0

var CUTSCENE_TEXT = [
	[ # start
		[
			"For eternity, there have been tales told about a magical treasure in the vast wilds of Rifforia.",
		],
		[
			"The Legendary Shredder: the guitar that could make you a rockstar within seconds of playing.",
			"Shiny and truly magical, passing limits that no guitar could ever achieve.",
		],
		[
			"In a little village nearby, there is a young spirit, Cithara, an enthusiastic musician, always wanting to venture into the wild world.",
			"Having abandoned the love for guitar long ago, Cithara picks the old thing back up, and is destined to rediscover the love for music and become a rockstar.",
		],
		[
			"And so, Cithara took the guitar and ventured out into the wild, determined to claim that sacred treasure.",
		],
	],
	[ # fake end
		[
			"Cithara did it; the treasure had revealed!",
			"Running to the treasure, the shiny, most golden guitar ever laid eyes upon...",
		],
		[
			"Cithara reaches out, eyes glistening as--",
			"",
		],
	],
	[ # end
		[
			"And so, what remained were the bits and pieces scattered into the wind. The legendary shredder was nothing but a ruse.",
			"The treasure seemed too good to be true--the tale had been faulty.",
		],
		[
			"Cithara takes a look at the guitar in hand, and there, a faint glow starts to appear!",
			"The magic. The true magic was in the guitar all along; it just needed to be shown light throughout love and determination.",
		],
		[
			"Cithara Silverrock, for glory and rock!",
		],
	],
]

var CUTSCENE_TIMING = [
	[ # start
		[
			12.0,
		],
		[
			10.0,
			8.5,
		],
		[
			14.5,
			18.0,
		],
		[
			12.0,
		],
	],
	[ # fake end
		[
			6.0,
			8.5,
		],
		[
			5.5,
			5.0,
		],
	],
	[ # end
		[
			13.0,
			8.5,
		],
		[
			10.5,
			15.0,
		],
		[
			7.0,
		],
	],
]


func _ready() -> void:
	pass


func _process(delta: float) -> void:
	pass
