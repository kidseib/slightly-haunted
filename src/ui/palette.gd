class_name Palette
## One palette for the whole app. Bright candy base so a five year old is
## delighted; deep plum ink and a violet accent so a ten year old reads it as
## softly spooky rather than babyish.

const INK := Color("#211a2e")
const INK_SOFT := Color("#4b4066")
const PAPER := Color("#fff6ec")
const CARD := Color("#ffffff")
const CREAM := Color("#ffedd8")
const SOFT := Color("#efe6ff")
const VIOLET := Color("#8b6cf0")
const VIOLET_DEEP := Color("#5d43b8")
const MINT := Color("#7ee0c2")

const CANDY := [
	Color("#ff8fb1"),
	Color("#ffd166"),
	Color("#7ee0c2"),
	Color("#9fc7ff"),
	Color("#c49bff"),
	Color("#c9f26b"),
	Color("#ffb057"),
	Color("#ff6b6b"),
]

static func candy(index: int) -> Color:
	return CANDY[posmod(index, CANDY.size())]

static func ink_alpha(alpha: float) -> Color:
	var c := INK
	c.a = alpha
	return c
