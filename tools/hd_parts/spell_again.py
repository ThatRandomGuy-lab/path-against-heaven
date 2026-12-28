"""Four spells that would not come right in sets.py, asked for in plainer words: takes 10 to 12 of combo_spell_<element>."""
import sets, comfy
W = {"poison": "(one giant venomous green snake head:1.5) with wide open jaws and long fangs, side view facing right, dripping glowing green venom, green poison smoke trail on the left",
     "wind": "(one white crane bird flying:1.5), side view facing right, long beak, wings spread, body wrapped in swirling teal wind, curved wind blades, long teal wind trail on the left",
     "metal": "(one giant golden flying sword wheel:1.4), eight golden chinese swords arranged in a ring, points outward, shining gold metal, golden light trail on the left",
     "light": "(one giant three-legged golden sun crow bird:1.4), side view flying right, bird beak, spread wings of white golden light, white hot core, long golden light trail on the left"}
if __name__ == "__main__":
    base = {j["name"]: j for j in sets.jobs()}; J = []
    for e, t in W.items():
        for k in range(3):
            j = dict(base[f"combo_spell_{e}-0"]); j.update(name=f"combo_spell_{e}-{10 + k}", seed=771000 + 97 * k + len(J), prompt=t + ", glowing, xuanhuan martial technique, dynamic, intricate, compact strong silhouette, fully coloured, fills the picture, whole subject inside the frame, technique effect, (pure black background:1.5)"); j["neg_all"] += ", outline only, line art, logo, emblem, text, letters, human, girl, frame, circle border"; j["front"] = True; J.append(j)
    comfy.run(J); comfy.done()
