class_name CandleRow
extends RefCounted
## areas: town combat
## The order the seven candles are lit in (the mage's exercise, candles.gd): three of them,
## then the same and one more each time they have all been lit again, to seven.

const FIRST := 3
const ALL := 7

var order: Array[int] = []
var long := FIRST
## How many of the row are lit again, and how many wrong ones were.
var at := 0
var slips := 0


func _init() -> void:
	order.assign(range(ALL))
	order.shuffle()


## The row as it is shown now.
func row() -> Array[int]:
	return order.slice(0, long)


## Candle `which` lit: whether it was its turn.
func light(which: int) -> bool:
	if which != order[at]:
		slips += 1
		return false
	at += 1
	return true


func whole() -> bool:
	return at == long


## One more in the row; false when all seven are in it.
func grow() -> bool:
	if long == ALL:
		return false
	long += 1
	at = 0
	return true


## How well it was remembered (Afternoons' grades).
func grade() -> int:
	return Afternoons.SUPERB if slips <= 1 else Afternoons.GOOD if slips <= 5 else Afternoons.POOR
