class_name CityLaw
extends RefCounted
## DESIGN/28 d: what the law of Qinghe City does about your bad name (infamy), and the city's jobs that mend it.
## Under 30 nothing · 30 stares and prices +10% · 60 a fine at the gate · 100 the guards want to arrest you.
## State: world.law = {free: day until which the gate lets you pass, jobs: {id: day it is offered again}}.

const PLACE := "qinghe_city"
const STARE := 30.0
const FINE := 60.0
const ARREST := 100.0
const MARKUP := 1.1
const CELL_DAYS := 60.0
const CELL_INFAMY := 40.0
const FIGHT_INFAMY := 15.0
## How long the gate leaves you alone, by how it went.
const FREE := {"paid": 60.0, "double": 60.0, "caught": 60.0, "talked": 30.0, "won": 30.0, "slipped": 20.0, "cells": 0.0, "fled": 0.0}
const JOB_AGAIN := 30.0
## The city's work: name, what it takes, pay in spirit stones, how much infamy it mends, its event.
const JOBS := {
	"watch": {"name": "Ten nights on the wall", "pay": 10, "infamy": 5.0, "event": "city_watch"},
	"road": {"name": "Clear the river road of robbers (a fight)", "pay": 30, "infamy": 10.0, "event": "city_road"},
	"wall": {"name": "Mend the river wall, twenty days, without pay", "pay": 0, "infamy": 15.0, "event": "city_wall"},
}
## The tavern and the harbour deal with everybody.
const WARM := ["taverner", "storyteller", "guildmaster", "accountant", "innkeeper", "cook", "harbourmaster", "boatbuilder", "fishseller", "foreman", "pilot"]
const COLD := {
	"kind": "\"I... I have to go. Please forgive me.\" There is naked fear in this friendly face.",
	"gruff": "\"I have nothing to say to you.\" A hard look, and then you see only a broad back.",
	"nosy": "For once there are no questions. \"I have heard what you did,\" somebody whispers, and moves away from you.",
	"shy": "They see you, turn pale, and hurry away to the other end of the street.",
	"merry": "The laughter stops at once when you come near. Everybody looks at the ground until you have gone past.",
	"proud": "\"I know your name, and I know what people say about you. I do not wish to be seen with you.\"",
}

static func data(l: Life) -> Dictionary:
	if not l.world.has("law"):
		l.world["law"] = {"free": 0.0, "jobs": {}}
	return l.world.law

static func level(l: Life) -> int:
	return 3 if l.c.infamy >= ARREST else (2 if l.c.infamy >= FINE else (1 if l.c.infamy >= STARE else 0))

## Shopkeepers of the city ask a tenth more from somebody with a bad name.
static func markup(l: Life, store: String) -> float:
	return MARKUP if store == "qinghe" and level(l) > 0 else 1.0

static func cold(l: Life, p: Dictionary) -> bool:
	return l.c.location == PLACE and level(l) > 0 and not p.role in WARM and Wishes.friend(l, p) == 0   # a friend stays a friend

static func fine(l: Life) -> int:
	return roundi(l.c.infamy)

## Coming through the gate: the event that waits for you there, or "".
static func at_gate(l: Life) -> String:
	if l.c.location != PLACE or level(l) < 2 or l.c.day < float(data(l).free):
		return ""
	return "city_arrest" if level(l) == 3 else "city_fine"

static func _pay(l: Life, n: int) -> int:
	var got := mini(n, l.c.spirit_stones)
	l.c.spirit_stones -= got
	return got

## How it went at the gate. Returns what happened, in one line.
static func gate_end(l: Life, how: String) -> String:
	var out := ""
	match how:
		"paid": out = "You pay %d spirit stones." % _pay(l, fine(l))
		"caught": out = "You pay %d spirit stones: half as much again, for the trouble." % _pay(l, roundi(fine(l) * 1.5))
		"double": out = "You pay %d spirit stones." % _pay(l, fine(l) * 2)
		"won":
			Demonic.add_infamy(l, FIGHT_INFAMY)
			l.c.add_log("Beat the gate guard of Qinghe City in the open street.", true)
			out = "Infamy +%d." % roundi(FIGHT_INFAMY)
		"cells":
			var took := _pay(l, l.c.spirit_stones / 2)
			l.c.infamy = maxf(0.0, l.c.infamy - CELL_INFAMY)
			l.c.add_log("Sat %d days in the cells of Qinghe City." % roundi(CELL_DAYS), true)
			l.pass_time(CELL_DAYS)
			out = "%d days in the cells. The city keeps %d spirit stones. Infamy −%d." % [roundi(CELL_DAYS), took, roundi(CELL_INFAMY)]
	data(l).free = l.c.day + float(FREE[how])
	return out

# ---------------------------------------------------------------- work for the city
static func job_wait(l: Life, id: String) -> int:
	return maxi(0, ceili(float(data(l).jobs.get(id, 0.0)) - l.c.day))

## Take the work: its event, or "" if it is not offered now.
static func job_start(l: Life, id: String) -> String:
	if job_wait(l, id) > 0:
		return ""
	data(l).jobs[id] = l.c.day + JOB_AGAIN
	return String(JOBS[id].event)

static func job_text(l: Life, id: String) -> String:
	var j: Dictionary = JOBS[id]
	var gets := []
	if int(j.pay) > 0:
		gets.append("%d spirit stones" % int(j.pay))
	if l.c.infamy > 0.0:
		gets.append("infamy −%d" % roundi(minf(float(j.infamy), ceilf(l.c.infamy))))
	elif gets.is_empty():
		gets.append("the city's thanks")
	return "%s: %s" % [j.name, ", ".join(gets)]

static func job_done(l: Life, id: String) -> String:
	var j: Dictionary = JOBS[id]
	var less := minf(float(j.infamy), l.c.infamy)
	l.c.infamy -= less
	l.c.spirit_stones += int(j.pay)
	l.c.add_log("Worked for Qinghe City: %s." % String(j.name).to_lower().get_slice(",", 0).get_slice(" (", 0))
	var out := []
	if int(j.pay) > 0:
		out.append("Spirit stones +%d." % int(j.pay))
	if less > 0.0:
		out.append("Infamy −%d." % roundi(less))
	return "The clerk writes your work into the book and thanks you. " + " ".join(out)

## What the city thinks of you, for the City Lord's Hall.
static func standing(l: Life) -> String:
	var n := fine(l)
	var free := ceili(float(data(l).free) - l.c.day)
	match level(l):
		0: return "The clerk looks for your name in the black book and does not find it." if n < 1 else "Your name stands in the black book, but only in small writing (infamy %d). Nobody has asked about you yet." % n
		1: return "People know your name here (infamy %d). They stare at you and whisper, and the shops ask a tenth more." % n
		2: return "Your name is on the list at the gate (infamy %d). %s" % [n, ("You have paid, and the gate lets you pass for %d more days." % free) if free > 0 else "The next time that you come through it, the guards will demand %d spirit stones." % n]
	return "Your picture hangs in the guardroom (infamy %d). %s" % [n, ("For %d more days the guards will look the other way." % free) if free > 0 else "The next time that you come through the gate, the guards will try to arrest you."]
