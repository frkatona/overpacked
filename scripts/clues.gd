class_name Clues
## The mystery, a line for every round, and which colours the valley wears. Every fifth round is the Wardrobe's.

const LINES := ["The last train left in 1961. So who keeps cleaning the rails?", "Every bag has the same handwriting on its tag.", "The clerk says nobody has ever collected anything. The clerk is lying.", "One suitcase is full of hats. All of them fit you.", "You left without your coat. I have kept it warm.",
	"The Wardrobe had a ticket in its pocket. One way, dated tomorrow.", "The telephone rings every night at the same time. It is your voice.", "The office window is painted on. The shadow in it is not.", "The handwriting on the tags is yours.", "You packed them all. You packed it too. Now finish packing."]
const LATER := ["The rails are clean again this morning.", "Somebody has written your name on a tag. The ink is wet.", "The last train is late. It has been late since 1961.", "Nobody here remembers you. They remember your luggage."]
const WON := "It fits. You button it, shut the last lid, sign for all of it, and walk down to meet the train."
const NAMES := ["", "The Wardrobe", "The fitting", "Your coat"]
const WHO := {dummy = "The dummy", stamps = "Mrs. Stamps", loomis = "Mr. Loomis", lion = "The Lion", heads = "Heads", tails = "Tails"}
const LOST := "The bags go back on the shelf. So does your coat."
static func line(n: int) -> String: return LINES[n - 1] if n <= LINES.size() else LATER[(n - LINES.size() - 1) % LATER.size()]
static func scheme(n: int) -> String: return "C" if n % 5 == 0 else "A" if n % 5 < 3 else "B"
