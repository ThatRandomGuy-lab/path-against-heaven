// DESIGN/28: Qinghe City. The names and numbers of the proud bidder come from Auction (grudge("name"), "item", "fee").

=== auction_grudge ===
# id: auction_grudge
# title: A Bidder Who Cannot Lose
# trigger: service
# weight: 1
# cg: ev_ambush_toll
# kind: ambush
A carriage stands across the road with its curtains drawn. When you come near, {grudge("name")} steps down, still in the robe from the auction hall. Two hired fighters get up from the grass beside the wheels.
"The {grudge("item")}," says {grudge("name")}. "I wanted it, and you knew it. You threw spirit stones at me in front of half the city until I had to sit down."
+ {attr("charm") >= 18} [Give them their face back (Charm 18)]
    You bow, deeper than you have to. In the city, you say, they already tell it differently: you paid far too much, and {grudge("name")} was the only one in the hall wise enough to stop.
    There is a long silence. "They say that?" The curtain moves. "Well. It is only the truth." The carriage makes room for you.
    ~ grudge_end("talked")
    -> END
+ {attr("charm") < 18} [§fate:it depends on your tongue, and yours is not golden§Try to talk your way past]
    ~ temp heard = chance(0.3 + 0.01 * attr("charm"))
    {heard:
        You say that you paid far too much, and that the whole hall knows it. It is not elegant, but it is what {grudge("name")} wants to hear. The carriage makes room for you.
        ~ grudge_end("talked")
        -> END
    - else:
        You say that it was only business. It is the wrong word. {grudge("name")} climbs back into the carriage and pulls the curtain shut. "Then this is business too." # fight: auction_blades
        -> auction_grudge_after
    }
+ {stones >= grudge("fee")} [Pay for the insult: {grudge("fee")} spirit stones]
    {grudge("name")} lets one of the fighters count them, twice. "Now we have both paid too much," the bidder says, almost friendly, and the carriage makes room for you.
    ~ grudge_end("paid")
    -> END
+ {stones < grudge("fee")} [§lock:You need {grudge("fee")} spirit stones§Pay for the insult] -> END
+ [Fight]
    "In front of the whole city," you say, "and I would do it again." {grudge("name")} climbs back into the carriage and pulls the curtain shut. # fight: auction_blades
    -> auction_grudge_after

=== auction_grudge_after ===
{won:
    The carriage is already turning, one wheel in the ditch. For a moment a white face looks out between the curtains. That one will count twice before bidding against you again.
    ~ grudge_end("won")
    ~ log("Beat the hired blades of a bidder you had shamed at the auction.")
- else:
    They do not take the {grudge("item")}. {grudge("name")} has one of them open your pouch and count out exactly {grudge("fee")} spirit stones, or what there is. "For the insult," says the voice behind the curtain.
    ~ grudge_end("lost")
}
-> END
