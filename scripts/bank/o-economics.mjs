// Cambridge O Level Economics 2281 question bank. Fresh questions written in Cambridge style (original, not taken from or copied from past papers).
export default {
  course: "o-economics",
  style: "economics",
  chapters: {
    "1": {
      gaps: "The notes never explain that a straight-line PPC means constant opportunity cost, that moving from inside the curve to the curve has no opportunity cost, or how to tell a movement along a PPC from a shift.",
      quick: `**Must-know definitions**
- **Basic economic problem**: finite (limited) resources cannot meet infinite (unlimited) wants, so choices must be made.
- **Needs vs wants**: needs are things required to survive (food, water, shelter); wants are things people would like to have. Scarcity is about wants.
- **Opportunity cost**: the benefit of the next best alternative given up.
- **PPC**: shows the maximum output combinations of two products when all resources are fully and efficiently used.

**Common mistakes**
- Saying money is a factor of production. Money buys capital; it is not capital.
- Listing several things given up as the opportunity cost. It is only the next best one.
- Thinking a move from a point inside the PPC to a point on it has an opportunity cost. It does not: unused resources are put to work, so more of one good is made without giving up any of the other.
- Drawing a shift when the question is about re-allocating existing resources. Re-allocation is a movement along the curve; only a change in the quantity or quality of resources shifts it.

**Exam technique**
- A bowed-out PPC shows rising opportunity cost; a straight-line PPC shows constant opportunity cost.
- Label PPC axes with the two named products (e.g. Sugar, Textiles), mark points and draw an arrow for any shift.
- In 'Discuss' answers on growth, compare the quantity of resources with their quality (education, health, technology) and say which matters more in the case.`,
      questions: [
        {
          id: "o-economics-1-1",
          part: "1.2",
          paper: "P2",
          cmd: "Identify",
          marks: 2,
          stem: "Anjali runs a farm near Flacq with 10 hectares of land. In 2026 vegetable prices rose, so she moved 3 hectares from sugar cane to vegetables. She also hired two extra workers and bought a second-hand tractor. She took out a bank loan to pay for the tractor.",
          q: "Identify two factors of production mentioned in the extract.",
          scheme: [
            "1 mark each for any two, max 2:",
            "Land: the hectares of farmland",
            "Labour: the two extra workers",
            "Capital: the tractor",
            "Enterprise: Anjali organising production and taking the risk",
            "No mark for 'the bank loan' or 'money' (money is not capital)",
          ],
          model: `Land (the 10 hectares of farmland) and capital (the second-hand tractor).`,
        },
        {
          id: "o-economics-1-2",
          part: "1.3",
          paper: "P2",
          cmd: "Explain",
          marks: 2,
          stem: "Anjali runs a farm near Flacq with 10 hectares of land. In 2026 vegetable prices rose, so she moved 3 hectares from sugar cane to vegetables. She also hired two extra workers and bought a second-hand tractor. She took out a bank loan to pay for the tractor.",
          q: "Explain the opportunity cost to Anjali of moving 3 hectares of land to vegetables.",
          scheme: [
            "1 mark: definition, the next best alternative forgone",
            "1 mark: application, the sugar cane (and its revenue) that could have been grown on those 3 hectares",
          ],
          model: `Opportunity cost is the next best alternative given up when a choice is made. Land is scarce, so by using 3 hectares for vegetables Anjali gives up the sugar cane she could have grown there, and the income she would have earned from selling it. That lost sugar cane is her opportunity cost.`,
        },
        {
          id: "o-economics-1-3",
          part: "1.1",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain why the basic economic problem exists even in high-income countries.",
          scheme: [
            "1 mark: resources (factors of production) are finite / limited",
            "1 mark: wants are unlimited / infinite",
            "1 mark: so there is scarcity and choices must be made (what, how, for whom)",
            "1 mark: in high-income countries wants keep growing as incomes rise / new products appear, so wants still exceed resources",
            "Max 2 if the answer only describes poor countries",
          ],
          model: `The basic economic problem is that resources are finite but wants are infinite. Even a rich country has a fixed amount of land, labour, capital and enterprise at any one time. At the same time, people's wants do not stop growing: as incomes rise, people want better houses, newer phones, more travel, and new products are always being invented. So wants still exceed the resources available, which means there is scarcity. The government, firms and households of a rich country must still choose what to produce, how to produce it and for whom, and every choice has an opportunity cost.`,
        },
        {
          id: "o-economics-1-4",
          part: "1.4",
          paper: "P2",
          cmd: "Analyse",
          marks: 6,
          stem: "In 2026 a strong cyclone hit the island economy of Port Corail. It destroyed part of its farmland and damaged two of its main textile factories.",
          q: "Analyse, using a production possibility curve (PPC) diagram, the effect of the cyclone on Port Corail's economy.",
          scheme: [
            "Diagram (max 3): axes labelled with two goods, e.g. agricultural goods and textiles (1); original PPC and a new PPC inside it, shifted inwards (1); arrow showing the shift / correctly labelled PPC1 and PPC2 (1)",
            "Explanation (max 3): the cyclone reduces the quantity of land and capital (1); so the maximum the economy can produce falls / productive capacity falls (1); so the PPC shifts inwards, fewer combinations of goods are attainable, and living standards may fall (1)",
            "Accept: the shift may be greater on the textiles axis if more factories were damaged than farmland, if explained",
          ],
          model: `A PPC shows the maximum combinations of two goods an economy can produce when all its resources are fully and efficiently used.

Chain: the cyclone destroys farmland and damages factories, so Port Corail now has less land and less capital. With fewer resources, the maximum output it can produce falls, which means its productive capacity has shrunk.

Diagram: vertical axis 'Agricultural goods', horizontal axis 'Textiles'. Draw the original bowed-out curve PPC1. Draw a second curve PPC2 inside it, with an arrow pointing inwards from PPC1 to PPC2. A point such as A on PPC1 is now unattainable.

The diagram shows that every combination of farm goods and textiles is lower than before: the PPC has shifted inwards. Because both farmland and factories were damaged, both ends of the curve move in. If the damage to factories was worse than to farmland, the curve would move in further on the textiles axis. Fewer goods and services means lower living standards until the damaged resources are rebuilt.`,
        },
        {
          id: "o-economics-1-5",
          part: "1.2",
          paper: "P2",
          cmd: "Discuss",
          marks: 8,
          stem: null,
          q: "Discuss whether improving the quality of labour is the best way for a country to increase the output it can produce.",
          scheme: [
            "Why it may be the best way (max 4): better education/training raises productivity, so more output per worker (1-2); healthier workers are absent less and work harder (1); skilled workers can use new technology / attract foreign firms (1); PPC shifts outwards (1)",
            "Why it may not be (max 4): it takes a long time for education to show results (1); it has an opportunity cost for the government budget (1); skilled workers may emigrate (1); increasing the quantity or quality of capital / technology / enterprise may raise output faster (1); output can rise by using unemployed resources first (1)",
            "Judgement: a supported conclusion, e.g. 'it depends on' the time period / whether there is unemployment / the state of capital (max 1 within the 8, needed for full marks)",
          ],
          model: `The quality of labour means the skills, education and health of workers, which determine how productive they are.

Why it may be the best way: if the government spends more on education and training, workers learn new skills, so each worker can produce more in an hour, which raises productivity and the total output the economy can make. Healthier workers are absent less often, so more hours are actually worked. A skilled workforce can also operate modern machinery and attracts foreign firms to set up, which brings more capital. On a PPC diagram this is shown by the curve shifting outwards, so the country can produce more of both goods.

Why it may not be the best way: improving education takes many years, so output does not rise quickly. The spending has an opportunity cost: money spent on training cannot be spent on roads or ports. Trained workers may emigrate to earn higher wages abroad, so the country loses the benefit. Output can also rise in other ways: investing in new capital or technology raises productivity too, sometimes faster. If the country has high unemployment, it can increase output straight away by putting unused workers to work, which moves the economy from inside the PPC to the curve without improving quality at all.

Judgement: improving labour quality is probably the best long-term way, because skills last and help workers use new capital. However, it depends on the time period and on whether the country has unused resources. In the short run, reducing unemployment or investing in capital may raise output faster, so the best approach is to combine better labour quality with investment in capital.`,
        },
      ],
      games: [
        {
          name: "Cyclone Season PPC",
          idea: "Students manage an island economy on a live PPC graph and react to random events.",
          how: "A PPC is drawn on screen for Sugar vs Textiles. Each round a card appears (cyclone, new school graduates, factory closes, new port opens, workers on strike). Students drag the curve inwards/outwards or drag the economy's dot inside or along the curve, then justify in one sentence. Points for the right move and a bonus for naming the factor of production affected.",
          teaches: "1.2, 1.4",
        },
        {
          name: "Next Best Thing",
          idea: "A quick ranking game that drills that opportunity cost is only the single next best alternative.",
          how: "A character (a student, a farmer, the Ministry of Health) has a budget and four ranked options with their values. Students pick a choice and must tap the one opportunity cost from the remaining options. Tapping more than one, or the money price, loses a life. Later rounds hide the ranking and students must rank first from clues.",
          teaches: "1.1, 1.3",
        },
      ],
    },
    "2": {
      gaps: "The notes give the PED and PES formulas but not how to work out a percentage change, that a supply shift is a movement along the demand curve, the shapes of perfectly elastic/inelastic curves, or how to show a tax or maximum price on a diagram.",
      quick: `**Must-know definitions**
- **Percentage change** = (new - original) / original x 100. Always divide by the ORIGINAL value.
- **Price mechanism**: the way changes in price, caused by changes in demand and supply, allocate resources.
- **Excess demand (shortage)**: quantity demanded is greater than quantity supplied at the current price.
- **Excess supply (surplus)**: quantity supplied is greater than quantity demanded at the current price.
- **Maximum price**: a legal price ceiling set BELOW equilibrium; a **minimum price**: a legal floor set ABOVE equilibrium.

**Common mistakes**
- Writing PED as % change in price over % change in quantity (upside down).
- Forgetting that a shift in supply causes a movement ALONG the demand curve (and the other way round).
- Saying a maximum price above equilibrium causes a shortage. It has no effect; it must be below equilibrium to bite.
- Calling a good 'inelastic' because its price is high. Elasticity is about how quantity responds, not the price level.

**Exam technique**
- PED is negative (price and quantity move in opposite ways); PES is positive. A perfectly inelastic curve is vertical, a perfectly elastic curve is horizontal.
- For any shift: name the curve, the direction (left/right), the cause, the new price and quantity, and refer to the diagram ('price rises from P to P1').
- Tax: supply shifts left by the amount of the tax. The more inelastic the demand, the more of the tax consumers pay.
- Market failure answers: name the type (public good, merit, demerit, external cost/benefit) and the third party affected.`,
      questions: [
        {
          id: "o-economics-2-1",
          part: "2.6",
          paper: "P2",
          cmd: "Calculate",
          marks: 2,
          stem: "Heavy rain in early 2026 damaged tomato crops in Mauritius. At the central market in Port Louis, the price of tomatoes rose from Rs60 to Rs90 per kg. The quantity sold each day fell from 2,000 kg to 1,600 kg. Some buyers switched to canned tomatoes, but most restaurants kept buying fresh ones.",
          q: "Calculate the price elasticity of demand (PED) for tomatoes. Show your working.",
          scheme: [
            "1 mark: correct percentage changes, price +50% and quantity demanded -20%",
            "1 mark: PED = -20 / 50 = -0.4 (accept 0.4)",
            "Correct answer with no working = 2 marks",
          ],
          model: `% change in price = (90 - 60) / 60 x 100 = +50%
% change in quantity demanded = (1,600 - 2,000) / 2,000 x 100 = -20%
PED = % change in quantity demanded / % change in price = -20 / +50 = -0.4

This is price inelastic (less than 1, ignoring the sign): quantity fell by a smaller percentage than price rose.`,
        },
        {
          id: "o-economics-2-2",
          part: "2.7",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Heavy rain in early 2026 damaged tomato crops in Mauritius. At the central market in Port Louis, the price of tomatoes rose from Rs60 to Rs90 per kg. The quantity sold each day fell from 2,000 kg to 1,600 kg. Some buyers switched to canned tomatoes, but most restaurants kept buying fresh ones.",
          q: "Explain two reasons why the supply of fresh tomatoes is likely to be price inelastic in the short run.",
          scheme: [
            "Up to 2 marks per reason (1 identify, 1 explain), max 4:",
            "Time: crops take weeks/months to grow, so farmers cannot raise output quickly when price rises",
            "Perishable / cannot be stored: no stocks to release onto the market",
            "No spare capacity: land and workers are already in use / land damaged by rain",
            "Factors not easily switched from other crops in the short run",
          ],
          model: `Price elasticity of supply measures how much quantity supplied responds to a change in price. Supply of fresh tomatoes is likely to be inelastic in the short run for two reasons.

First, time to grow: when the price rises to Rs90, farmers would like to sell more, but new tomato plants take weeks to produce fruit. So in the short run quantity supplied hardly rises, which means supply is inelastic.

Second, tomatoes are perishable: they rot quickly, so farmers and traders cannot keep stocks in a store and release them when the price goes up. With no inventories to sell, the extra supply cannot appear quickly, so supply stays inelastic.`,
        },
        {
          id: "o-economics-2-3",
          part: "2.5",
          paper: "P2",
          cmd: "Analyse",
          marks: 6,
          stem: "Heavy rain in early 2026 damaged tomato crops in Mauritius. At the central market in Port Louis, the price of tomatoes rose from Rs60 to Rs90 per kg. The quantity sold each day fell from 2,000 kg to 1,600 kg. Some buyers switched to canned tomatoes, but most restaurants kept buying fresh ones.",
          q: "Analyse, using a demand and supply diagram, why the price of tomatoes rose.",
          scheme: [
            "Diagram (max 3): axes labelled price and quantity (1); original D and S with equilibrium P and Q (1); supply shifted left to S1 with new higher price P1 and lower quantity Q1 (1)",
            "Analysis (max 3): heavy rain damaged crops, so supply decreased / fewer tomatoes available at each price (1); at the old price there is excess demand / shortage (1); price rises, causing a contraction in demand / movement along D, until a new equilibrium at Rs90 and 1,600 kg (1)",
            "Max 4 if demand is shifted instead of supply",
          ],
          model: `Supply is the quantity producers are willing and able to sell at each price.

Chain: the heavy rain destroyed part of the tomato crop, so farmers have fewer tomatoes to sell at every price, which means supply decreases and the supply curve shifts left. At the old price of Rs60, buyers still want 2,000 kg but far fewer tomatoes are available, so there is excess demand (a shortage). Traders can raise the price, and as the price rises some buyers switch to canned tomatoes, so quantity demanded contracts. The market settles at a new equilibrium of Rs90 and 1,600 kg.

Diagram: vertical axis 'Price (Rs per kg)', horizontal axis 'Quantity (kg per day)'. Downward-sloping D; upward-sloping S crossing D at P = Rs60, Q = 2,000. Draw S1 to the left of S with an arrow. S1 crosses D at P1 = Rs90 and Q1 = 1,600.

The diagram shows a movement along the demand curve, not a shift in demand: demand did not change, only supply. Price rose by a large amount because demand is inelastic (PED -0.4): restaurants kept buying, so the price had to rise a lot to bring quantity demanded down to the smaller supply.`,
        },
        {
          id: "o-economics-2-4",
          part: "2.9",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain why a market economic system may fail to provide street lighting but may under-provide education.",
          scheme: [
            "Street lighting is a public good (1): non-excludable / non-rival, so people can be free riders and will not pay, so private firms cannot make a profit and do not supply it (1)",
            "Education is a merit good (1): people underestimate its benefits / it has external benefits to society, so demand and consumption are below the socially best level when left to the market (1)",
            "Max 2 if only one good is explained",
          ],
          model: `Street lighting is a public good. It is non-excludable: once a street light is on, nobody can be stopped from using its light, even if they have not paid. So people act as free riders and wait for others to pay. A private firm cannot collect payment, so it cannot make a profit, which means the market does not provide street lighting at all.

Education is a merit good. People often underestimate its long-term private benefits, and it also gives external benefits to society, such as a more productive workforce. Because individuals only consider their own benefit and the price they pay, fewer people buy education than is best for society, so the market under-provides it rather than not providing it at all.`,
        },
        {
          id: "o-economics-2-5",
          part: "2.10",
          paper: "P2",
          cmd: "Discuss",
          marks: 8,
          stem: null,
          q: "Discuss whether a government should set a maximum price on rice.",
          scheme: [
            "For (max 4): a maximum price below equilibrium lowers the price of a necessity (1); helps low-income households, whose spending on food is a large share of income (1); reduces poverty / improves equity (1); prevents firms with market power from charging very high prices (1)",
            "Against (max 4): causes excess demand / shortage, quantity supplied falls as price falls (1-2); black markets may develop where rice sells above the legal price (1); queues / rationing / sellers favouring friends (1); farmers or importers earn less and may leave the market, reducing supply in the long run (1)",
            "Diagram credit within the analysis: maximum price drawn below equilibrium with the shortage shown (1)",
            "Judgement: supported conclusion, e.g. depends on PES, how far below equilibrium, whether combined with a subsidy or rationing (1)",
          ],
          model: `A maximum price is a legal limit on the price of a product, set below the equilibrium price.

For: rice is a necessity and a large part of the budget of poor households. If the government sets a maximum price below equilibrium, rice becomes cheaper, so low-income families can afford enough food, which reduces poverty and makes income go further. It also stops traders from charging very high prices during a shortage.

Diagram: price on the vertical axis, quantity on the horizontal. D and S cross at equilibrium Pe, Qe. Draw a horizontal line 'Max price' below Pe. At this price quantity demanded is Qd (more than Qe) and quantity supplied is Qs (less than Qe). The gap Qs to Qd is the shortage.

Against: as the diagram shows, the lower price makes rice cheaper so people want to buy more, but suppliers earn less per kg so they supply less. This creates excess demand, a shortage. Shoppers may face queues and empty shelves, and some rice may be sold illegally on a black market at prices above the legal maximum, so the poor may not benefit after all. In the long run, importers and farmers may switch to other products, which reduces supply even more.

Judgement: a maximum price helps the poor only if they can actually buy the rice. It depends on how far below equilibrium the price is set and on how elastic supply is: the more elastic supply is, the bigger the shortage. A maximum price is more likely to work if the government also subsidises suppliers or provides rice itself, so that supply does not fall. On its own, it is likely to cause shortages, so a targeted subsidy for poor households may be the better choice.`,
        },
      ],
      games: [
        {
          name: "Market Day at the Bazaar",
          idea: "A live trading pit where the class acts as buyers and sellers of a single product and discovers equilibrium themselves.",
          how: "Each student gets a secret card: buyers get a maximum price they will pay, sellers a minimum price they will accept. They trade in rounds on a shared board (or web page). After each round the average price is plotted. Then the teacher announces a shock ('heavy rain: half the sellers lose stock', 'a maximum price of Rs40') and the class predicts, then sees, what happens to price and quantity.",
          teaches: "2.1, 2.4, 2.5, 2.10",
        },
        {
          name: "Stretch or Stiff",
          idea: "Students sort goods and situations by elasticity and see revenue change.",
          how: "Cards show a good plus context (petrol next week, one brand of bottled water, a hotel room in five years, fresh fish today). Students drag each onto a scale from perfectly inelastic to perfectly elastic for demand or supply, naming the determinant. Then a slider changes the price, and a bar shows total revenue rising or falling so they can check their placing.",
          teaches: "2.6, 2.7",
        },
      ],
    },
    "3": {
      gaps: "The notes miss the problems of barter that money solves, why average fixed cost falls as output rises, the difference between production and productivity, and how a household's income level changes the share it saves.",
      quick: `**Must-know definitions**
- **Barter**: swapping goods directly without money. Its problem is the need for a **double coincidence of wants** (each side must want what the other has).
- **Productivity**: output per worker (or per factor) per period. **Production** is total output. A firm can produce more without being more productive (by hiring more workers).
- **Average fixed cost** = fixed cost / output. It always falls as output rises, because the same fixed cost is spread over more units.
- **Derived demand**: demand for a factor (e.g. labour) comes from demand for the product it makes.
- **Barriers to entry**: anything that makes it hard for new firms to join a market (patents, high start-up costs, control of raw materials).

**Common mistakes**
- Saying a central bank gives loans to the public. It is the banker to commercial banks and the government.
- Explaining wage differences with demand only. Use both demand for AND supply of labour.
- Mixing up average revenue (price) and total revenue (price x quantity).
- Calling every merger 'horizontal'. Check whether the firms are at the same stage, different stages, or unrelated.

**Exam technique**
- Cost tables: write the formula, then the figures, then the answer with Rs. Profit = TR - TC.
- Higher-income households spend more in total but a SMALLER share of income, so they save a larger share.
- For 'Discuss' on monopoly or mergers, weigh higher prices and less choice against economies of scale and money for research, then judge.`,
      questions: [
        {
          id: "o-economics-3-1",
          part: "3.1",
          paper: "P2",
          cmd: "Identify",
          marks: 2,
          stem: null,
          q: "Identify two functions of money.",
          scheme: [
            "1 mark each for any two, max 2:",
            "Medium of exchange",
            "Unit of account / measure of value",
            "Store of value",
            "Standard of deferred payment",
            "No marks for characteristics (durable, portable, divisible)",
          ],
          model: `Medium of exchange and store of value.`,
        },
        {
          id: "o-economics-3-2",
          part: "3.6",
          paper: "P2",
          cmd: "Calculate",
          marks: 2,
          stem: "Rodrigues Fresh Ltd makes bottled fruit juice and sells each bottle for Rs20. Its total costs per day are shown below.\n\nOutput (bottles): 0 | 100 | 200 | 300\nTotal cost (Rs): 2,000 | 3,000 | 3,800 | 4,800\n\nThe firm is thinking of buying a new automatic bottling machine and reducing the number of workers.",
          q: "Calculate the profit the firm makes when it produces 300 bottles a day. Show your working.",
          scheme: [
            "1 mark: total revenue = 300 x Rs20 = Rs6,000",
            "1 mark: profit = Rs6,000 - Rs4,800 = Rs1,200",
            "Correct answer with no working = 2 marks",
          ],
          model: `Total revenue = price x quantity = Rs20 x 300 = Rs6,000
Profit = total revenue - total cost = Rs6,000 - Rs4,800 = Rs1,200 per day`,
        },
        {
          id: "o-economics-3-3",
          part: "3.5",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Rodrigues Fresh Ltd makes bottled fruit juice and sells each bottle for Rs20. Its total costs per day are shown below.\n\nOutput (bottles): 0 | 100 | 200 | 300\nTotal cost (Rs): 2,000 | 3,000 | 3,800 | 4,800\n\nThe firm is thinking of buying a new automatic bottling machine and reducing the number of workers.",
          q: "Explain two reasons why Rodrigues Fresh Ltd may want to become more capital-intensive.",
          scheme: [
            "Up to 2 marks per reason (1 identify, 1 explain with link to cost/output), max 4:",
            "Higher productivity: the machine fills more bottles per hour, so output rises",
            "Lower average cost in the long run: fewer wages to pay, so cost per bottle falls and profit rises (link to Rs20 price)",
            "Consistent quality: machines make fewer mistakes, so fewer wasted bottles",
            "Labour may be expensive or scarce / wages rising",
          ],
          model: `Capital-intensive production means using a high proportion of machinery compared with workers.

First, higher productivity: the automatic machine can fill and seal far more bottles per hour than workers by hand, so the firm can produce more output with the same factory, which means it can sell more bottles at Rs20 and earn more revenue.

Second, lower average costs: once the machine is paid for, the firm needs fewer workers, so its wage bill falls. Spreading this lower cost over a large output means the cost per bottle falls, which raises the profit on each Rs20 bottle.`,
        },
        {
          id: "o-economics-3-4",
          part: "3.3",
          paper: "P2",
          cmd: "Analyse",
          marks: 6,
          stem: null,
          q: "Analyse why a hospital doctor is usually paid more than a supermarket cashier.",
          scheme: [
            "Supply side (max 3): long and costly training / high qualifications needed (1); so few people are able to become doctors, supply of doctors is low / inelastic (1); many people can work as cashiers with little training, supply is high (1)",
            "Demand side (max 3): doctors have high productivity / value of output (saving lives) (1); demand for doctors is high because demand for healthcare is high (derived demand) (1); cashiers' tasks can be done by self-checkout machines, reducing demand (1)",
            "Credit for a labour market diagram showing higher wage where demand is high and supply low (1, within the max)",
            "Max 3 if only one side of the market is analysed",
          ],
          model: `Wages are the price of labour and are set by the demand for and supply of workers in each occupation.

Supply: to become a doctor a person needs years of university study and training, which is costly and difficult, so only a small number of people are able to do the job. This means the supply of doctors is low. In contrast, most people can learn to work a till in a few days, so the supply of cashiers is high. When supply is low compared with demand, employers must offer a higher wage to attract workers.

Demand: demand for labour is a derived demand. People need healthcare, so hospitals have a strong demand for doctors, and each doctor's work is very valuable (high productivity in terms of the value of what they provide). A cashier's tasks are easier to replace, for example by self-service checkouts, so demand for cashiers is weaker.

Diagram: two labour markets side by side, wage on the vertical axis and number of workers on the horizontal. For doctors, a high demand curve and a supply curve far to the left give a high wage. For cashiers, a lower demand curve and a supply curve far to the right give a low wage.

Putting both sides together, high demand and low supply push doctors' wages up, while lower demand and high supply keep cashiers' wages down.`,
        },
        {
          id: "o-economics-3-5",
          part: "3.7",
          paper: "P2",
          cmd: "Discuss",
          marks: 8,
          stem: "Two bus companies, Island Coach and Blue Line, are planning to merge. Together they would run almost all the bus routes in one region.",
          q: "Discuss whether passengers will benefit if the two bus companies merge.",
          scheme: [
            "Benefits (max 4): economies of scale, e.g. bulk buying fuel/buses, lower average cost (1-2); lower costs may be passed on as lower fares (1); higher profits can fund newer buses / better service (1); less wasteful duplication of routes (1)",
            "Costs (max 4): the merged firm becomes a monopoly / dominant firm (1); can raise fares because passengers have few substitutes, demand more inelastic (1); less choice and less incentive to be efficient or improve quality (1); may cut less profitable routes (1); diseconomies of scale (1)",
            "Judgement: supported conclusion, e.g. depends on government regulation of fares, whether savings are passed on, whether other transport (taxis, cars, metro) is a substitute (1)",
          ],
          model: `A merger is when two firms join to form one firm. Here it is a horizontal merger, because both firms are at the same stage of production, so the new firm would have close to a monopoly in the region.

Benefits: the bigger firm can gain economies of scale. It can buy fuel and new buses in bulk at lower prices and share one set of managers and depots, so the average cost per journey falls. If those savings are passed on, fares could fall. Higher profits could also pay for newer, more reliable buses, and the firm could stop two half-empty buses running on the same route at the same time, which wastes resources.

Costs: with almost no competition, passengers have few substitutes, so demand for the firm's services becomes more inelastic. This means the firm can raise fares without losing many passengers, which increases its profit but makes passengers worse off. Without rivals there is also less pressure to keep buses clean and on time, and the firm may cut routes that earn little, leaving some villages with no service.

Judgement: passengers benefit only if the cost savings are passed on as lower fares or better service. It depends on whether the government regulates the merged firm, for example by capping fares, and on how many substitutes passengers have, such as taxis or private cars. Without regulation, the firm's monopoly power is likely to outweigh the economies of scale, so passengers would probably lose.`,
        },
      ],
      games: [
        {
          name: "Juice Factory Tycoon",
          idea: "Students run a small juice firm and fill in a live cost and revenue sheet each turn to find the most profitable output.",
          how: "Each turn they choose output and whether to buy a machine or hire workers. The game shows fixed and variable costs but leaves TC, ATC, AFC, TR and profit blank for the student to calculate before revealing. Wrong figures cost a turn. Random events (rent rise, wage rise, juice price change) test which costs are fixed or variable.",
          teaches: "3.5, 3.6",
        },
        {
          name: "Payday Puzzle",
          idea: "A matching game where students explain wage gaps between pairs of jobs using demand and supply of labour.",
          how: "Two job cards appear (pilot vs baggage handler, software developer vs data entry clerk). Students drag factor tokens (training length, danger, productivity, number able to do it, can a machine do it?, trade union) to the side of the labour market they affect, demand or supply. The game then draws the two labour market diagrams from their choices and shows if the wage gap matches.",
          teaches: "3.3",
        },
      ],
    },
    "4": {
      gaps: "The notes do not show how a weighted price index (CPI) is built, that the unemployment rate is calculated from the labour force and not the whole population, or the difference between nominal and real GDP in a calculation.",
      quick: `**Must-know definitions**
- **Labour force**: people of working age who are employed or unemployed (willing and able to work). Unemployment rate = unemployed / labour force x 100, NOT / population.
- **Weighted price index (CPI)**: each item's price change is multiplied by a weight showing the share of household spending on it, then the results are added. A big price rise on an item with a small weight has little effect.
- **Real GDP**: GDP adjusted for inflation. If nominal GDP rises 6% and prices rise 4%, real GDP rose about 2%.
- **Budget deficit**: government spending greater than tax revenue in a year.
- **Supply-side policy**: measures to increase the quantity or quality of the factors of production, raising productive capacity.

**Common mistakes**
- Saying a fall in the inflation rate means prices fell. Prices still rose, only more slowly.
- Writing 'interest rates rise so inflation falls' with no middle steps. The chain is the marks.
- Treating all unemployment as cyclical. Match the policy to the type (structural needs training, not lower interest rates).
- Calling VAT a progressive tax. Indirect taxes tend to be regressive.

**Exam technique**
- Policy chain: policy -> spending/costs of households and firms -> total demand or productive capacity -> the aim (growth, jobs, inflation, balance of payments).
- Always add a side effect or conflict in 'Discuss': e.g. higher interest rates reduce inflation BUT slow growth and raise unemployment.
- Use the data: quote the actual figures and years from the table.`,
      questions: [
        {
          id: "o-economics-4-1",
          part: "4.6",
          paper: "P2",
          cmd: "Calculate",
          marks: 2,
          stem: "Country Z: selected data\n\nYear: 2024 | 2025\nReal GDP growth (%): 4.1 | 5.0\nInflation rate (%): 3.5 | 6.2\nLabour force: 580,000 | 600,000\nNumber unemployed: 46,400 | 42,000\n\nThe central bank of Country Z is worried about rising inflation and is considering raising its interest rate.",
          q: "Calculate the unemployment rate in Country Z in 2025. Show your working.",
          scheme: [
            "1 mark: correct method, 42,000 / 600,000 x 100",
            "1 mark: 7% (accept 7.0%)",
            "Correct answer with no working = 2 marks",
          ],
          model: `Unemployment rate = number unemployed / labour force x 100
= 42,000 / 600,000 x 100
= 7%`,
        },
        {
          id: "o-economics-4-2",
          part: "4.7",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Country Z: selected data\n\nYear: 2024 | 2025\nReal GDP growth (%): 4.1 | 5.0\nInflation rate (%): 3.5 | 6.2\nLabour force: 580,000 | 600,000\nNumber unemployed: 46,400 | 42,000\n\nThe central bank of Country Z is worried about rising inflation and is considering raising its interest rate.",
          q: "Explain the difference between demand-pull inflation and cost-push inflation.",
          scheme: [
            "Demand-pull: total (aggregate) demand rises faster than output / too much spending chasing too few goods (1); firms raise prices because demand exceeds supply (1)",
            "Cost-push: rising costs of production, e.g. wages, imported raw materials, oil (1); firms pass higher costs on to consumers as higher prices (1)",
            "Accept a relevant example for either type, including one linked to Country Z's fast growth as demand-pull",
          ],
          model: `Inflation is a sustained rise in the general price level.

Demand-pull inflation starts on the demand side. When households, firms and the government all spend more, total demand grows faster than the economy can increase output, so there is too much spending chasing too few goods. Firms respond by raising prices. Country Z's fast growth (5.0% in 2025) could be a sign of this.

Cost-push inflation starts on the supply side. When firms' costs rise, for example higher wages or more expensive imported fuel, their profit margins are squeezed, so they pass the higher costs on to consumers as higher prices, even if demand has not changed.`,
        },
        {
          id: "o-economics-4-3",
          part: "4.3",
          paper: "P2",
          cmd: "Analyse",
          marks: 6,
          stem: "Country Z: selected data\n\nYear: 2024 | 2025\nReal GDP growth (%): 4.1 | 5.0\nInflation rate (%): 3.5 | 6.2\nLabour force: 580,000 | 600,000\nNumber unemployed: 46,400 | 42,000\n\nThe central bank of Country Z is worried about rising inflation and is considering raising its interest rate.",
          q: "Analyse how a rise in the interest rate could reduce inflation in Country Z.",
          scheme: [
            "Households (max 3): borrowing becomes more expensive, so less spending on credit, e.g. cars, houses (1); saving is more rewarding, so households save more and spend less (1); people with loans/mortgages pay more interest, leaving less disposable income (1)",
            "Firms (max 2): cost of borrowing for investment rises, so less spending on capital goods (1); lower expected sales reduce investment further (1)",
            "Result (max 2): total demand falls / grows more slowly (1); less pressure on prices, so demand-pull inflation falls (1); exchange rate may appreciate, making imports cheaper, which reduces inflation (1)",
            "Max 6",
          ],
          model: `Monetary policy is the use of interest rates and the money supply to influence the economy. Country Z's inflation rose from 3.5% to 6.2%, so a higher interest rate aims to slow spending.

Households: a higher interest rate makes loans more expensive, so fewer people borrow to buy cars, furniture or houses. Saving now earns more interest, so households save more of their income and spend less of it. Families who already have loans pay higher repayments, which leaves them less income to spend. So consumer spending falls.

Firms: borrowing to buy machinery or build new factories costs more, so some investment projects are no longer profitable, which means firms spend less on capital goods.

Result: with lower spending by households and firms, total demand grows more slowly than output. Firms find it harder to raise prices because fewer people are buying, so demand-pull inflation falls. A higher interest rate may also attract foreign savings, which raises the value of the currency, so imports become cheaper and that reduces cost-push pressure too.`,
        },
        {
          id: "o-economics-4-4",
          part: "4.2",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain how a progressive income tax can reduce income inequality.",
          scheme: [
            "1 mark: definition, a higher percentage of income is taken in tax as income rises",
            "1 mark: high earners pay a larger share of income, so the gap in disposable (after-tax) income narrows",
            "1 mark: low earners pay little or no tax / have a tax-free allowance, so keep more of their income",
            "1 mark: the revenue can fund benefits or free services (education, healthcare) for low-income households, redistributing income",
          ],
          model: `A progressive tax takes a higher percentage of income in tax as income rises.

People on high incomes pay a larger percentage of their income in tax than people on low incomes, so the difference between their after-tax incomes is smaller than the difference before tax. This narrows the gap between rich and poor. Low earners may fall below the tax-free allowance and pay nothing, so they keep all their income. The government can also use the tax revenue to pay for pensions, benefits and free schooling and healthcare, which mainly help low-income households, so income is redistributed from rich to poor.`,
        },
        {
          id: "o-economics-4-5",
          part: "4.4",
          paper: "P2",
          cmd: "Discuss",
          marks: 8,
          stem: null,
          q: "Discuss whether supply-side policies are the best way for a government to reduce unemployment.",
          scheme: [
            "For (max 4): training/education gives workers skills that match available jobs, reducing structural unemployment (1-2); better job information / job centres reduce frictional unemployment (1); lower taxes on firms encourage investment and hiring (1); long-term, increases productive capacity without causing inflation (1)",
            "Against (max 4): slow to take effect, e.g. training takes years (1); costly, opportunity cost to the budget (1); do not help cyclical unemployment caused by a lack of demand in a recession (1); fiscal or monetary expansion can raise demand and create jobs faster (1); some measures (e.g. deregulation) may reduce job security / increase inequality (1)",
            "Judgement: supported conclusion, e.g. depends on the type of unemployment and the time period (1)",
          ],
          model: `Supply-side policies aim to increase the quantity and quality of the factors of production, for example education and training, lower taxes on firms, and better information about jobs. Unemployment means people who are willing and able to work cannot find a job.

For: if unemployment is structural, for example workers who lost jobs when a sugar mill closed, retraining gives them skills that new industries need, so they can move into those jobs and unemployment falls. Better job information through job centres and websites helps people find vacancies faster, which cuts frictional unemployment. Lower corporation tax lets firms keep more profit, so they invest in new businesses and hire more workers. Because these policies raise productive capacity, they create jobs without pushing up inflation.

Against: supply-side policies are slow. Retraining a worker or building a new school takes years, so unemployed people need help now. They are also costly, so the money could have been used elsewhere. Most importantly, they do not solve cyclical unemployment: in a recession firms cut jobs because people are not spending. Training workers does not create jobs if there is no demand for the goods they make. In that case, expansionary fiscal policy (more government spending, lower taxes) or lower interest rates would raise total demand and create jobs much more quickly.

Judgement: supply-side policies are the best way to reduce structural and frictional unemployment in the long run. However, it depends on the type of unemployment: if it is cyclical, demand-side policies work faster. The best approach is usually a mix, using fiscal or monetary policy in the short run and supply-side policy to make the fall in unemployment last.`,
        },
      ],
      games: [
        {
          name: "Governor for a Year",
          idea: "Students act as the central bank and finance ministry of an invented country and steer four dials: growth, unemployment, inflation and the current account.",
          how: "Each quarter a news card arrives (oil price spike, recession abroad, wage rise, tourism boom). Students choose one policy lever (interest rate up/down, tax up/down, spending up/down, training scheme). Before seeing the result they must write the chain in three links. The dials then move, with built-in conflicts and time lags (supply-side results arrive three turns later).",
          teaches: "4.1, 4.2, 4.3, 4.4",
        },
        {
          name: "Basket Builder",
          idea: "Students build their own weighted price index to see why the CPI is weighted.",
          how: "Students get a household budget split across food, transport, housing, phone and clothes, and set the weights. Prices for the year are revealed item by item. They calculate the weighted index step by step, then compare with a 'student household' and a 'pensioner household' basket to see that inflation differs for different people. A final round asks them to spot the trap: a big rise on a low-weight item.",
          teaches: "4.7",
        },
      ],
    },
    "5": {
      gaps: "The notes miss the link that GDP per head falls if population grows faster than GDP, how to calculate a dependency ratio, the push and pull reasons for migration, and how to use comparison data in an answer.",
      quick: `**Must-know definitions**
- **Real GDP per head** = real GDP / population. If population grows faster than real GDP, GDP per head falls even though the economy grew.
- **Dependency ratio**: number of dependants (young and old, not of working age) compared with the number of people of working age. A higher ratio means each worker supports more people.
- **Net migration** = immigration - emigration. **Push factors** drive people out (low wages, conflict); **pull factors** attract them (jobs, higher pay, better services).
- **Absolute poverty**: income too low to buy basic necessities. **Relative poverty**: income well below the average in that country.

**Common mistakes**
- Saying HDI measures happiness. It combines income, education and health only.
- Treating an ageing population as only a problem. It can also bring experienced workers, volunteers and new markets (e.g. healthcare services).
- Copying the whole data table into the answer. Pick the figures that support the point and compare them.
- Saying relative poverty disappears as a country gets richer. It can rise if the gap between rich and poor widens.

**Exam technique**
- Comparison questions: 'Country A's life expectancy (75) is 13 years higher than Country B's (62), which suggests...'. Quote, compare, then explain why it matters.
- For 'best measure' questions, give strengths, then limitations (inequality, informal economy, quality of life, environment, prices differ between countries), then a judgement.
- Population questions: always discuss effects on the government budget, the size of the labour force and living standards.`,
      questions: [
        {
          id: "o-economics-5-1",
          part: "5.2",
          paper: "P2",
          cmd: "Define",
          marks: 2,
          stem: null,
          q: "Define absolute poverty.",
          scheme: [
            "1 mark: a situation where a person's income/resources are too low",
            "1 mark: to meet basic needs such as food, clean water, shelter, clothing",
          ],
          model: `Absolute poverty is when a person does not have enough income to afford basic necessities such as food, clean water, shelter and clothing.`,
        },
        {
          id: "o-economics-5-2",
          part: "5.1",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Selected indicators for two countries (invented data)\n\nIndicator: Country A | Country B\nReal GDP per head (US$): 12,000 | 3,000\nLife expectancy (years): 75 | 62\nAverage years of schooling: 9.5 | 5.0\nBirth rate (per 1,000 people): 13 | 32\nPopulation growth (% per year): 0.4 | 2.6",
          q: "Using the data, explain two reasons why living standards are likely to be higher in Country A than in Country B.",
          scheme: [
            "Up to 2 marks per reason (1 using a comparative figure, 1 explaining why it means higher living standards), max 4:",
            "Real GDP per head four times higher (US$12,000 vs US$3,000), so people can buy more goods and services",
            "Life expectancy 13 years higher (75 vs 62), suggesting better healthcare, nutrition, sanitation",
            "More years of schooling (9.5 vs 5.0), so more skills, better jobs, higher incomes",
            "Max 2 if no data used",
          ],
          model: `Living standards are the quality of life of people, shown by their income, health and education.

First, income: real GDP per head in Country A is US$12,000, four times Country B's US$3,000. This means the average person in A can buy far more goods and services, such as better housing and food, so material living standards are higher.

Second, health: life expectancy in A is 75 years compared with 62 in B, a gap of 13 years. People living longer suggests better healthcare, diet and clean water in A, so people enjoy a better quality of life as well as more income.`,
        },
        {
          id: "o-economics-5-3",
          part: "5.3",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Selected indicators for two countries (invented data)\n\nIndicator: Country A | Country B\nReal GDP per head (US$): 12,000 | 3,000\nLife expectancy (years): 75 | 62\nAverage years of schooling: 9.5 | 5.0\nBirth rate (per 1,000 people): 13 | 32\nPopulation growth (% per year): 0.4 | 2.6",
          q: "Explain two reasons why the birth rate may be higher in Country B than in Country A.",
          scheme: [
            "Up to 2 marks per reason, max 4:",
            "Children work on farms / earn income for the family, so families have more children",
            "Children support parents in old age where there are few pensions",
            "Higher infant mortality, so parents have more children expecting some not to survive",
            "Less access to / knowledge of contraception, linked to lower schooling (5.0 years)",
            "Fewer women in education and paid work, so lower opportunity cost of having children",
          ],
          model: `The birth rate is the number of live births per 1,000 people in a year. Country B's is 32, compared with 13 in Country A.

First, children as income and support: in a low-income country like B (US$3,000 per head), many families work on farms, so children can help with work and add to family income. With few state pensions, parents also rely on their children to look after them in old age, so they choose to have more children.

Second, education: average schooling in B is only 5.0 years. With less education, especially for women, there is less knowledge of and access to family planning, and fewer women have paid careers, so the opportunity cost of having children is lower. This leads to larger families and a higher birth rate.`,
        },
        {
          id: "o-economics-5-4",
          part: "5.3",
          paper: "P2",
          cmd: "Analyse",
          marks: 6,
          stem: null,
          q: "Analyse the problems an ageing population may cause for a government.",
          scheme: [
            "Spending (max 3): more people of pension age, so pension spending rises (1); more demand for healthcare and care homes, so health spending rises (1); opportunity cost, less for education/infrastructure (1)",
            "Revenue and labour force (max 3): smaller share of working-age people, so a higher dependency ratio (1); less income tax revenue per dependant (1); possible budget deficit or need to raise taxes on workers, reducing incentives (1); shortage of workers may slow growth (1)",
            "Max 6",
          ],
          model: `An ageing population is one where the average age is rising, so the proportion of older people grows.

Higher spending: more people reach pension age, so the government pays out more in state pensions. Older people also need more healthcare, so spending on hospitals, medicines and care rises. Because the budget is limited, this has an opportunity cost: less money is left for schools, roads or other services.

Lower revenue: at the same time, the share of people of working age falls, so the dependency ratio rises and each worker supports more dependants. Fewer workers means less income tax and less spending, so tax revenue grows more slowly. To pay for pensions and healthcare the government may have to raise taxes on workers, which may reduce their incentive to work, or borrow and run a budget deficit.

Labour shortages: a shrinking labour force can mean firms struggle to fill jobs, so output grows more slowly, which reduces future tax revenue and makes the problem worse.`,
        },
        {
          id: "o-economics-5-5",
          part: "5.1",
          paper: "P2",
          cmd: "Discuss",
          marks: 8,
          stem: null,
          q: "Discuss whether real GDP per head is the best way to compare living standards between countries.",
          scheme: [
            "For (max 4): adjusts for inflation (real) and population size (per head), so a fair comparison of average income (1-2); shows ability to buy goods and services (1); data widely available and easy to compare (1)",
            "Against (max 4): an average, ignores inequality / income distribution (1); ignores non-market and informal activity (1); ignores quality of life: health, education, leisure, pollution (1); different currencies and price levels between countries (1); HDI is wider, includes education and life expectancy (1)",
            "Judgement: supported conclusion, e.g. useful starting point but best used with HDI and other indicators (1)",
          ],
          model: `Real GDP per head is the total output of a country adjusted for inflation, divided by its population. Living standards are the quality of life of people.

For: real GDP per head is a fair comparison of average income. Using real figures removes the effect of rising prices, and dividing by population allows a large country to be compared with a small one. Higher GDP per head means people can, on average, buy more food, housing and other goods, so it is a good guide to material living standards. The data are collected by almost every country, so comparisons are easy.

Against: it is only an average. If a small group earns most of the income, many people may still be poor even when GDP per head is high. It leaves out work that is not sold in markets, such as subsistence farming and caring for family, which is common in low-income countries, so their living standards may be understated. It also says nothing about health, education, working hours or pollution: a country may grow fast while its air quality gets worse. Finally, prices differ between countries, so the same US dollar income buys more in some places than others.

Judgement: real GDP per head is a useful starting point but not the best single measure. A wider measure such as the HDI, which combines income with education and life expectancy, gives a fuller picture. The best comparison uses several indicators together, because it depends on whether we want to compare material income or overall quality of life.`,
        },
      ],
      games: [
        {
          name: "Two Islands Detective",
          idea: "Students receive a dossier of clues on two invented countries and must work out which has higher living standards, then defend it.",
          how: "Clues are unlocked one at a time (GDP per head, life expectancy, share of income of the richest 10%, school years, air quality, informal work). After each clue students move a slider showing which country they think is better off and type the reason. The twist: the country ahead on GDP per head falls behind once inequality and health clues appear, forcing them to explain the limits of GDP.",
          teaches: "5.1, 5.4",
        },
        {
          name: "Population Pyramid Builder",
          idea: "Students shape a population pyramid by changing birth, death and migration rates, and see the effects on the government budget.",
          how: "Sliders set birth rate, death rate and net migration for 30 simulated years. The pyramid reshapes each decade, and a budget panel shows pension, health and school spending plus tax revenue and the dependency ratio. Missions: 'reach a dependency ratio below X without cutting pensions', 'explain why the budget went into deficit in year 20'.",
          teaches: "5.2, 5.3",
        },
      ],
    },
    "6": {
      gaps: "The notes miss how to work an exchange rate conversion both ways, why a depreciation does not improve the current account straight away (it depends on PED and time), and the possible problems of a current account surplus.",
      quick: `**Must-know definitions**
- **Exchange rate**: the price of one currency in terms of another.
- **Depreciation**: a fall in the value of a floating currency; **appreciation**: a rise. (**Devaluation/revaluation** are the same for a fixed rate, set by the government or central bank.)
- **Tariff**: a tax on imports. **Quota**: a limit on the quantity of imports.
- **Current account deficit**: more money leaves the country for imports of goods and services, primary and secondary income than comes in.
- **Multinational company (MNC)**: a firm that produces in more than one country.

**Common mistakes**
- Converting the wrong way. Foreign price -> rupees: MULTIPLY by the rupees per dollar. Rupee price -> dollars: DIVIDE.
- Saying a depreciation always fixes a deficit. It helps only if demand for exports and imports is price elastic enough, and it takes time.
- Forgetting that a depreciation can cause cost-push inflation through dearer imported fuel and food.
- Treating a surplus as always good. A surplus can mean low domestic spending or an appreciating currency that later hurts exporters.

**Exam technique**
- Exchange rate chain: currency falls -> exports cheaper abroad / imports dearer at home -> quantities change (depends on PED) -> current account, inflation, jobs.
- Draw the foreign exchange market: price of rupee (in US$) on the vertical axis, quantity of rupees on the horizontal. Demand for rupees comes from foreigners (exports, tourism, investment); supply from Mauritians paying for imports.
- Protection answers: give the reason (infant industry, jobs, dumping, revenue), then the risks (higher prices, retaliation, inefficiency), then judge.`,
      questions: [
        {
          id: "o-economics-6-1",
          part: "6.3",
          paper: "P2",
          cmd: "Calculate",
          marks: 2,
          stem: "Over one year the exchange rate of the Mauritian rupee moved from Rs45 = US$1 to Rs47 = US$1 (invented figures). Curepipe Knit Ltd exports jumpers to the USA and imports machinery parts priced in US dollars.",
          q: "A machinery part costs US$20. Calculate the change in its price in rupees for Curepipe Knit Ltd.",
          scheme: [
            "1 mark: correct rupee prices, before Rs900 (20 x 45) and after Rs940 (20 x 47)",
            "1 mark: increase of Rs40",
            "Correct answer with no working = 2 marks",
          ],
          model: `Before: US$20 x Rs45 = Rs900
After: US$20 x Rs47 = Rs940
Change = Rs940 - Rs900 = an increase of Rs40 per part`,
        },
        {
          id: "o-economics-6-2",
          part: "6.3",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: "Over one year the exchange rate of the Mauritian rupee moved from Rs45 = US$1 to Rs47 = US$1 (invented figures). Curepipe Knit Ltd exports jumpers to the USA and imports machinery parts priced in US dollars.",
          q: "Explain two possible causes of the fall in the value of the rupee.",
          scheme: [
            "Up to 2 marks per cause (1 identify, 1 explain the effect on demand for or supply of rupees), max 4:",
            "Fall in exports / fewer tourists, so foreigners demand fewer rupees",
            "Rise in imports, so Mauritians supply more rupees to buy foreign currency",
            "Lower interest rates in Mauritius than abroad, so less foreign saving, demand for rupees falls",
            "Mauritians / firms investing abroad, so supply of rupees rises",
            "Speculation that the rupee will fall",
          ],
          model: `In a floating system, the value of the rupee is set by the demand for and supply of rupees.

First, a fall in tourism or exports: if fewer tourists visit, or foreign buyers purchase fewer Mauritian goods, foreigners need fewer rupees to pay for them. Demand for rupees falls, so the price of the rupee falls (it depreciates).

Second, a rise in imports: if Mauritians buy more imported fuel, cars and food, they must sell rupees to buy US dollars. This increases the supply of rupees on the foreign exchange market, which pushes the value of the rupee down.`,
        },
        {
          id: "o-economics-6-3",
          part: "6.4",
          paper: "P2",
          cmd: "Analyse",
          marks: 6,
          stem: "Over one year the exchange rate of the Mauritian rupee moved from Rs45 = US$1 to Rs47 = US$1 (invented figures). Curepipe Knit Ltd exports jumpers to the USA and imports machinery parts priced in US dollars.",
          q: "Analyse how the fall in the value of the rupee could affect the current account of the balance of payments.",
          scheme: [
            "Exports (max 3): exports become cheaper in foreign currency, e.g. Curepipe Knit's jumpers cost US buyers fewer dollars (1); more exports sold (1); export revenue rises if demand is price elastic (1)",
            "Imports (max 3): imports become dearer in rupees (1); Mauritians buy fewer imports / switch to local goods (1); spending on imports falls if demand is price elastic (1)",
            "Conclusion (max 2): current account deficit narrows / surplus grows (1); but depends on PED: if demand for imports such as fuel is inelastic, import spending may rise and the current account may worsen, at least in the short run (1)",
            "Max 6",
          ],
          model: `The current account records a country's trade in goods and services, plus primary and secondary income flows. The rupee has depreciated from Rs45 to Rs47 per US dollar.

Exports: a jumper that Curepipe Knit sells for Rs4,700 used to cost a US buyer about US$104 (4,700 / 45); now it costs US$100 (4,700 / 47). Mauritian exports are cheaper in dollars, so foreign buyers purchase more of them, and if demand is price elastic, export revenue rises. Tourism also becomes cheaper for foreign visitors.

Imports: as the parts example shows, a US$20 import now costs Rs940 instead of Rs900. Imports are dearer in rupees, so Mauritians buy fewer of them and switch to local substitutes where they can. If demand for imports is price elastic, spending on imports falls.

Effect: more export revenue and less spending on imports means the current account deficit should narrow (or a surplus should grow). However, this depends on price elasticity. Many imports, such as fuel and some foods, have inelastic demand, so Mauritians keep buying almost the same quantity at the higher rupee price and spend more on imports. In the short run the current account may even get worse; it improves only once buyers and producers have had time to adjust.`,
        },
        {
          id: "o-economics-6-4",
          part: "6.2",
          paper: "P2",
          cmd: "Explain",
          marks: 4,
          stem: null,
          q: "Explain two reasons why a government may impose a tariff on imported clothing.",
          scheme: [
            "Up to 2 marks per reason (1 identify, 1 explain how the tariff achieves it), max 4:",
            "Protect domestic jobs: imports dearer, so consumers buy more local clothing, local firms keep workers",
            "Protect an infant industry: gives new local firms time to grow and gain economies of scale",
            "Prevent dumping: stops foreign firms selling below cost and driving local firms out",
            "Raise government revenue",
            "Reduce a current account deficit: less spent on imports",
          ],
          model: `A tariff is a tax on imported goods, which raises their price in the domestic market.

First, to protect jobs: the tariff makes imported clothing more expensive, so consumers switch to locally made clothing. Domestic clothing firms sell more, so they keep or hire workers, which reduces unemployment in that industry.

Second, to raise revenue: every imported item that still comes in pays the tax, so the government collects money that can be spent on public services such as schools and hospitals.`,
        },
        {
          id: "o-economics-6-5",
          part: "6.2",
          paper: "P2",
          cmd: "Discuss",
          marks: 8,
          stem: null,
          q: "Discuss whether a small island economy, such as Mauritius, benefits from globalisation.",
          scheme: [
            "Benefits (max 4): access to larger world markets, so firms can specialise and gain economies of scale (1-2); cheaper imports and more choice for consumers (1); inflows of foreign investment from MNCs bring jobs, capital and technology (1); tourism and services exports grow (1); competition raises efficiency (1)",
            "Costs (max 4): local firms may close if they cannot compete, causing structural unemployment (1); dependence on a few exports or on tourism, vulnerable to world shocks (1); MNCs may send profits abroad / leave quickly (1); imported inflation, e.g. higher world fuel prices (1); environmental pressure / inequality (1)",
            "Judgement: supported conclusion, e.g. small economies gain a lot because their home market is small, but depends on diversification, skills and policy (1)",
          ],
          model: `Globalisation is the growing integration of the world's economies through trade, investment, movement of people and the spread of technology.

Benefits: a small island has a small home market, so its firms cannot grow large by selling only at home. Globalisation lets them sell to the whole world, so they can specialise in what they produce at a lower opportunity cost and gain economies of scale, which lowers costs and raises output. Consumers can buy cheaper imported goods and enjoy more choice. MNCs may set up factories, hotels or offices, bringing investment, jobs and new technology, which raises productivity and incomes. Cheaper travel and the internet also help service industries such as tourism and financial services earn foreign currency.

Costs: local firms that cannot compete with cheaper imports may close, so workers lose jobs and may need retraining, which is structural unemployment. A small economy that depends on a few exports or on tourism is exposed to shocks abroad: a recession in its main markets means fewer tourists and lower export sales, so incomes fall. MNCs may send much of their profit back to their home country and may move elsewhere if costs rise. A small island that imports most of its fuel and food also imports inflation when world prices rise.

Judgement: a small island probably gains more from globalisation than a large economy does, because without trade it could not specialise or reach economies of scale. However, the size of the benefit depends on how diversified its exports are, how skilled its workforce is, and whether the government helps workers who lose their jobs adjust. Overall, globalisation is likely to benefit a small island, as long as it avoids depending on too few industries.`,
        },
      ],
      games: [
        {
          name: "Rupee Rollercoaster",
          idea: "Students run an exporter and an importer at the same time while the exchange rate moves, and feel who wins and loses.",
          how: "Each student runs a textile exporter selling in US$ and a shop importing phones priced in US$. Every round the rupee rate changes on a ticker. Students must convert prices (multiply or divide correctly) before they can set selling prices and orders. Profits update on both businesses. Final question: explain, using two rounds of their own data, why a depreciation helped one business and hurt the other.",
          teaches: "6.3, 6.4",
        },
        {
          name: "Trade Wars Negotiation Table",
          idea: "Teams represent invented countries and decide whether to trade freely or protect industries, with retaliation built in.",
          how: "Each team has strengths (cheap textiles, tourism, tech, grain) and weak infant industries. Each round they set tariffs or quotas on rivals. The game calculates consumer prices, jobs protected, tariff revenue and retaliation. Teams that protect everything see prices rise and exports fall. Debrief: each team writes a one-paragraph 'Discuss' answer on whether protection worked for them.",
          teaches: "6.1, 6.2",
        },
      ],
    },
  },
};
