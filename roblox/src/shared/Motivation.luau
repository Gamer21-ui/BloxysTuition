--!strict
-- Messages from the Book of Knowledge and Comeback (the floating book at the hub). Touching its light shows one,
-- chosen at random. Edit freely: keep each one short (under 120 characters), with no links or site names.
-- They give no coins or tokens.
local Motivation = {}

Motivation.Title = "Book of Knowledge and Comeback"
Motivation.Cooldown = 8 -- seconds between messages for one player

Motivation.Messages = {
	"Every hero started at zero. Today's revision is your first step up.",
	"Zero to hero starts with one more question answered.",
	"Small steps every day add up to a big comeback.",
	"Mistakes are practice with a lesson inside. Keep going!",
	"Ten minutes of revision today is a mark you keep on exam day.",
	"Theory is the map. Using it in real life is the journey.",
	"Every topic you learn is a tool you'll use one day, at school and beyond.",
	"Your comeback is built one lesson at a time, just like your school.",
	"Learning can be fun. Play hard, study smart.",
	"Exams test what you practise. Practise a little every day.",
	"Stuck on a topic? That's exactly where you grow.",
	"Being behind isn't the end. It's the start of your comeback story.",
	"Ask questions. Every answer makes you stronger.",
	"Use what you learn: maths when shopping, science when cooking, English in every chat.",
	"Hard work today, a happy results day tomorrow.",
	"What you learn stays with you for life.",
	"You've got this. One page, one question, one step at a time.",
	"Rest when you need to, but don't quit. Heroes take breaks too.",
	"The more you understand, the more fun the world gets.",
	"Turn \"I can't\" into \"I can't yet\". Then keep learning.",
	"Passing your exams is a level-up. Keep collecting XP!",
	"Learn it, try it, use it. That's how theory turns into skill.",
}

-- Written on the pages that flip past when nobody's notes are available (the website doesn't send notes yet;
-- test mode uses fake notes instead). Short study snippets, any subject.
Motivation.Doodles = {
	"a² + b² = c²",
	"Photosynthesis: light + water + CO2 -> glucose + oxygen",
	"speed = distance / time",
	"Mitochondria: where respiration happens",
	"x² - 9 = (x - 3)(x + 3)",
	"A noun names it, a verb does it",
	"Area of a circle = πr²",
	"H2O: two hydrogen, one oxygen",
	"Force = mass × acceleration",
	"Their / there / they're",
	"Angles in a triangle add up to 180°",
	"Plan, draft, check, then hand in",
}

Motivation.PageCount = 5 -- pages flipped through before the message
Motivation.NoteMax = 140 -- longest note written on a page (characters)

-- a random message index, never the same as `last` when there's a choice
function Motivation.pick(last: number?, rng: Random?): number
	local n = #Motivation.Messages
	if n <= 1 then
		return 1
	end
	local r = rng or Random.new()
	local i = r:NextInteger(1, n - 1)
	if last and i >= last then
		i += 1
	elseif not last then
		i = r:NextInteger(1, n)
	end
	return i
end

return Motivation
