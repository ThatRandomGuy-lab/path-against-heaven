// M0.3 runtime test: tags, variables, externals, adult guard
EXTERNAL give(item)
EXTERNAL adult_ok(a, b)
EXTERNAL npc_pick(role)

VAR realm = 1
VAR karma = 0
VAR toggle18 = false

=== start ===
# id: m0_test
# region: qinghe
# weight: 10
The well at the edge of Qinghe village is dry, but something black glints at its bottom.
~ temp who = npc_pick("elder")
Old {who} watches you from the gate.
* [Climb down] -> climb
* {realm >= 2} [Leap down with qi] -> climb
* [Walk away]
    ~ karma = karma + 0
    You leave it. Some fortunes wait.
    -> END

=== climb ===
~ give("black_stone")
You close your hand around a stone colder than winter. # cg: well_stone
-> guard_test

=== guard_test ===
{ adult_ok(25, 26) && toggle18:
    [adult branch reached]
- else:
    [adult branch blocked]
}
-> END
