extends RefCounted

const TAG = "losers-pick/1"
const LIMIT = 600
const REVEAL = 36
const BOT_DELAY = 84
const OPENING = [1, 4, 5]
const CONFIRM = 16  # Jump in the existing ten-bit input stream.

var active = false
var picker = -1
var departed = 0
var cards = []
var cursor = 0
var ticks = 0
var chosen = 0
var reveal = 0


func clear():
	picker = -1
	departed = 0
	cards = []
	cursor = 0
	ticks = 0
	chosen = 0
	reveal = 0


func eliminated(seat):
	if active and picker < 0:
		picker = seat


func eligible(s, card):
	return card in s.party.pool and card > 0 and card < s.party.MODES.size() and (
		card != 3 or s.combat.available(s.Combat.BLADE)
	)


# One Shot removes every pickup. A spent pistol is still a live throw,
# and the last projectile must resolve before we can call a draw.
func out_of_shots(s):
	if not active or s.party.glitch != 4 or not s.shots.is_empty() or not s.loot.is_empty():
		return false
	for p in s.players:
		if p.alive and p.gun >= 0 and (p.ammo > 0 or s.combat.enabled("Throw")):
			return false
	return true


func offer(s):
	if not active or picker < 0 or s.practice or s.champion() >= 0 or departed & (1 << picker):
		return false
	var pool = []
	for card in range(1, s.party.MODES.size()):
		if eligible(s, card):
			pool.append(card)
	if pool.is_empty():
		return false
	# Introduce the three simplest rules first. Later hands sample without replacement.
	if s.round_no == 1:
		for card in OPENING:
			if card in pool:
				cards.append(card)
				pool.erase(card)
	while cards.size() < 3 and not pool.is_empty():
		cards.append(pool.pop_at(s.rng.randi_range(0, pool.size() - 1)))
	ticks = LIMIT
	return true


# Commands carry an absolute one-based slot so retransmission cannot advance twice.
# Resolve the final legal input before spending the last tick.
func advance(s, command, bot):
	if departed & (1 << picker):
		chosen = 0
		return true
	if reveal > 0:
		reveal -= 1
		return reveal == 0
	if bot:
		command = 0
		if ticks == LIMIT - BOT_DELAY:
			command = CONFIRM | s.rng.randi_range(1, cards.size())
	var slot = (command & ~CONFIRM) - 1
	if slot >= 0 and slot < cards.size():
		cursor = slot
		if command & CONFIRM and eligible(s, cards[slot]):
			chosen = cards[slot]
			reveal = REVEAL
			return false
	ticks -= 1
	return ticks <= 0


func take(s):
	var card = chosen if chosen and eligible(s, chosen) else 0
	clear()
	return card


func snapshot():
	if not active:
		return []
	return [picker, cards.duplicate(), cursor, ticks, chosen, reveal]


func restore(row):
	active = not row.is_empty()
	if not active:
		clear()
		return
	picker = row[0]
	cards = row[1].duplicate()
	cursor = row[2]
	ticks = row[3]
	chosen = row[4]
	reveal = row[5]


static func valid(row, count, mode):
	if not row is Array:
		return false
	if mode == "lobby":
		return row.is_empty()
	if count < 2 or count > 4 or row.size() != 6 or not row[1] is Array:
		return false
	for i in [0, 2, 3, 4, 5]:
		if not row[i] is int:
			return false
	if row[0] < -1 or row[0] >= count:
		return false
	if mode != "pick":
		return row[1].is_empty() and row[2] == 0 and row[3] == 0 and row[4] == 0 and row[5] == 0
	if row[0] < 0 or row[1].size() > 3 or row[2] < 0 or row[2] >= row[1].size():
		return false
	for card in row[1]:
		if not card is int or card < 1 or card > 6 or row[1].count(card) != 1:
			return false
	if row[3] < 1 or row[3] > LIMIT or row[5] < 0 or row[5] > REVEAL:
		return false
	return row[4] == (row[1][row[2]] if row[5] else 0)
