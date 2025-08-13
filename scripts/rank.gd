class_name Rank

const S = rank.S
const A = rank.A
const B = rank.B
const C = rank.C
const D = rank.D
const E = rank.E
const F = rank.F

enum rank {
	S,
	A,
	B,
	C,
	D,
	E,
	F,
}


static func color(r: rank) -> Color:
	var res := Color.WHITE
	match r:
		S:
			res = Color.YELLOW
		A:
			res = Color.GREEN
		B:
			res = Color.RED
		C:
			res = Color.BLUE
		D:
			res = Color.ORANGE
		E:
			res = Color.SEASHELL
		F:
			res = Color.GRAY
	return res


static func string(r: rank) -> String:
	var res := "invalid"
	match r:
		S:
			res = "S"
		A:
			res = "A"
		B:
			res = "B"
		C:
			res = "C"
		D:
			res = "D"
		E:
			res = "E"
		F:
			res = "F"
	return res
