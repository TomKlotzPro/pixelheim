class_name JournalPage
extends RefCounted
## areas: quest
## A page of the journal, and what it answers for itself; the ribbons, the keys and
## the layers are the screen's. A new one is a script that extends this, with its id
## in JournalScreen's TABS, itself in `made`, and its ribbon's word in TAB_NAMES, or,
## the row of ribbons being full, the page it goes over in OVER and what E says on the
## way to it in TURNS_TO; its pictures and where they stand are tools/journal_art.py's.
## What never changes goes on journal.content, what is chosen among on `listed`, its
## mark on `lit`, what is said of it on `about`.

var journal: JournalScreen


func _init(of: JournalScreen) -> void:
	journal = of


## Whether this hero has it.
func there() -> bool:
	return true


## Lays the page out; what it chooses among, or counts its leaves by, in journal.pages.
func fill() -> void:
	pass


## How many there are to choose among.
func count() -> int:
	return journal.pages.size()


## The one W (`by` -1) or S (1) goes to from the chosen one, `held` down or not: a held
## key stops at the end. -1 on a page whose leaves they turn instead.
func goes_to(by: int, _held: bool) -> int:
	return clampi(journal.selected + by, 0, count() - 1)


## The one chosen now (journal.selected), marked and told.
func show_chosen() -> void:
	pass


func leaves() -> int:
	return 1


## The leaf `by` from the one that lies open.
func turn(by: int) -> void:
	journal.leaf = clampi(journal.leaf + by, 0, leaves() - 1)
	show_leaf()


## The leaf that lies open (journal.leaf).
func show_leaf() -> void:
	pass


## What E does now: what it says at the foot of the book ("{key:interact}  follow") and
## the call; [] for nothing.
func use() -> Array:
	return []
