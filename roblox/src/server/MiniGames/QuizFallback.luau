--!strict
-- Questions for Quiz Battle when the website has none to give (not linked, or the website can't be reached).
-- General revision basics; `correct` is 0-based and stays on the server. Add or change freely.
export type Q = { id: string, prompt: string, options: { string }, correct: number, explanation: string?, topic: string? }

return {
	{ id = "fb-1", topic = "Maths", prompt = "What is 15% of 80?", options = { "8", "12", "15", "20" }, correct = 1, explanation = "10% is 8 and 5% is 4, so 15% is 12." },
	{ id = "fb-2", topic = "Maths", prompt = "Solve 3x + 5 = 20.", options = { "x = 3", "x = 5", "x = 6", "x = 25/3" }, correct = 1, explanation = "3x = 15, so x = 5." },
	{ id = "fb-3", topic = "Maths", prompt = "What is the gradient of y = 4x - 7?", options = { "-7", "4", "7", "-4" }, correct = 1, explanation = "In y = mx + c the gradient is m = 4." },
	{ id = "fb-4", topic = "Physics", prompt = "Which equation links voltage, current and resistance?", options = { "V = I / R", "V = I × R", "V = R / I", "V = I + R" }, correct = 1, explanation = "Ohm's law: V = I × R." },
	{ id = "fb-5", topic = "Physics", prompt = "What is the unit of power?", options = { "Joule", "Newton", "Watt", "Volt" }, correct = 2, explanation = "Power is measured in watts (joules per second)." },
	{ id = "fb-6", topic = "Chemistry", prompt = "Acid + alkali gives...", options = { "salt + water", "salt + hydrogen", "water + carbon dioxide", "an oxide" }, correct = 0, explanation = "Neutralisation: acid + alkali -> salt + water." },
	{ id = "fb-7", topic = "Chemistry", prompt = "What is the pH of a neutral solution?", options = { "0", "5", "7", "14" }, correct = 2, explanation = "Neutral is pH 7." },
	{ id = "fb-8", topic = "Biology", prompt = "Where does photosynthesis happen in a plant cell?", options = { "Nucleus", "Mitochondria", "Chloroplasts", "Ribosomes" }, correct = 2, explanation = "Chloroplasts hold the chlorophyll." },
	{ id = "fb-9", topic = "Biology", prompt = "What do enzymes do?", options = { "Store energy", "Speed up reactions", "Carry oxygen", "Make DNA" }, correct = 1, explanation = "Enzymes are biological catalysts." },
	{ id = "fb-10", topic = "Computer Science", prompt = "What is 1011 in binary as a denary number?", options = { "9", "10", "11", "13" }, correct = 2, explanation = "8 + 0 + 2 + 1 = 11." },
	{ id = "fb-11", topic = "English", prompt = "Which of these is a simile?", options = { "The wind howled", "Brave as a lion", "Crash! Bang!", "Time is money" }, correct = 1, explanation = "A simile compares using 'as' or 'like'." },
	{ id = "fb-12", topic = "Geography", prompt = "Which process wears rock away by rubbing?", options = { "Abrasion", "Solution", "Deposition", "Transportation" }, correct = 0, explanation = "Abrasion: rocks carried by water scrape the bed and banks." },
} :: { Q }
