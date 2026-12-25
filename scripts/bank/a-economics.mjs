// Cambridge International AS & A Level Economics 9708 question bank (as-economics, a-economics).
// All questions are original, written in Cambridge style for practice. They are NOT taken from or closely based on Cambridge past papers or mark schemes.
// Mark schemes are examiner-style guides written for this site, not official Cambridge weightings.

export default [
  {
    course: "as-economics",
    style: "economics",
    chapters: {
      "1": {
        gaps: "The notes did not show how to calculate opportunity cost from PPC data, the exact rival/excludable wording examiners want, or the capital goods vs consumer goods trade-off for future growth.",
        quick: `## Must-know definitions
- **Economic good**: a good that uses scarce resources, so it has an opportunity cost. A **free good** has zero opportunity cost.
- **Non-rival**: one person's consumption does not reduce the amount available to others.
- **Non-excludable**: it is impossible (or too costly) to stop people who do not pay from benefiting.
- **Information failure**: consumers or producers lack the information needed to make the choice that is best for them.
- **Specialisation**: concentrating on a narrow range of tasks or products; it needs **exchange** (usually money) to work.

## Common mistakes
- Writing "a public good is a good provided by the government". Defence is a public good because of its characteristics, not because of who supplies it.
- Giving opportunity cost as a money price. Name the **next best alternative** in real terms.
- Shifting the PPC when the question only describes moving resources from one good to another (that is a movement along it).
- Calling money "capital". Money buys capital goods.

## Exam technique
- **Opportunity cost from PPC data** = units of good Y given up ÷ units of good X gained. Always show the subtraction first.
- Rising opportunity cost per unit in a table = concave PPC = resources not equally suited to both goods.
- Capital goods vs consumer goods: choosing more capital goods **now** means fewer consumer goods today but a bigger outward PPC shift **later**. This is a classic 8-mark chain.
- "Assess" a system: judge it against efficiency, equity and the type of economy in the question.`,
        questions: [
          {
            id: "as-economics-1-1",
            part: "1.5",
            paper: "P2",
            cmd: "Calculate",
            marks: 2,
            stem: "An island economy can produce sugar and textiles. The table shows the maximum combinations it can produce when all resources are fully and efficiently employed.\n\n| Combination | Sugar (000 tonnes) | Textiles (000 units) |\n|---|---|---|\n| A | 0 | 100 |\n| B | 20 | 90 |\n| C | 40 | 75 |\n| D | 60 | 50 |\n| E | 80 | 0 |",
            q: "Calculate the opportunity cost of increasing sugar output from 40 000 tonnes to 60 000 tonnes.",
            scheme: [
              "1 mark: textiles given up = 75 000 - 50 000 = 25 000 units",
              "1 mark: correct answer stated as 25 000 units of textiles (accept 1.25 units of textiles per tonne of sugar)",
              "Answer in money terms = 0",
            ],
            model: `Opportunity cost is the next best alternative given up, measured in the other good.

Moving from C to D: textiles fall from 75 000 to 50 000 units.
75 000 - 50 000 = **25 000 units of textiles** given up to gain 20 000 tonnes of sugar.

Per tonne: 25 000 ÷ 20 000 = **1.25 units of textiles per tonne of sugar**.`,
          },
          {
            id: "as-economics-1-2",
            part: "1.5",
            paper: "P2",
            cmd: "Explain",
            marks: 3,
            stem: "Use the sugar and textiles table above.",
            q: "Using the data, explain what happens to the opportunity cost of sugar as more sugar is produced, and why this happens.",
            scheme: [
              "1 mark: opportunity cost rises (increasing opportunity cost)",
              "1 mark: use of data, e.g. each extra 20 000 tonnes of sugar costs 10 000, then 15 000, then 25 000, then 50 000 units of textiles",
              "1 mark: reason: resources are not equally suited to both goods, so the resources moved last are less productive in sugar",
            ],
            model: `The opportunity cost of sugar **rises** as more sugar is produced.

Data: each extra 20 000 tonnes of sugar costs 10 000 units of textiles (A to B), then 15 000 (B to C), then 25 000 (C to D), then 50 000 (D to E).

Why: factors of production are **not equally suited** to both goods. The first resources moved into sugar are the ones best at growing cane and worst at making textiles, so little textile output is lost. Later, skilled textile workers and machines have to be moved into sugar, where they are not productive, so a lot of textiles is given up for each extra tonne. This is why the PPC is **concave (bowed out)** to the origin.`,
          },
          {
            id: "as-economics-1-3",
            part: "1.2",
            paper: "P2",
            cmd: "Identify",
            marks: 2,
            stem: "Extract: Last year, 18% of young people on the island were unemployed. A minister said: \"The government should spend more on training young workers, because it is unfair that they cannot find jobs.\" A report found that firms which train their workers have 10% higher output per worker.",
            q: "Identify one positive statement and one normative statement in the extract.",
            scheme: [
              "1 mark: positive, e.g. '18% of young people were unemployed' or 'firms which train their workers have 10% higher output per worker'",
              "1 mark: normative, e.g. 'the government should spend more on training' or 'it is unfair that they cannot find jobs'",
            ],
            model: `**Positive** (can be tested against evidence): "Last year, 18% of young people on the island were unemployed."

**Normative** (a value judgement, uses "should"): "The government should spend more on training young workers."`,
          },
          {
            id: "as-economics-1-4",
            part: "1.6",
            paper: "P2",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "Explain why a free market is unlikely to provide a public good, and explain how a merit good differs from a public good.",
            scheme: [
              "Up to 4 marks: public good. Define non-rival and non-excludable (1 each). Free rider problem explained: people can benefit without paying, so they will not reveal their demand (1). Firms cannot earn revenue so there is missing market / no private provision (1).",
              "Up to 4 marks: merit good. Define merit good: more beneficial than consumers realise, so under-consumed in a free market (1). Cause: information failure (1). Difference: a merit good is rival and excludable, so a market will provide it, but too little (1). Example of each used correctly (1).",
              "Max 5 if only one half is answered.",
            ],
            model: `**Public good**
A public good is **non-rival** (one person's use does not reduce what is left for others) and **non-excludable** (people who do not pay cannot be stopped from benefiting). A lighthouse is an example.

Chain: because no ship can be excluded from the light, each ship owner knows they will benefit whether they pay or not, **so** they have an incentive to be a **free rider** and not pay, **which means** a private firm cannot collect revenue to cover its costs. **So** no firm will supply it, even though society values it. This is a **missing market**, a complete market failure.

**Merit good**
A merit good is one whose benefits are **greater than the consumer realises**, for example vaccinations or education. The cause is **information failure**: people underestimate the long-term benefit, **so** demand is lower than it should be, **which leads to** under-consumption in a free market.

**The difference**
- A merit good is **rival and excludable**: a school place can be sold and a non-payer can be refused. So the market **does** provide it, just not enough of it (partial market failure).
- A public good is not provided by the market **at all** (complete market failure), because of free riding.
- The problem with a merit good is information; the problem with a public good is the free rider.`,
          },
          {
            id: "as-economics-1-5",
            part: "1.4",
            paper: "P2",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether a mixed economy is the best way to allocate resources in a developing economy.",
            scheme: [
              "Analysis (up to 6 marks): explain how a mixed economy allocates resources (price mechanism for most goods; state provides public goods, merit goods, redistribution). Two developed chains, e.g. market part gives incentives and efficiency; state part corrects market failure such as under-provision of education and health.",
              "Analysis can include comparison with a market or planned economy.",
              "Evaluation (up to 6 marks): it depends on the balance between state and market, the quality of government (corruption, information), the stage of development, ability to raise tax revenue. Government failure risk. A justified conclusion is required for top marks.",
              "Max 6 for one-sided answer with no evaluation. Max 8 if no reference to a developing economy.",
            ],
            model: `**Definition**: a mixed economy allocates resources partly through the **price mechanism** (private sector) and partly through **government decisions** (public sector).

**Why it may be best (analysis)**
1. Market sector: in most markets, prices act as **signals and incentives**. If demand for mobile data rises, prices and profits rise, **so** firms invest and expand supply, **which means** resources move to what consumers want without the government needing all the information. This gives allocative and productive efficiency that a planned economy struggles to match.
2. State sector: in a developing economy many people cannot afford schooling or healthcare, **so** a pure market would under-provide these merit goods, **which leads to** a less skilled, less healthy workforce and slower growth. The government can provide them free, and also provide public goods such as roads and street lighting that the market would not supply at all. This raises productivity, shifting the PPC outward.
3. Equity: progressive taxes and transfers reduce the inequality that a pure market creates.

**Why it may not be (evaluation)**
- It **depends on the quality of government**. In a developing economy with weak institutions, corruption or poor information, state provision can be wasteful: this is **government failure**. Then a larger market share may allocate resources better.
- It **depends on the tax base**. Many developing economies have a large informal sector, so the government cannot raise enough tax to provide services well.
- "Mixed" covers a huge range. The real question is the **balance**: a state that runs airlines and hotels may be inefficient, while one that only runs schools, clinics and roads may be ideal.

**Judgement**: a mixed economy is likely to be the best system for a developing economy, because the market gives efficiency and incentives while the state fixes the most damaging market failures (education, health, infrastructure). However, it is only the best **if** the government is competent and focuses on areas where the market clearly fails; otherwise government failure can outweigh the benefits.`,
          },
        ],
        games: [
          { name: "Island Workers PPC", idea: "Each team runs a small island with 10 worker cards. Every card has a different output for fishing and for hotel services, so moving workers one by one traces a bowed-out PPC.", how: "Teams move one worker at a time from fishing to tourism, record total output of both, and plot the points live. Event cards (cyclone, training programme, new boats) then force them to redraw the curve or move inside it. The team that explains each change with the right term wins the round.", teaches: "1.1, 1.3, 1.5" },
          { name: "Rival or Excludable?", idea: "A 2x2 board (rival/non-rival, excludable/non-excludable) with Mauritian goods cards: a dholl puri, a public beach, a lighthouse, a toll road, password Wi-Fi, a flood barrier.", how: "Students place each card in a box and defend it. Then twist cards change the situation (the beach becomes crowded on Sunday, the Wi-Fi password is posted online) and they must move the card and say which type of good it has become (public, quasi-public, private, merit).", teaches: "1.6" },
        ],
      },
      "2": {
        gaps: "The notes gave the elasticity formulas but not how to work out percentage changes, how to read signs, how PES and PED affect who pays a tax, or how to calculate consumer surplus from a triangle.",
        quick: `## Must-know definitions
- **Price elasticity of demand (PED)**: the responsiveness of quantity demanded to a change in the good's own price.
- **Income elasticity of demand (YED)**: the responsiveness of quantity demanded to a change in income.
- **Cross elasticity of demand (XED)**: the responsiveness of quantity demanded of one good to a change in the price of another good.
- **Consumer surplus**: the difference between the total amount consumers are willing to pay and the amount they actually pay.

## Common mistakes
- Using the new value as the base. **% change = (new - old) ÷ old × 100.**
- Dropping the sign on YED and XED. The sign is the answer: + normal or substitute, - inferior or complement. (PED is negative, but you may describe its size without the sign.)
- Saying "demand is inelastic, so demand does not change". Inelastic means quantity changes by a **smaller percentage** than price.
- Drawing both curves shifting when the question only changes one side of the market.
- When both demand and supply shift, stating a definite change in both price and quantity. One of them is usually **indeterminate**.

## Exam technique
- Calculations: write the formula, the two % changes, then the answer to 1 or 2 decimal places with its sign, then **interpret** it in words (one mark is often for the interpretation).
- Total revenue test: TR = P × Q. Show TR before and after to prove whether demand is elastic.
- Consumer surplus from a straight-line demand curve = ½ × base × height (the triangle between the curve and the price).
- Diagrams: label P, Q, D, S, the old and new equilibria (P1 Q1, P2 Q2) and an arrow for the shift.`,
        questions: [
          {
            id: "as-economics-2-1",
            part: "2.2",
            paper: "P2",
            cmd: "Calculate",
            marks: 2,
            stem: "Dodo Bubble Tea is a café in Quatre Bornes. It cut the price of a large bubble tea from Rs 100 to Rs 80. Daily sales rose from 200 cups to 260 cups. Over the same period, a nearby café, Kafe Lagon, saw its sales of iced coffee fall by 10%, while its own prices did not change.",
            q: "Calculate the price elasticity of demand for Dodo Bubble Tea's large bubble tea.",
            scheme: [
              "1 mark: correct percentage changes: quantity +30%, price -20%",
              "1 mark: PED = -1.5 (accept 1.5)",
              "Correct answer with no working = 2 marks",
            ],
            model: `PED = % change in quantity demanded ÷ % change in price

% change in Qd = (260 - 200) ÷ 200 × 100 = **+30%**
% change in P = (80 - 100) ÷ 100 × 100 = **-20%**

PED = 30 ÷ -20 = **-1.5** (price elastic).`,
          },
          {
            id: "as-economics-2-2",
            part: "2.2",
            paper: "P2",
            cmd: "Explain",
            marks: 3,
            stem: "Use the Dodo Bubble Tea extract above.",
            q: "Using the data, explain whether the price cut increased Dodo Bubble Tea's total revenue from large bubble tea.",
            scheme: [
              "1 mark: TR before = Rs 100 × 200 = Rs 20 000",
              "1 mark: TR after = Rs 80 × 260 = Rs 20 800, so revenue rose by Rs 800",
              "1 mark: explanation: demand is price elastic (PED > 1 ignoring sign), so the % rise in quantity is greater than the % fall in price",
            ],
            model: `Total revenue = price × quantity.

- Before: Rs 100 × 200 = **Rs 20 000**
- After: Rs 80 × 260 = **Rs 20 800**

Revenue **rose by Rs 800**. This happened because demand is **price elastic** (PED = -1.5): the 30% rise in cups sold was bigger than the 20% fall in price, so the gain from extra customers outweighed the loss from charging each customer less.`,
          },
          {
            id: "as-economics-2-3",
            part: "2.2",
            paper: "P2",
            cmd: "Calculate",
            marks: 3,
            stem: "Use the Dodo Bubble Tea extract above.",
            q: "Calculate the cross elasticity of demand between Kafe Lagon's iced coffee and Dodo Bubble Tea's large bubble tea, and explain what your answer shows.",
            scheme: [
              "1 mark: XED = % change in Qd of iced coffee ÷ % change in price of bubble tea = -10 ÷ -20",
              "1 mark: XED = +0.5",
              "1 mark: positive, so the goods are substitutes; less than 1, so they are weak (not close) substitutes",
            ],
            model: `XED = % change in Qd of iced coffee ÷ % change in price of bubble tea
= -10% ÷ -20% = **+0.5**

The sign is **positive**, so the two drinks are **substitutes**: when bubble tea became cheaper, some customers switched away from iced coffee. The value is below 1, so they are only **weak substitutes**: iced coffee sales fell by a smaller percentage than the price of bubble tea.`,
          },
          {
            id: "as-economics-2-4",
            part: "2.4",
            paper: "P2",
            cmd: "Explain",
            marks: 4,
            stem: "A cyclone destroys a large part of the island's pineapple crop. Demand for pineapples is unchanged.",
            q: "With the help of a demand and supply diagram, explain the effect of the cyclone on the equilibrium price and quantity of pineapples and on consumer surplus.",
            scheme: [
              "1 mark: correctly labelled diagram with supply shifting left (S1 to S2) and new equilibrium shown",
              "1 mark: price rises and quantity falls",
              "1 mark: mechanism: at the old price there is excess demand, so price is bid up, rationing the smaller supply",
              "1 mark: consumer surplus falls (consumers pay more and buy fewer), with reference to the area on the diagram",
            ],
            model: `**Diagram**: price on the vertical axis, quantity of pineapples on the horizontal axis. Downward-sloping D. Supply shifts **left** from S1 to S2 (arrow). Equilibrium moves from P1 Q1 to P2 Q2, with P2 higher and Q2 lower.

**Chain**: the cyclone destroys crops, **so** fewer pineapples can be supplied at every price (S shifts left). At the old price P1 there is now **excess demand**, **so** buyers compete and the price is bid up to P2. The higher price **rations** the smaller supply and quantity falls to Q2.

**Consumer surplus** is the area below the demand curve and above the price. It **falls**, from the triangle above P1 to the smaller triangle above P2, because consumers pay a higher price and buy fewer pineapples.`,
          },
          {
            id: "as-economics-2-5",
            part: "2.2, 2.3",
            paper: "P2",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether knowledge of price elasticity of demand is useful to a business that wants to increase its total revenue.",
            scheme: [
              "Analysis (up to 6 marks): define PED; explain the link between PED and TR (inelastic: raise price; elastic: cut price; unitary: no change); diagram of TR rectangles on elastic and inelastic curves; link to determinants (substitutes, habit, time).",
              "Can extend to YED/XED for forecasting and to price discrimination between groups with different PED.",
              "Evaluation (up to 6 marks): estimates are based on past data and may be inaccurate; PED changes over time and along the curve; ceteris paribus rarely holds (rivals react, incomes change); revenue is not profit, costs matter; other objectives. Justified conclusion needed for top marks.",
              "Max 6 with no evaluation.",
            ],
            model: `**Definition**: PED measures how responsive quantity demanded is to a change in the good's own price.

**Why it is useful (analysis)**
- **Inelastic demand (PED < 1)**: if a bus company knows demand for peak-time fares is inelastic (commuters have few substitutes), it can raise the price. Quantity falls by a smaller % than price rises, **so** total revenue rises. Diagram: steep demand curve; the TR rectangle gained from the higher price is bigger than the rectangle lost from fewer passengers.
- **Elastic demand (PED > 1)**: a café facing many rivals has elastic demand. A price cut attracts many customers from rivals, **so** the % rise in quantity is bigger than the % fall in price, **which means** TR rises. Raising price here would lose revenue.
- **Different groups**: if the business knows students are more price sensitive than office workers, it can charge students less and office workers more, raising revenue from both groups (price discrimination).

**Limits (evaluation)**
- **Estimates may be wrong**: PED is calculated from past data. Consumers' habits and the number of substitutes change, so last year's PED may not hold now.
- **Ceteris paribus does not hold**: if a café cuts price and rivals copy, the expected rise in quantity does not happen. PED tells you nothing about how competitors will react.
- **PED changes along a straight-line demand curve**: a price rise may move the firm into the elastic part of the curve, where further rises lose revenue.
- **Revenue is not profit**: extra sales from a price cut also raise costs. A firm that wants profit needs cost data too.

**Judgement**: PED is useful because it tells the business **which direction** to move price to raise revenue, and this is reliable when the estimate is recent and rivals are unlikely to react (for example a firm with few close substitutes). It is less useful in competitive markets where rivals respond quickly. So it is a helpful guide but must be used with up-to-date data and knowledge of competitors' behaviour.`,
          },
        ],
        games: [
          { name: "Price Tag Poker", idea: "Each student runs a stall (bubble tea, school uniforms, petrol, phone cases). Hidden PED cards decide how customers respond to price changes.", how: "Each round students secretly choose to raise, cut or hold price. The teacher reveals customer numbers from the hidden PED. Students calculate TR, then must guess their PED value from the data. Points for revenue and for the correct elasticity guess.", teaches: "2.2" },
          { name: "Shock Market", idea: "A live demand and supply board for a Mauritian market (pineapples, hotel rooms, taxi rides). News cards hit both sides of the market.", how: "Teams draw a news card (cyclone, school holidays, fuel price rise, new road) and must drag the right curve, the right direction, then say what happens to price, quantity and consumer surplus. Double-shock cards (both curves move) score extra if they spot the indeterminate variable.", teaches: "2.1, 2.4, 2.5" },
        ],
      },
      "3": {
        gaps: "The notes listed policies but did not show how to calculate tax incidence and revenue from data, how to read a Gini value, or the exact chain for why a maximum price creates a shortage.",
        quick: `## Must-know definitions
- **Maximum price**: a legal upper limit on price. It only has an effect if set **below** equilibrium.
- **Minimum price**: a legal lower limit on price. It only has an effect if set **above** equilibrium.
- **Specific (unit) tax**: a fixed amount per unit (supply shifts parallel). **Ad valorem tax**: a percentage of price (supply pivots).
- **Incidence of a tax**: how the burden of the tax is shared between consumers and producers.
- **Progressive tax**: the proportion of income paid in tax rises as income rises. **Regressive**: the proportion falls as income rises.

## Common mistakes
- Drawing a maximum price above equilibrium and still showing a shortage.
- Shifting the demand curve for a tax on producers. The supply curve shifts up/left by the amount of the tax.
- Saying "the consumer pays all the tax". Only if demand is perfectly inelastic.
- Mixing up income (a flow) and wealth (a stock).

## Exam technique
- Tax incidence from data: consumer share per unit = new price - old price. Producer share = tax - consumer share. Tax revenue = tax per unit × **new** quantity.
- Subsidy: cost to government = subsidy per unit × new quantity.
- Gini coefficient: closer to 0 = more equal. Compare two values and say which is more unequal, then link to policy.
- Every "assess a policy" answer should name at least one **unintended consequence** (black market, surplus, disincentive, poverty trap) and one factor it "depends on" (PED, PES, size of tax, enforcement).`,
        questions: [
          {
            id: "as-economics-3-1",
            part: "3.2",
            paper: "P2",
            cmd: "Calculate",
            marks: 3,
            stem: "The government introduces a specific tax of Rs 10 per bottle on sugary soft drinks. Before the tax, the price was Rs 50 and 1 000 bottles were sold per day in a town. After the tax, the price rose to Rs 58 and sales fell to 900 bottles per day.",
            q: "Calculate the share of the tax per bottle paid by consumers and the daily tax revenue received by the government.",
            scheme: [
              "1 mark: consumers pay Rs 8 per bottle (Rs 58 - Rs 50), or 80% of the tax",
              "1 mark: method for revenue: tax per unit × new quantity",
              "1 mark: revenue = Rs 10 × 900 = Rs 9 000 per day",
            ],
            model: `**Consumer share**: price rose from Rs 50 to Rs 58, so consumers pay **Rs 8** of the Rs 10 tax (80%). Producers pay the remaining Rs 2.

**Tax revenue** = tax per unit × quantity sold after the tax
= Rs 10 × 900 = **Rs 9 000 per day**.`,
          },
          {
            id: "as-economics-3-2",
            part: "3.2",
            paper: "P2",
            cmd: "Explain",
            marks: 2,
            stem: "Use the soft drinks extract above.",
            q: "Explain why consumers paid most of the tax.",
            scheme: [
              "1 mark: demand for sugary drinks is price inelastic (quantity fell by only 10% while price rose 16%)",
              "1 mark: so producers can pass most of the tax on as a higher price without losing many sales",
            ],
            model: `Demand for sugary drinks is **price inelastic**: price rose by 16% but quantity fell by only 10%. Because consumers are not very responsive (habit, few close substitutes), producers can **pass most of the tax on** in a higher price without losing many sales, so the consumer bears the larger share.`,
          },
          {
            id: "as-economics-3-3",
            part: "3.2",
            paper: "P2",
            cmd: "Explain",
            marks: 4,
            stem: "To help poor households, the government sets a maximum price for rice of Rs 40 per kg. The free market equilibrium price is Rs 55 per kg.",
            q: "With the help of a diagram, explain the likely effects of this maximum price on the market for rice.",
            scheme: [
              "1 mark: diagram with maximum price line drawn below equilibrium, Qs and Qd marked",
              "1 mark: lower price raises quantity demanded and reduces quantity supplied",
              "1 mark: shortage (excess demand) of Qd - Qs",
              "1 mark: consequence: queues, rationing by first come first served, black market at a price above Rs 40, or suppliers leaving the market",
            ],
            model: `**Diagram**: normal D and S for rice with equilibrium at Rs 55. A horizontal line at Rs 40 (below equilibrium) labelled "maximum price". Mark Qs where the line meets S and Qd where it meets D; the gap Qd - Qs is the **shortage**.

**Chain**: at Rs 40, rice is cheaper, **so** households want to buy more (quantity demanded rises to Qd). Farmers and importers earn less per kg, **so** they supply less (Qs). **This creates a shortage**: there is not enough rice for everyone who wants it at Rs 40.

**Consequences**: because price can no longer ration, rice is rationed by **queues** or by who arrives first. Some sellers may sell illegally above Rs 40 on a **black market**, so the poorest may still not get rice. The policy helps those who do buy rice but reduces the total amount available.`,
          },
          {
            id: "as-economics-3-4",
            part: "3.1, 3.2",
            paper: "P2",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "Explain why a merit good such as health check-ups is under-consumed in a free market, and how a government subsidy to providers could increase consumption.",
            scheme: [
              "Up to 4 marks: merit good defined; information failure: consumers underestimate the benefits; demand lower than it would be with full information; so quantity consumed is below the level that would be best for the individual and society.",
              "Up to 4 marks: subsidy explained with diagram: supply shifts right/down by the subsidy; price falls; quantity rises from Q1 to Q2; consumer and producer shares of the subsidy; cost to government shown as a rectangle.",
              "Max 5 without a diagram or clear diagram description.",
            ],
            model: `**Why it is under-consumed**
A merit good is a good whose benefits are greater than consumers realise. Health check-ups catch illness early, but many people feel healthy and **underestimate the benefit** (information failure). **So** their demand is lower than it would be with full information, **which leads to** fewer check-ups than is best for them and for society (an untreated illness later costs much more).

**How a subsidy helps**
A subsidy is a payment from the government to producers per unit supplied.

**Diagram**: price on the vertical axis, quantity of check-ups on the horizontal. Supply shifts **right/down** from S to S + subsidy by the amount of the subsidy (vertical distance). Equilibrium moves from P1 Q1 to P2 Q2: lower price, higher quantity. The **cost to the government** is the subsidy per unit × Q2 (a rectangle between the two supply curves).

**Chain**: the subsidy lowers clinics' costs of each check-up, **so** they are willing to supply more at each price, **so** the price to patients falls, **which leads to** more people choosing to have check-ups. Consumption moves closer to the level people would choose with full information.

How much consumption rises **depends on PED**: if demand is price inelastic (people do not value check-ups much whatever the price), a subsidy may need to be combined with information campaigns.`,
          },
          {
            id: "as-economics-3-5",
            part: "3.3",
            paper: "P2",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether a more progressive income tax is the most effective way for a government to reduce income inequality.",
            scheme: [
              "Analysis (up to 6 marks): define progressive tax and income inequality (Lorenz/Gini); explain how a higher marginal rate on high incomes narrows post-tax income gaps; revenue can fund transfers to the poor; other policies compared: transfer payments, minimum wage, state provision of education and health, wealth taxes.",
              "Evaluation (up to 6 marks): disincentive effects to work, invest, or stay in the country; tax avoidance and evasion; large informal sector means low-paid workers are outside the tax system so income tax barely touches the bottom; does not change wealth inequality; long-term policies such as education may tackle causes. Justified conclusion.",
              "Max 6 if one-sided.",
            ],
            model: `**Definitions**: a progressive income tax takes a higher **proportion** of income as income rises. Income inequality is the unequal distribution of income between households, measured by the Gini coefficient (0 = equal, 1 = completely unequal).

**Why it can be effective (analysis)**
- Raising the top rate means high earners keep a smaller share of each extra rupee, **so** the gap between top and bottom **post-tax** incomes narrows, **which lowers** the Gini coefficient directly.
- The extra revenue can fund **transfer payments** (pensions, child benefits) for low-income households, **so** inequality is reduced from both ends.

**Other policies may be better (analysis and evaluation)**
- **Transfers and state provision** target the poor directly. Free education and health raise the skills of low-income children, **so** their future earning power rises. This tackles the **cause** of inequality, not just the symptom.
- A **minimum wage** raises the bottom of the pay scale, though it may cost some jobs.

**Limits of progressive tax**
- **Disincentives**: very high marginal rates may reduce effort, investment and enterprise, or cause skilled workers to emigrate, shrinking the tax base.
- **Avoidance and evasion**: high earners may move income into lightly taxed forms.
- **Developing economy context**: many low-income workers are in the informal sector and pay no income tax, so the tax mainly squeezes the top and does little for the bottom unless revenue is spent well.
- It reduces **income** inequality but not **wealth** inequality (property, shares).

**Judgement**: a progressive income tax is effective at narrowing post-tax income gaps quickly, but on its own it is not the **most** effective policy. Its impact depends on how the revenue is spent and on avoiding large disincentive effects. The most effective approach combines moderate progressive taxation with targeted transfers and long-term spending on education and health, because these raise the earning power of the poor.`,
          },
        ],
        games: [
          { name: "Tax Split", idea: "A drag-the-tax-wedge simulator: students place a Rs tax on a market and choose how steep demand and supply are.", how: "Given a product card (cigarettes, airline tickets, luxury watches, rice) students set the slopes they think fit, then the game draws the tax wedge and shows how much consumers and producers pay. They score if their elasticity choice matches the product and they correctly calculate revenue and each group's share.", teaches: "3.2" },
          { name: "Black Market Bazaar", idea: "A classroom role-play of a maximum price on a scarce good. Buyers hold cards with different willingness to pay, sellers hold cards with different minimum prices.", how: "Round 1 trades freely and finds the equilibrium. Round 2 imposes a legal maximum price: students see the queue form, some buyers go home empty-handed, and secret side deals appear. Debrief: count the shortage, compare who got the goods, and discuss whether the poor were helped.", teaches: "3.1, 3.2, 3.3" },
        ],
      },
      "4": {
        gaps: "The notes did not show a worked weighted price index, a step-by-step nominal-to-real GDP conversion, or the reasons why AD slopes down and which AS shape to use when explaining a shift.",
        quick: `## Must-know definitions
- **Gross domestic product (GDP)**: the total value of goods and services produced within a country in a year.
- **Real GDP**: GDP adjusted for inflation, so it measures changes in the volume of output.
- **Aggregate demand (AD)**: total planned spending on an economy's goods and services at each price level: C + I + G + (X - M).
- **Short-run aggregate supply (SRAS)**: total output firms are willing to supply at each price level when factor prices (such as wages) are fixed.
- **Cyclical (demand-deficient) unemployment**: unemployment caused by a lack of aggregate demand.

## Common mistakes
- Treating a rise in nominal GDP as growth. If prices rose faster, real output fell.
- Explaining the downward slope of AD with "people buy more when prices fall" (that is the micro demand curve). Use the **wealth (real balance) effect**, **interest rate effect** and **international trade effect**.
- Shifting AD for a change in the price level. A price level change is a **movement along** AD.
- Calling any price rise inflation. Inflation is a **sustained** rise in the **general** price level.

## Exam technique
- **Real value = nominal value × (base-year index ÷ current-year index).**
- **Weighted price index** = Σ (weight × price index) ÷ Σ weights. Inflation = new index - 100 when the base is 100.
- % change in real GDP per head needs **both** an inflation and a population adjustment: show each step.
- AD/AS diagram: label axes "Price level" and "Real output (real GDP)". State which AS model you use; the effect of an AD shift depends on spare capacity.`,
        questions: [
          {
            id: "as-economics-4-1",
            part: "4.1",
            paper: "P2",
            cmd: "Calculate",
            marks: 3,
            stem: "Data for an island economy:\n\n| | Year 1 | Year 2 |\n|---|---|---|\n| Nominal GDP (Rs bn) | 500 | 550 |\n| Price index (Year 1 = 100) | 100 | 104 |\n| Population (m) | 1.25 | 1.26 |",
            q: "Calculate the percentage change in real GDP between Year 1 and Year 2. Give your answer to two decimal places.",
            scheme: [
              "1 mark: real GDP Year 2 = 550 × 100 ÷ 104 = Rs 528.85 bn (accept 528.8)",
              "1 mark: method: (528.85 - 500) ÷ 500 × 100",
              "1 mark: 5.77%",
              "Answer of 10% (nominal growth) = 0",
            ],
            model: `Real GDP Year 2 (at Year 1 prices) = 550 × (100 ÷ 104) = **Rs 528.85 bn**

% change = (528.85 - 500) ÷ 500 × 100 = **5.77%**

Nominal GDP rose by 10%, but 4% of that was inflation, so real output grew by about 5.77%.`,
          },
          {
            id: "as-economics-4-2",
            part: "4.1",
            paper: "P2",
            cmd: "Explain",
            marks: 3,
            stem: "Use the data in the table above.",
            q: "Real GDP per head rose from Rs 400 000 to about Rs 419 700. Explain two reasons why this may overstate the rise in living standards.",
            scheme: [
              "Up to 2 marks for each reason explained (1 for identifying, 1 for development), max 3",
              "Reasons: income may be unequally distributed so most people did not gain; growth may come with more pollution or longer working hours; output may include spending on goods that do not raise welfare (e.g. repairing cyclone damage); quality of public services not shown",
            ],
            model: `1. **Distribution**: real GDP per head is an average. If most of the extra income went to a small group (for example hotel owners), the typical household may be no better off, so living standards for most people rose by less than the figure suggests.

2. **Quality of life**: the extra output may have come from people working longer hours or from activities that increase pollution and congestion. GDP counts the output but not the lost leisure or the environmental damage, so welfare rises by less than GDP per head.`,
          },
          {
            id: "as-economics-4-3",
            part: "4.6",
            paper: "P2",
            cmd: "Calculate",
            marks: 3,
            stem: "A simple consumer price index for the island has three categories. Year 1 = 100.\n\n| Category | Weight | Price index Year 2 |\n|---|---|---|\n| Food | 40 | 110 |\n| Transport | 35 | 95 |\n| Housing | 25 | 104 |",
            q: "Calculate the rate of inflation between Year 1 and Year 2.",
            scheme: [
              "1 mark: weighted values: 40 × 110 = 4 400; 35 × 95 = 3 325; 25 × 104 = 2 600",
              "1 mark: total 10 325 ÷ 100 = 103.25",
              "1 mark: inflation = 3.25%",
              "Simple average of the three indices (103) = max 1",
            ],
            model: `Weighted index = Σ (weight × index) ÷ Σ weights

- Food: 40 × 110 = 4 400
- Transport: 35 × 95 = 3 325
- Housing: 25 × 104 = 2 600

Total = 10 325. Weights total 100, so index = 10 325 ÷ 100 = **103.25**

Inflation = 103.25 - 100 = **3.25%**. (Transport prices fell, but food has the biggest weight, so the general price level still rose.)`,
          },
          {
            id: "as-economics-4-4",
            part: "4.3",
            paper: "P2",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "With the help of an AD/AS diagram, explain how a fall in consumer confidence could affect real output, the price level and unemployment.",
            scheme: [
              "Up to 2 marks: define AD and consumer confidence; consumption is the largest component of AD.",
              "Up to 3 marks: chain: lower confidence, households save more and spend less (especially on durables), firms cut output and may cut investment, AD shifts left.",
              "Up to 2 marks: accurate diagram: AD1 to AD2, with equilibrium real output and price level falling; axes correctly labelled.",
              "Up to 1 mark: link to cyclical unemployment: lower output means firms need fewer workers (derived demand).",
              "Credit discussion that the size of the fall in price level depends on the shape of AS / spare capacity.",
            ],
            model: `**Definitions**: aggregate demand is total planned spending: C + I + G + (X - M). Consumer confidence is how optimistic households feel about their future incomes and jobs.

**Chain**: if households expect job losses, they become cautious, **so** they save more and delay buying cars, furniture and phones. Consumption (C), the largest part of AD, falls, **so** AD shifts **left**. Firms see lower sales, **so** they cut output, **which leads to** lower real GDP. Firms may also cancel investment (I) because they expect weak demand, pushing AD further left.

**Diagram**: vertical axis "Price level", horizontal axis "Real output". Upward-sloping SRAS. AD shifts left from AD1 to AD2 (arrow). Equilibrium moves from Y1, P1 to Y2, P2: real output falls and the price level falls (or rises more slowly).

**Unemployment**: labour is a **derived demand**. With lower output, firms need fewer workers, **so** they stop hiring or lay workers off, **which causes** **cyclical (demand-deficient) unemployment** to rise.

How much the price level falls **depends on spare capacity**: on the flat part of a Keynesian AS curve, the fall in AD mainly reduces output and jobs, with little effect on prices.`,
          },
          {
            id: "as-economics-4-5",
            part: "4.6",
            paper: "P2",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether cost-push inflation is more harmful to an economy than demand-pull inflation.",
            scheme: [
              "Analysis (up to 6 marks): define both; AD/AS diagrams: demand-pull = AD right, output rises with price level; cost-push = SRAS left, output falls while price level rises (stagflation risk); consequences of each: falling real incomes, lower competitiveness, uncertainty, unemployment with cost-push.",
              "Evaluation (up to 6 marks): depends on the size and duration of the inflation; whether it is a one-off supply shock (e.g. oil price) or persistent; demand-pull near full capacity can cause overheating and a wage-price spiral; policy dilemma is harder with cost-push; inflation expectations matter. Justified conclusion.",
              "Max 6 if only one type explained.",
            ],
            model: `**Definitions**: **demand-pull inflation** is caused by aggregate demand growing faster than the economy's capacity to produce. **Cost-push inflation** is caused by rising costs of production (wages, imported oil, raw materials) shifting SRAS to the left.

**Why cost-push may be more harmful (analysis)**
- **Diagram**: SRAS shifts left from SRAS1 to SRAS2. The price level **rises** and real output **falls**. So the economy gets inflation **and** falling output and rising unemployment at the same time (stagflation).
- With demand-pull (AD shifts right), output and employment **rise** along with prices, so at least jobs and incomes are growing.
- **Policy dilemma**: with cost-push, raising interest rates to fight inflation reduces AD further and deepens the fall in output. Cutting rates to protect jobs makes inflation worse. Demand-pull is easier to treat: reducing AD lowers inflation without the same conflict.
- For a small island economy that imports most of its fuel and food, a rise in world prices also **worsens the current account** and cuts real incomes, especially for the poor.

**Why demand-pull can also be harmful (evaluation)**
- If AD keeps rising near full capacity, the economy **overheats**: firms bid up wages, workers expect higher prices, and a **wage-price spiral** can make inflation persistent. This can lead to a sharp recession later when policy has to tighten.
- Demand-pull inflation sucks in imports and may also worsen the current account.

**It depends on**
- **Duration**: a one-off oil price rise may cause a short burst of cost-push inflation that fades. Demand-pull that is allowed to continue may become embedded in **expectations**.
- **Size**: low and stable demand-pull inflation (around 2%) is not very harmful.
- Whether workers respond to cost-push by demanding higher wages, turning it into a spiral.

**Judgement**: in the short run cost-push inflation is usually more harmful, because it combines rising prices with falling output and jobs and leaves policymakers with no easy option. However, persistent demand-pull inflation can become just as damaging if expectations rise. The harm depends more on how long the inflation lasts and how expectations react than on its original cause.`,
          },
        ],
        games: [
          { name: "Basket Builder", idea: "Students build the island's CPI basket by deciding weights from fictional household spending diaries, then watch prices change month by month.", how: "Teams get spending diaries for different households (student, retired couple, family of five) and set weights. Monthly price shocks arrive (fuel up, mobile data down, rice up). Each team calculates its weighted index; the class then compares why the same price changes give different inflation rates for different households.", teaches: "4.6" },
          { name: "AD/AS Headlines", idea: "A drag-and-drop AD/AS diagram where every news headline must be turned into the correct curve shift and a three-link chain.", how: "Headlines appear (consumer confidence falls, oil price doubles, new port opens, world tourism booms). Students pick AD, SRAS or LRAS, the direction, and build the chain from three blocks (cause, mechanism, effect on output/price level/unemployment). Wrong curve = the economy 'crashes' on screen.", teaches: "4.2, 4.3, 4.5, 4.6" },
        ],
      },
      "5": {
        gaps: "The notes did not separate a budget deficit (a flow) from the national debt (a stock), did not explain how automatic stabilisers actually work in a recession, and did not give a full transmission chain for an interest rate change.",
        quick: `## Must-know definitions
- **Fiscal policy**: the use of government spending and taxation to influence aggregate demand and the economy.
- **Monetary policy**: the use of interest rates, the money supply and the exchange rate to influence the economy, usually by the central bank.
- **Supply-side policy**: policies that aim to increase the productive capacity of the economy (shift LRAS right).
- **Budget deficit**: government spending exceeds tax revenue in a **year** (a flow). **National debt**: the **total** amount the government owes from past borrowing (a stock).
- **Automatic stabiliser**: spending or tax revenue that changes with the economic cycle without any new government decision.

## Common mistakes
- Saying a budget surplus means the national debt is zero. A surplus only means the debt is being reduced.
- Saying higher interest rates "reduce inflation" with no mechanism. You need at least borrowing/saving -> spending -> AD -> price level.
- Treating supply-side policies as quick. Most take years.
- Forgetting that cutting income tax also affects AD (demand side) as well as incentives (supply side).

## Exam technique
- Interest rate chain: rate up -> borrowing dearer, saving more rewarding, mortgage payments up -> C and I fall -> AD shifts left -> lower demand-pull pressure. Add the exchange rate route: rate up -> inflow of hot money -> currency appreciates -> imports cheaper, exports dearer.
- For "fiscal vs monetary" essays, compare on: **speed** (time lags), **targeting**, **side effects** (debt, crowding out, exchange rate) and **the cause** of the problem.
- Supply-side: always say market-based or interventionist and give an example of each.`,
        questions: [
          {
            id: "as-economics-5-1",
            part: "5.2",
            paper: "P2",
            cmd: "Explain",
            marks: 2,
            stem: "Extract: The island's government spent Rs 160 bn and collected Rs 140 bn in tax revenue this year. Its total borrowing from past years now stands at Rs 1 000 bn.",
            q: "Using the extract, explain the difference between a budget deficit and the national debt.",
            scheme: [
              "1 mark: budget deficit is the excess of spending over revenue in one year: Rs 160 bn - Rs 140 bn = Rs 20 bn",
              "1 mark: national debt is the total accumulated borrowing, Rs 1 000 bn; the deficit adds to the debt",
            ],
            model: `The **budget deficit** is the amount by which government spending exceeds tax revenue in **one year**: Rs 160 bn - Rs 140 bn = **Rs 20 bn**.

The **national debt** is the **total** the government owes from all past borrowing: **Rs 1 000 bn**. This year's Rs 20 bn deficit will be added to it.`,
          },
          {
            id: "as-economics-5-2",
            part: "5.3",
            paper: "P2",
            cmd: "Explain",
            marks: 4,
            stem: "The central bank raises its policy interest rate from 4.5% to 5.5% because inflation is 6%, above its target.",
            q: "Explain how this rise in the interest rate might reduce inflation.",
            scheme: [
              "1 mark: borrowing becomes more expensive / saving more attractive",
              "1 mark: consumption (especially credit-financed durables) and investment fall; households with variable-rate loans have less disposable income",
              "1 mark: AD shifts left / grows more slowly",
              "1 mark: lower demand-pull pressure, so the price level rises more slowly; or exchange rate appreciates making imports cheaper",
            ],
            model: `A higher interest rate makes **borrowing more expensive** and **saving more rewarding**. **So** households borrow less to buy cars and appliances, and people with loans at variable rates have higher repayments and less disposable income. Firms also find investment projects less profitable at a higher cost of borrowing.

**This means** consumption and investment fall, **so** AD shifts left (or grows more slowly). With less spending chasing goods and services, firms have less room to raise prices, **so** demand-pull inflation falls.

A second route: higher rates can attract **hot money** inflows, **so** the currency appreciates, **which makes** imported food and fuel cheaper in rupees, reducing imported inflation.`,
          },
          {
            id: "as-economics-5-3",
            part: "5.2",
            paper: "P2",
            cmd: "Explain",
            marks: 2,
            stem: null,
            q: "Explain how unemployment benefit acts as an automatic stabiliser during a recession.",
            scheme: [
              "1 mark: in a recession unemployment rises, so spending on unemployment benefit rises automatically without a policy decision",
              "1 mark: this supports household incomes and consumption, so the fall in AD is smaller",
            ],
            model: `In a recession, more people lose their jobs, **so** government spending on unemployment benefit **rises automatically**, with no new decision by the government. This keeps some income in the hands of unemployed households, **so** they keep spending on essentials, **which limits** the fall in consumption and AD and makes the recession less severe.`,
          },
          {
            id: "as-economics-5-4",
            part: "5.4",
            paper: "P2",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "Explain the difference between market-based and interventionist supply-side policies, and explain how one policy of each type could increase an economy's productive capacity.",
            scheme: [
              "Up to 2 marks: define supply-side policy (raising productive capacity, LRAS right) and the difference: market-based policies reduce government involvement and strengthen incentives; interventionist policies involve government spending or action to improve factor quality.",
              "Up to 3 marks: one market-based policy developed, e.g. cutting corporation tax raises post-tax returns, encourages investment, raises capital stock and productivity.",
              "Up to 3 marks: one interventionist policy developed, e.g. government-funded training improves skills and labour productivity and reduces structural unemployment.",
              "Credit LRAS diagram shifting right.",
            ],
            model: `**Supply-side policies** aim to increase the economy's **productive capacity**, shifting LRAS (and the PPC) to the right.

- **Market-based** policies try to make markets work better by **reducing** government involvement and improving incentives: tax cuts, deregulation, privatisation, reducing union power.
- **Interventionist** policies involve the government **spending or acting directly** to improve the quality and quantity of factors: education and training, infrastructure, research grants.

**Market-based example: cutting corporation tax**
Lower corporation tax means firms keep more of their profit, **so** the expected return on new investment rises, **which encourages** firms (including foreign multinationals) to invest in machinery and technology. A larger and more modern capital stock raises output per worker, **so** the economy can produce more: LRAS shifts right.

**Interventionist example: government-funded vocational training**
The government funds courses in ICT and engineering, **so** workers gain skills that firms need, **which raises** labour productivity and allows workers from declining industries (for example textiles) to move into growing ones, reducing structural unemployment. More effective labour means higher potential output: LRAS shifts right.

**Diagram**: LRAS1 shifts right to LRAS2; with unchanged AD, real output rises and the price level falls.`,
          },
          {
            id: "as-economics-5-5",
            part: "5.2, 5.3",
            paper: "P2",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether fiscal policy is more effective than monetary policy in reducing unemployment during a recession.",
            scheme: [
              "Analysis (up to 6 marks): expansionary fiscal policy (G up, T down) raises AD directly, creating jobs; can be targeted at regions or sectors. Expansionary monetary policy (lower rates, more money supply) raises C and I via cheaper borrowing and may depreciate the currency to raise net exports. AD/AS diagram showing AD shifting right and output rising.",
              "Evaluation (up to 6 marks): time lags (fiscal: decision and implementation lags; monetary: transmission lag); confidence: in a deep recession lower rates may not raise borrowing; rates may already be near zero; fiscal limited by existing debt and crowding out; works only for cyclical unemployment, not structural; size of the multiplier and import leakages in a small open economy. Justified conclusion.",
            ],
            model: `**Definitions**: fiscal policy uses government spending and taxation; monetary policy uses interest rates and the money supply. In a recession the main problem is **cyclical (demand-deficient) unemployment**, so both aim to raise AD.

**Fiscal policy (analysis)**
Higher government spending on roads or schools is itself part of AD, **so** it directly creates jobs for construction workers. Their extra spending then raises demand elsewhere. Tax cuts raise disposable income, **so** consumption rises. Fiscal policy can also be **targeted**: spending can go to the regions or sectors with the highest unemployment.

**Monetary policy (analysis)**
Lower interest rates make borrowing cheaper, **so** firms invest more and households spend more on credit, **which shifts** AD right. Lower rates can also cause the currency to depreciate, **so** exports become more competitive.

**Diagram**: AD shifts right from AD1 to AD2; real output rises from Y1 to Y2, so firms need more workers.

**Evaluation**
- **Confidence**: in a deep recession, firms and households may not borrow even at low rates because they expect weak demand. Monetary policy is then like "pushing on a string", and if rates are already near zero there is little room to cut. Fiscal spending does not rely on private decisions to borrow, so it is **more reliable** here.
- **Government finances**: if the national debt is already high, a big fiscal stimulus may be unaffordable or may raise borrowing costs (**crowding out** private investment).
- **Time lags**: infrastructure projects take time to plan; interest rate decisions are quick to make but take months to affect spending.
- **Leakages**: in a small open economy, much of the extra spending goes on imports, so the effect on domestic jobs from either policy is smaller.
- Neither policy cures **structural** unemployment; that needs supply-side measures.

**Judgement**: in a deep recession with low confidence and low interest rates, fiscal policy is likely to be more effective, because it injects spending directly and can be targeted. In a mild downturn, with room to cut rates and a high national debt, monetary policy may be the better first choice. The best result usually comes from using both together.`,
          },
        ],
        games: [
          { name: "Central Bank Hot Seat", idea: "A turn-based simulation where one student is governor of the central bank and the class are households, firms and exporters reacting to each decision.", how: "Each quarter the governor sees inflation, unemployment and the exchange rate and sets the interest rate. Role cards (a family with a variable loan, a hotel exporter, a firm planning a factory) say how they react. The economy updates with a time lag of two turns, so students feel why monetary policy is slow.", teaches: "5.1, 5.3" },
          { name: "Budget Day", idea: "Teams write the island's budget with a fixed set of spending and tax cards and must hit targets set by an economic scenario card (recession, high inflation, skills shortage).", how: "Teams choose spending (roads, training, benefits) and tax changes, then the game calculates the budget balance, the effect on AD and whether each card is demand-side or supply-side. Bonus points for spotting an automatic stabiliser and for labelling each supply-side card market-based or interventionist.", teaches: "5.2, 5.4" },
        ],
      },
      "6": {
        gaps: "The notes did not show how to work out comparative advantage from an output table step by step, how to read a terms of trade index below 100, or how to label every area on a tariff diagram.",
        quick: `## Must-know definitions
- **Comparative advantage**: the ability to produce a good at a lower **opportunity cost** than another country.
- **Absolute advantage**: the ability to produce more of a good than another country with the same resources.
- **Terms of trade**: the ratio of an index of export prices to an index of import prices, × 100.
- **Current account deficit**: the value of money flowing out for imports of goods and services, primary income and secondary income is greater than the value flowing in.
- **Depreciation**: a fall in the value of a floating currency against other currencies.

## Common mistakes
- Deciding comparative advantage by who produces **more**. That is absolute advantage. Always compare opportunity costs.
- Saying a fall in the terms of trade is always bad. It may come from falling export prices that make exports more competitive.
- Putting remittances in primary income. Remittances are **secondary income** (transfers); wages, interest, profits and dividends are primary income.
- Drawing a tariff as a shift in domestic supply. A tariff raises the world price line (Pw to Pw + tariff).

## Exam technique
- Comparative advantage table: for **each** country, divide to get the opportunity cost of one unit of each good. The country with the lower opportunity cost specialises in that good.
- Terms of trade below 100 = each unit of exports buys fewer imports than in the base year.
- Tariff diagram areas: higher domestic output (Q1 to Q2), lower consumption (Q4 to Q3), smaller imports (Q2 to Q3), government revenue rectangle, two deadweight loss triangles.
- Depreciation essays: show the chain, then evaluate with **elasticities**, **time lag**, **imported inflation** and **the cause of the deficit**.`,
        questions: [
          {
            id: "as-economics-6-1",
            part: "6.1",
            paper: "P2",
            cmd: "Explain",
            marks: 3,
            stem: "The table shows the output of one worker in one day in two countries.\n\n| | Shirts | Tea (kg) |\n|---|---|---|\n| Island A | 8 | 4 |\n| Country B | 6 | 1 |",
            q: "Using the data, explain which country has a comparative advantage in producing shirts.",
            scheme: [
              "1 mark: opportunity cost of 1 shirt in Island A = 4 ÷ 8 = 0.5 kg tea",
              "1 mark: opportunity cost of 1 shirt in Country B = 1 ÷ 6 = 0.17 kg tea",
              "1 mark: Country B has the comparative advantage in shirts because its opportunity cost is lower, even though Island A has the absolute advantage",
            ],
            model: `Comparative advantage depends on **opportunity cost**.

- Island A: 1 worker makes 8 shirts or 4 kg tea, so 1 shirt costs 4 ÷ 8 = **0.5 kg of tea**.
- Country B: 1 worker makes 6 shirts or 1 kg tea, so 1 shirt costs 1 ÷ 6 = **0.17 kg of tea**.

**Country B** has the comparative advantage in shirts because it gives up less tea for each shirt. This is true even though Island A has the absolute advantage in both goods (it produces more of each per worker).`,
          },
          {
            id: "as-economics-6-2",
            part: "6.1",
            paper: "P2",
            cmd: "Calculate",
            marks: 2,
            stem: "Over five years, Island A's index of export prices rose from 100 to 108 and its index of import prices rose from 100 to 120.",
            q: "Calculate Island A's terms of trade at the end of the five years and state whether this is a favourable or unfavourable movement.",
            scheme: [
              "1 mark: 108 ÷ 120 × 100 = 90",
              "1 mark: unfavourable (deterioration): each unit of exports now buys fewer imports",
            ],
            model: `Terms of trade = (index of export prices ÷ index of import prices) × 100
= 108 ÷ 120 × 100 = **90**

The terms of trade have **fallen by 10% (unfavourable movement)**: each unit of Island A's exports now buys fewer imports than before.`,
          },
          {
            id: "as-economics-6-3",
            part: "6.2",
            paper: "P2",
            cmd: "Explain",
            marks: 4,
            stem: "A small economy can import as much rice as it wants at the world price. Its government places a tariff on imported rice to protect local farmers.",
            q: "With the help of a diagram, explain the effect of the tariff on domestic producers and on consumers.",
            scheme: [
              "1 mark: diagram with domestic D and S, world price line, and a higher line at world price + tariff",
              "1 mark: domestic producers: price received rises, domestic output rises (Q1 to Q2), producer surplus rises",
              "1 mark: consumers: price rises, consumption falls (Q4 to Q3), consumer surplus falls",
              "1 mark: imports fall from Q1Q4 to Q2Q3; government gains tariff revenue; deadweight loss",
            ],
            model: `**Diagram**: domestic demand (D) and domestic supply (S) for rice. A horizontal line at the world price Pw, and a higher horizontal line at Pw + tariff. At Pw, domestic farmers produce Q1 and consumers buy Q4; imports = Q1 to Q4. At Pw + tariff, domestic output rises to Q2 and consumption falls to Q3; imports shrink to Q2 to Q3. The rectangle between the two price lines over imports (Q2 to Q3) is government revenue. Two triangles are deadweight losses.

**Domestic producers**: imported rice now costs more, **so** local farmers can sell at the higher price, **which means** they expand output from Q1 to Q2 and gain producer surplus.

**Consumers**: they pay the higher price Pw + tariff, **so** they buy less (Q4 to Q3) and lose consumer surplus. Because rice is a staple, the burden falls heavily on poor households.

Overall, imports fall, the government gains revenue, but there is a **deadweight loss**: some rice is now produced by less efficient domestic farmers, and some consumers who valued rice above the world price no longer buy it.`,
          },
          {
            id: "as-economics-6-4",
            part: "6.3",
            paper: "P2",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "Explain the four components of the current account of the balance of payments, and explain two reasons why a country might have a current account deficit.",
            scheme: [
              "Up to 4 marks: trade in goods; trade in services; primary income (wages, interest, profits, dividends from abroad); secondary income (current transfers such as remittances, foreign aid). 1 mark each with an example.",
              "Up to 4 marks: two developed reasons, 2 each, e.g. strong economic growth raising incomes and imports; high inflation or a strong currency reducing price competitiveness of exports; low productivity; dependence on imported fuel and food; large profit outflows to foreign owners of firms.",
            ],
            model: `**The four components**
1. **Trade in goods**: exports and imports of physical goods, e.g. exported clothing, imported fuel.
2. **Trade in services**: e.g. spending by foreign tourists in the country (an export), or local firms paying for foreign shipping (an import).
3. **Primary income**: income from factors of production across borders: wages, interest, profits and dividends, e.g. profits sent home by a foreign-owned hotel chain (an outflow).
4. **Secondary income**: current transfers with nothing given in return, e.g. remittances from family working abroad or foreign aid received.

**Reason 1: rising incomes**
If the economy grows quickly, household incomes rise, **so** people buy more cars, phones and imported food. Imports have a high income elasticity in a small economy that cannot make these goods, **so** import spending rises faster than export earnings, **which causes** a deficit.

**Reason 2: loss of price competitiveness**
If inflation is higher than in trading partners, or the currency is strong, the country's exports become relatively expensive and imports relatively cheap. Foreign buyers switch to rival suppliers and local buyers switch to imports, **so** exports fall and imports rise, **which widens** the deficit.`,
          },
          {
            id: "as-economics-6-5",
            part: "6.4, 6.5",
            paper: "P2",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether a depreciation of its currency is the best way for a country to reduce a current account deficit.",
            scheme: [
              "Analysis (up to 6 marks): define depreciation; exports cheaper in foreign currency, imports dearer in domestic currency; expenditure switching; quantities of exports rise and imports fall; current account improves; compare with expenditure-reducing (contractionary fiscal/monetary) and supply-side policies.",
              "Evaluation (up to 6 marks): depends on price elasticities of demand for exports and imports (if inelastic, import spending may rise); time lag before quantities respond; imported inflation raises costs and erodes the competitive gain; essential imports (fuel, food) cannot easily be replaced; cause of the deficit (non-price competitiveness, structural problems need supply-side policy). Justified conclusion.",
            ],
            model: `**Definition**: a depreciation is a fall in the value of a floating currency against other currencies.

**How it can reduce a deficit (analysis)**
After a depreciation, each unit of foreign currency buys more rupees, **so** the country's exports become cheaper for foreign buyers, **which raises** the quantity of exports. At the same time, imports cost more in rupees, **so** households and firms switch to domestic substitutes. This is **expenditure switching**: export earnings rise and import spending falls, **so** the current account deficit narrows.

**Alternatives**
- **Expenditure-reducing** policies (higher taxes, higher interest rates) cut incomes and therefore imports, but they also cut output and jobs.
- **Supply-side** policies improve productivity and quality, making exports competitive in the long term without making the country poorer.

**Evaluation**
- **Elasticities**: if demand for imports is price inelastic (fuel, food, medicines that the country cannot produce), the quantity of imports barely falls while their rupee price rises, **so** import spending may **increase** and the deficit can get worse.
- **Time lag**: contracts and habits take time to change, so in the short run the deficit may worsen before it improves.
- **Imported inflation**: dearer imported fuel and raw materials raise firms' costs and the price level. If wages then rise, the competitive advantage from the depreciation is lost.
- **Cause of the deficit**: if exports are uncompetitive because of poor quality or low productivity, a cheaper currency only hides the problem; supply-side reform is needed.

**Judgement**: a depreciation can reduce a deficit quickly without the job losses of expenditure-reducing policies, but only if demand for exports and imports is price elastic and inflation is kept under control. For a small economy that depends on essential imports, it is unlikely to be the best policy on its own. The best approach is likely a depreciation in the short run backed by supply-side policies to fix the cause.`,
          },
        ],
        games: [
          { name: "Two Island Traders", idea: "Pairs of students run two islands with different worker productivity cards and must decide whether to specialise and trade.", how: "Round 1: each island produces both goods alone and records total output. Round 2: they calculate opportunity costs, specialise and trade at a negotiated rate. The game shows both islands consuming more. A twist card (a new tariff, transport costs double) lets them test when trade stops being worth it.", teaches: "6.1, 6.2" },
          { name: "Rupee Rollercoaster", idea: "A currency simulator where the exchange rate moves each round and students run an exporter, an importer and a tourist business.", how: "Each round the rupee depreciates or appreciates. Students update their prices and see sales change according to hidden elasticity cards. A class-wide current account tracker shows whether the depreciation actually improved the balance, and imported inflation cards appear two rounds later to show the lag.", teaches: "6.3, 6.4, 6.5" },
        ],
      },
    },
  },
  {
    course: "a-economics",
    style: "economics",
    chapters: {
      "7": {
        gaps: "The notes skipped the behavioural ideas that challenge the rational consumer (bounded rationality, defaults, anchoring), the shutdown rule worked with numbers, X-inefficiency, natural monopoly, and how to read price off the AR curve in a monopoly diagram.",
        quick: `## Must-know definitions
- **Allocative efficiency**: resources are allocated so that P = MC: the value consumers place on the last unit equals its cost.
- **Productive efficiency**: output is produced at the lowest point of the average cost curve.
- **X-inefficiency**: a firm produces above its lowest possible cost curve because a lack of competition leaves it with no pressure to control costs.
- **Natural monopoly**: an industry where economies of scale are so large that one firm can supply the whole market at a lower average cost than two or more firms (e.g. water pipes, electricity grids).
- **Bounded rationality**: people make decisions with limited information, time and brain power, so they aim for "good enough" rather than the best choice.
- **Shutdown point**: in the short run, a firm should stop producing if price (AR) is below average variable cost.

## Common mistakes
- Reading the monopoly price off the MC curve. Find output where MC = MR, then go **up to the AR (demand) curve** for price.
- Drawing MR for a perfectly competitive firm below AR. For a price taker, **P = AR = MR** (horizontal).
- Saying firms shut down whenever they make a loss. In the short run they keep producing if P ≥ AVC, because fixed costs must be paid anyway.
- Forgetting that the MC curve cuts AVC and AC at their **minimum** points.

## Exam technique
- Profit = (AR - AC) × Q. Shade the rectangle between AR and AC at the profit-maximising output.
- Efficiency essays: test each market structure against **allocative, productive and dynamic** efficiency and add **X-inefficiency**.
- Behavioural questions: name the bias (default choice, anchoring, herd behaviour, present bias / bounded self-control) and link it to a real decision in the stem.
- Mergers: say horizontal, vertical (forwards or backwards) or conglomerate, then judge the effect on consumers (prices, choice) against economies of scale.`,
        questions: [
          {
            id: "a-economics-7-1",
            part: "7.1",
            paper: "P4",
            cmd: "Explain",
            marks: 3,
            stem: "Priya spends her lunch money on samosas and fruit juice. For her last samosa, priced at Rs 10, her marginal utility is 30 units. For her last juice, priced at Rs 30, her marginal utility is 60 units.",
            q: "Explain how Priya should change her spending to maximise her total utility.",
            scheme: [
              "1 mark: MU per rupee: samosa 30 ÷ 10 = 3; juice 60 ÷ 30 = 2",
              "1 mark: she should buy more samosas and fewer juices, because the last rupee spent on samosas gives more utility",
              "1 mark: diminishing marginal utility means MU of samosas falls and MU of juice rises until MU/P is equal for both (equi-marginal principle)",
            ],
            model: `Utility is maximised when the **marginal utility per rupee** is the same for every good (equi-marginal principle: MUa ÷ Pa = MUb ÷ Pb).

- Samosa: 30 ÷ 10 = **3 units per rupee**
- Juice: 60 ÷ 30 = **2 units per rupee**

The last rupee spent on samosas gives more satisfaction, **so** Priya should switch spending **from juice to samosas**. Because of **diminishing marginal utility**, each extra samosa adds less utility and each juice given up raises the MU of the remaining juice. She should keep switching until MU ÷ P is equal for both goods.`,
          },
          {
            id: "a-economics-7-2",
            part: "7.5",
            paper: "P4",
            cmd: "Explain",
            marks: 3,
            stem: "A firm in a perfectly competitive market sells its product at Rs 50 per unit. At its best level of output, its average variable cost is Rs 55 and its average total cost is Rs 70.",
            q: "Explain whether the firm should continue to produce in the short run.",
            scheme: [
              "1 mark: price (Rs 50) is below AVC (Rs 55)",
              "1 mark: if it produces, it loses Rs 20 per unit (all fixed costs plus Rs 5 of variable cost per unit); if it shuts down, it loses only its fixed costs (Rs 15 per unit at that output)",
              "1 mark: so it should shut down: it is below the shutdown point",
            ],
            model: `In the short run a firm should keep producing only if **price ≥ average variable cost**, because fixed costs have to be paid whether it produces or not.

Here P = Rs 50 and AVC = Rs 55, so **price does not even cover variable costs**.

- Producing: loss = ATC - P = Rs 70 - Rs 50 = **Rs 20 per unit**.
- Shutting down: loss = fixed costs only = ATC - AVC = Rs 70 - Rs 55 = **Rs 15 per unit** (at that output).

The firm loses less by **shutting down**, so it should stop producing in the short run.`,
          },
          {
            id: "a-economics-7-3",
            part: "7.1",
            paper: "P4",
            cmd: "Explain",
            marks: 4,
            stem: "Extract: FitLakaz, a gym in Ebène, offers a monthly membership for Rs 1 500, with automatic renewal unless members cancel. A survey found that many members visit less than twice a month but do not cancel. FitLakaz also shows a 'premium' membership at Rs 4 000 next to the standard one, although very few people buy it.",
            q: "Using the extract, explain two reasons why consumers may not behave as the model of the rational consumer predicts.",
            scheme: [
              "Up to 2 marks per reason: 1 for identifying a behavioural idea, 1 for applying it to the extract",
              "Default choice / status quo bias: automatic renewal means inaction keeps members paying even when the benefit is low",
              "Bounded self-control / present bias: people overestimate how often they will go when they sign up",
              "Anchoring / framing: the Rs 4 000 premium option makes Rs 1 500 look cheap",
              "Bounded rationality: not worth the time and effort to compare and cancel",
            ],
            model: `The rational consumer model assumes people compare marginal benefit with price and always maximise utility. The extract shows two reasons why they may not.

1. **Default choice (status quo bias)**: the membership renews automatically, **so** members who do nothing keep paying. A rational consumer visiting twice a month would compare Rs 1 500 with the benefit and cancel, but many people stick with the default because changing takes effort.

2. **Anchoring**: placing a Rs 4 000 premium membership beside the standard one gives consumers a high reference price, **so** Rs 1 500 seems like good value. The decision is influenced by how the choice is framed, not just by the benefit of the gym itself.

(Also valid: **bounded self-control**: people sign up expecting to go often, then their present-day preference for rest wins.)`,
          },
          {
            id: "a-economics-7-4",
            part: "7.2",
            paper: "P4",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "Using indifference curves and budget lines, explain the income effect and the substitution effect of a fall in the price of a normal good.",
            scheme: [
              "Up to 2 marks: define indifference curve (combinations giving equal satisfaction, convex because of diminishing MRS) and budget line (affordable combinations; slope = price ratio).",
              "Up to 2 marks: price of good X falls, budget line pivots outward on the X axis; new optimum at tangency with a higher indifference curve.",
              "Up to 2 marks: substitution effect shown with a compensating budget line parallel to the new budget line, tangent to the original indifference curve; X is relatively cheaper so more X is bought.",
              "Up to 2 marks: income effect: shift from the compensated point to the new optimum; real income rises; for a normal good more X is bought, so both effects reinforce each other.",
              "Max 4 without a clear diagram or a precise description of it.",
            ],
            model: `**Key terms**
- An **indifference curve** joins combinations of two goods that give the consumer **equal satisfaction**. It is convex to the origin because of a **diminishing marginal rate of substitution**.
- A **budget line** shows all combinations the consumer can afford with a given income; its slope is the ratio of the two prices.
- The consumer's **optimum** is where the budget line is **tangent** to the highest attainable indifference curve.

**Diagram (described)**: good X on the horizontal axis, good Y on the vertical. Original budget line AB, tangent to IC1 at point E1 (quantity X1).
1. The price of X falls, **so** the budget line **pivots outward** on the X axis from AB to AC (the Y intercept stays at A). The new optimum is E2 on a higher curve IC2, quantity X2.
2. Draw a **compensating budget line** parallel to AC (new price ratio) but tangent to the **original** curve IC1, at E3 (quantity X3).

**Substitution effect (E1 to E3, X1 to X3)**: X is now relatively cheaper than Y, **so** the consumer substitutes towards X while staying at the same level of satisfaction. The substitution effect of a price fall **always** increases quantity demanded.

**Income effect (E3 to E2, X3 to X2)**: the lower price raises the consumer's **real income** (the same money buys more), **so** they can reach the higher curve IC2. For a **normal good**, higher real income increases demand, so the income effect also increases the quantity of X.

**Overall**: for a normal good both effects work in the same direction, **so** the fall in price raises quantity demanded from X1 to X2. This explains why the demand curve for a normal good slopes downward. (For an inferior good the income effect works the other way, but is smaller than the substitution effect.)`,
          },
          {
            id: "a-economics-7-5",
            part: "7.3, 7.6, 7.8",
            paper: "P4",
            cmd: "Discuss",
            marks: 20,
            stem: null,
            q: "Discuss whether oligopoly markets are always less efficient than perfectly competitive markets.",
            scheme: [
              "Knowledge and analysis (up to 12 marks): define oligopoly (few large interdependent firms, high barriers) and perfect competition; define allocative, productive and dynamic efficiency. Perfect competition in long-run equilibrium: P = MC (allocative) and P = minimum AC (productive). Oligopoly: price above MC, output not at minimum AC, possibility of collusion, X-inefficiency, kinked demand curve and price rigidity. Diagrams for at least one structure.",
              "Evaluation (up to 8 marks): oligopolists may achieve large economies of scale, so costs and prices may be lower than many small firms could manage; supernormal profit funds research and innovation (dynamic efficiency); non-price competition gives choice and quality; contestability may keep prices near competitive levels; perfect competition is a theoretical benchmark rarely found, and its small firms may lack funds to innovate. It depends on whether firms collude, barriers to entry, regulation. Reasoned conclusion that answers 'always'.",
              "Max 10 if no evaluation; max 14 if no diagram or diagram description.",
            ],
            model: `**Introduction and definitions**
An **oligopoly** is a market dominated by a few large firms that are **interdependent** (each must consider rivals' reactions) and protected by high barriers to entry, for example mobile networks or supermarkets in a small economy. **Perfect competition** has many small firms selling identical products, perfect information and free entry and exit.
Efficiency can be judged in three ways: **allocative** (P = MC), **productive** (output at minimum AC) and **dynamic** (improvement over time through innovation).

**Why perfect competition is more efficient in static terms**
In the long run, supernormal profit attracts new firms, **so** supply rises and price falls until firms earn only normal profit. **Diagram**: the firm's horizontal demand curve (P = AR = MR) is tangent to the bottom of its AC curve, where MC = MR. So P = MC (allocatively efficient) and output is at minimum AC (productively efficient).

**Why oligopoly may be less efficient**
- Each firm faces a downward-sloping demand curve, so at the profit-maximising output (MC = MR) **price is above MC**. Consumers value extra units more than they cost to make, but the firm restricts output: **allocative inefficiency** and a deadweight loss.
- Output is usually not at minimum AC, so it is **productively inefficient**.
- High barriers mean supernormal profits are not competed away. Firms may **collude**, formally or tacitly, behaving like a monopoly and raising prices further.
- Without strong competition, firms may become **X-inefficient**, letting costs rise above the lowest possible level.
- The **kinked demand curve** model suggests prices are rigid: firms fear that rivals will match a price cut but not a price rise, so prices stay high even when costs fall.

**Why oligopoly is not always less efficient (evaluation)**
- **Economies of scale**: large oligopolists may produce at a much lower average cost than many small firms. Even with price above MC, the price may be **lower** than in a fragmented market. In industries with high fixed costs (networks, ports, airlines) perfect competition may not be possible at all.
- **Dynamic efficiency**: supernormal profits can fund research and development. Competition between a few mobile networks has driven investment in faster data services; small perfectly competitive firms earning normal profit may have no funds to innovate.
- **Non-price competition** improves quality, service and choice, which the identical products of perfect competition do not offer.
- **Contestability**: if barriers to entry and exit are low, the threat of entry may force oligopolists to keep prices close to average cost.
- **Benchmark problem**: perfect competition is a theoretical model that rarely exists, so comparing real oligopolies with it can exaggerate their inefficiency.

**It depends on**
whether firms **compete or collude**, how high barriers are, the size of economies of scale in the industry, and how strong **competition policy** is.

**Conclusion**
In static terms oligopoly is usually less allocatively and productively efficient than perfect competition. But it is not **always** less efficient overall: where economies of scale are large and firms compete through innovation and price, an oligopoly may deliver lower costs, better products and more dynamic efficiency than a market of many small firms. Oligopoly is most harmful when firms collude behind high barriers, which is why regulation of collusion matters more than the number of firms alone.`,
          },
        ],
        games: [
          { name: "Monopoly Margin Hunt", idea: "An interactive cost and revenue diagram where students drag an output marker and watch MC, MR, AR and AC values update.", how: "Students must find the profit-maximising output (MC = MR), then click the correct curve to read the price. The game then asks them to shade profit and the deadweight loss, and switches the market to perfect competition so they can compare P = MC. Timed rounds with changing cost curves.", teaches: "7.3, 7.5, 7.6, 7.8" },
          { name: "Cartel Night", idea: "A repeated pricing game between three supermarket chains in a small town, built on game theory.", how: "Each round the three teams secretly choose High or Low price. A payoff grid gives profits. Teams may talk before some rounds (collusion) but must still choose secretly, so cheating is tempting. A regulator card appears at random and fines colluders. The debrief links outcomes to interdependence, the prisoners' dilemma and why cartels break down.", teaches: "7.6, 7.8" },
        ],
      },
      "8": {
        gaps: "The notes did not show MRP or economic rent with numbers, how to draw a Pigouvian tax that exactly equals the external cost, the monopsony diagram with the MCL curve, or the conditions needed for the Coase theorem and tradable permits to work.",
        quick: `## Must-know definitions
- **Marginal revenue product (MRP)**: the extra revenue a firm earns from employing one more worker: MRP = marginal physical product × marginal revenue.
- **Monopsony**: a market with a single (or dominant) buyer, e.g. one large employer in a town.
- **Marginal cost of labour (MCL)**: the extra cost of employing one more worker. Under monopsony it is **above** the wage because hiring one more worker means raising the wage for all.
- **Transfer earnings**: the minimum payment needed to keep a factor in its current use. **Economic rent**: any payment above transfer earnings.
- **Pigouvian tax**: a tax equal to the marginal external cost at the social optimum, which internalises a negative externality.
- **Tradable pollution permits**: a cap on total pollution, split into permits that firms can buy and sell.

## Common mistakes
- Drawing a Pigouvian tax that shifts **demand**. It shifts MPC up to MSC.
- In monopsony, reading the wage off the MCL curve. Find employment where MCL = MRP, then go **down to the supply (ACL) curve** for the wage.
- Saying a minimum wage always causes unemployment. In monopsony it can raise both wages and employment.
- Calling any failed policy "government failure". Government failure means intervention leads to a **worse** allocation of resources than before (or a net welfare loss).

## Exam technique
- A firm hires workers up to the point where **MRP = wage** (perfectly competitive labour market).
- Economic rent is large when the supply of the factor is **inelastic** (rare talent, land in a city centre).
- Externality diagram: label MPC, MSC, MPB = MSB, market output Qm, social optimum Q*, and shade the welfare loss triangle between Q* and Qm.
- Policy essays: compare at least two policies, then evaluate with **information problems, enforcement costs, effects on competitiveness and risk of government failure**.`,
        questions: [
          {
            id: "a-economics-8-1",
            part: "8.3",
            paper: "P4",
            cmd: "Calculate",
            marks: 3,
            stem: "A clothing factory sells its shirts in a perfectly competitive market at Rs 15 each. Employing one more machinist would raise output by 20 shirts per day. The daily wage for a machinist is Rs 250.",
            q: "Calculate the marginal revenue product of the extra machinist and explain whether the factory should employ her.",
            scheme: [
              "1 mark: MRP = MPP × MR = 20 × Rs 15",
              "1 mark: MRP = Rs 300 per day",
              "1 mark: MRP (Rs 300) > wage (Rs 250), so employing her adds Rs 50 to profit; the firm should hire until MRP = wage",
            ],
            model: `MRP = marginal physical product × marginal revenue
= 20 shirts × Rs 15 = **Rs 300 per day**

The extra machinist adds Rs 300 of revenue but costs only Rs 250, **so** employing her adds **Rs 50 a day** to profit. The factory should employ her. It should keep hiring until the MRP of the last worker (which falls because of diminishing returns) equals the wage.`,
          },
          {
            id: "a-economics-8-2",
            part: "8.3",
            paper: "P4",
            cmd: "Explain",
            marks: 3,
            stem: "A top footballer in a professional league earns Rs 2 million a year. If he were not a footballer, the best job he could get would be as a fitness coach earning Rs 300 000 a year.",
            q: "Using the data, explain the difference between transfer earnings and economic rent, and why economic rent is so large in this case.",
            scheme: [
              "1 mark: transfer earnings = Rs 300 000, the minimum needed to keep him in football (his next best alternative)",
              "1 mark: economic rent = Rs 2 000 000 - Rs 300 000 = Rs 1 700 000, payment above transfer earnings",
              "1 mark: rent is large because the supply of top-level footballers is highly inelastic while demand (derived from fans, TV) is high",
            ],
            model: `- **Transfer earnings** are the minimum he must be paid to stay in football: what he could earn in his next best job, **Rs 300 000**.
- **Economic rent** is everything above that: Rs 2 000 000 - Rs 300 000 = **Rs 1 700 000**.

Economic rent is so large because the **supply of top-level players is very inelastic**: very few people have this talent, however high the wage. Demand for them is high (derived from ticket sales, TV rights and sponsorship), **so** clubs bid wages far above transfer earnings.`,
          },
          {
            id: "a-economics-8-3",
            part: "8.1",
            paper: "P4",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "With the help of a diagram, explain why a free market over-produces a good that creates a negative production externality, and how a tax could correct this.",
            scheme: [
              "Up to 2 marks: define negative externality, private cost, external cost, social cost (MSC = MPC + MEC).",
              "Up to 2 marks: market produces where MPC = MPB (Qm), ignoring the external cost; social optimum is where MSC = MSB (Q*); Qm > Q*, so over-production and a welfare loss triangle.",
              "Up to 3 marks: tax equal to the marginal external cost at Q* shifts MPC up to MSC; firm now faces the full social cost; output falls to Q*, price rises; external cost is internalised.",
              "Up to 1 mark: tax revenue can be used to compensate third parties or fund clean-up.",
              "Max 4 without a diagram or a clear description of it.",
            ],
            model: `**Definitions**: a **negative production externality** is a cost imposed on third parties who are not part of the transaction, e.g. a dye factory polluting a river used by fishermen. **Marginal social cost (MSC) = marginal private cost (MPC) + marginal external cost (MEC)**.

**Why the market over-produces**
The factory only considers its own private costs, **so** it produces where MPC = MPB, at output **Qm**. But society also bears the external cost, **so** the socially optimal output is where **MSC = MSB**, at **Q***. Because MSC lies above MPC, **Qm > Q***: too much is produced. Each unit between Q* and Qm costs society more than it is worth, **which creates** a **welfare loss** (deadweight loss).

**Diagram**: price/cost on the vertical axis, output on the horizontal. MPB = MSB slopes down. MPC slopes up; MSC lies above it, the vertical gap being the MEC. Market equilibrium at Qm (MPC = MPB); optimum at Q* (MSC = MSB). Shade the welfare loss triangle between MSC and MSB from Q* to Qm.

**How a tax corrects it**
A **Pigouvian tax** equal to the marginal external cost at Q* raises the firm's costs, **so** its MPC curve shifts up to match MSC. The firm now faces the **full social cost**, **so** it cuts output to Q* and the price rises to reflect the true cost. The externality is **internalised** and the welfare loss is removed. The tax revenue can be used to clean the river or compensate the fishermen.

(This works only if the government can measure the external cost accurately; if not, the tax may be set too high or too low.)`,
          },
          {
            id: "a-economics-8-4",
            part: "8.3",
            paper: "P4",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether introducing a national minimum wage will increase unemployment.",
            scheme: [
              "Analysis (up to 6 marks): competitive labour market diagram: minimum wage above equilibrium, demand for labour (MRP) falls along curve, supply rises, excess supply = unemployment. Monopsony diagram: MCL above supply curve; monopsonist employs where MCL = MRP and pays a wage below the competitive level; a minimum wage between the monopsony wage and the competitive wage makes MCL horizontal and raises both wage and employment.",
              "Evaluation (up to 6 marks): depends on level relative to equilibrium wage, wage elasticity of demand for labour, market structure, productivity gains (efficiency wage, lower staff turnover), effect on AD as low earners spend more, regional differences, informal sector. Justified conclusion.",
            ],
            model: `**Definition**: a national minimum wage is a legal lowest hourly or monthly wage that employers must pay.

**Why it may increase unemployment (analysis)**
In a **competitive labour market**, the wage is set where demand for labour (MRP) meets supply. **Diagram**: a minimum wage above equilibrium W*: at the higher wage, firms demand fewer workers (moving up the MRP curve) because some workers now cost more than they add to revenue, while more people want to work. The gap between labour supplied and labour demanded is **unemployment**. Low-skilled workers in labour-intensive industries (textiles, retail) are most at risk.

**Why it may not (analysis)**
In a **monopsony** labour market (e.g. one large factory in a rural town), the employer knows that hiring one more worker means raising the wage for all, **so** the marginal cost of labour (MCL) is above the supply curve. It hires where MCL = MRP and pays the low wage shown on the supply curve, employing fewer workers than a competitive market. **Diagram**: if a minimum wage is set between the monopsony wage and the competitive wage, the MCL becomes horizontal at the minimum wage up to the supply curve, **so** the firm hires **more** workers at a **higher** wage.

**Evaluation**
- **Level**: a minimum wage set only slightly above the market wage has little effect on jobs; a high one may cause large job losses, especially in poorer regions.
- **Elasticity of demand for labour**: if labour is a small share of costs or firms can pass costs on in prices, demand for labour is inelastic and few jobs are lost. If machines can easily replace workers, job losses are larger.
- **Productivity**: better-paid workers may be more motivated and less likely to quit, so MRP rises and offsets the cost (an efficiency wage effect).
- **Aggregate demand**: low earners spend most of any pay rise, **so** consumption rises, which supports jobs elsewhere.
- **Informal sector**: in a developing economy, some firms may move workers into informal jobs not covered by the law.

**Judgement**: a minimum wage does not necessarily increase unemployment. In competitive labour markets a high minimum wage is likely to cost some jobs, but in monopsony markets or when it is set modestly, employment may stay the same or even rise. The outcome depends mainly on the **level** chosen and on how much **market power** employers have.`,
          },
          {
            id: "a-economics-8-5",
            part: "8.1, 8.4",
            paper: "P4",
            cmd: "Evaluate",
            marks: 20,
            stem: null,
            q: "Evaluate the view that the risk of government failure means that governments should not intervene to correct market failure.",
            scheme: [
              "Knowledge and analysis (up to 12 marks): define market failure and government failure. Explain at least two market failures (externalities, public goods, merit/demerit goods, information failure, monopoly) and how intervention can correct them (taxes, subsidies, regulation, permits, direct provision, information, competition policy) with at least one diagram. Explain causes of government failure: imperfect information (setting a tax at the wrong level), unintended consequences (black markets, evasion), administrative costs, regulatory capture, political short-termism, moral hazard.",
              "Evaluation (up to 8 marks): the size of the market failure vs the likely size of the government failure; some failures (public goods) mean no provision at all without government; choice of policy matters: market-based tools like permits or Pigouvian taxes may reduce information problems; independent regulators and review reduce capture; non-intervention can also be costly; alternatives such as property rights (Coase) only work with few parties and low bargaining costs. Clear conclusion on 'should not intervene'.",
              "Max 10 if one-sided.",
            ],
            model: `**Introduction**
**Market failure** occurs when the free market allocates resources inefficiently, so social welfare is not maximised. **Government failure** occurs when government intervention leads to a **less** efficient allocation of resources, or a net loss of welfare, compared with no intervention. The question is whether the second risk is big enough to justify doing nothing.

**The case for intervention**
- **Negative externalities**: a polluting factory over-produces because it ignores external costs (MSC > MPC). A **Pigouvian tax** equal to the marginal external cost shifts MPC up to MSC, moving output from Qm to the social optimum Q* and removing the welfare loss triangle. (Diagram as in an externality diagram, with the welfare loss shaded.)
- **Public goods**: because of non-excludability, free riders mean the market provides **none** of goods like flood defences or street lighting. Without government there is a complete missing market, so the welfare loss from doing nothing is very large.
- **Merit goods**: information failure means education and vaccinations are under-consumed. Subsidies or free provision raise consumption towards the social optimum, bringing positive externalities such as a healthier, more productive workforce.
- **Monopoly**: competition policy can stop mergers or collusion that raise prices and restrict output.

**Why government failure is a real risk**
- **Imperfect information**: the government rarely knows the exact size of an external cost. If a tax is set too high, output falls **below** Q* and a new welfare loss appears.
- **Unintended consequences**: high taxes on cigarettes can lead to smuggling; maximum prices cause shortages and black markets.
- **Administrative and enforcement costs** may be greater than the benefit.
- **Regulatory capture**: regulators may come to serve the industry they regulate.
- **Political short-termism**: policies may be chosen to win votes rather than to maximise welfare.

**Evaluation**
- **Compare the sizes**: the right test is not "could intervention fail?" but "is the expected welfare gain larger than the expected government failure?" For public goods and serious pollution, the market failure is so large that even imperfect intervention is likely to improve welfare.
- **Choice of policy matters**: **tradable permits** fix the total quantity of pollution, so the government does not need to know the exact external cost of each firm; the market finds the price. Information campaigns are cheap and rarely cause major distortions. Choosing well-designed policies reduces the risk of failure.
- **Institutions**: independent regulators, transparent rules and regular review reduce capture and short-termism.
- **Alternatives to government**: the Coase theorem suggests that clear property rights can let parties bargain to an efficient outcome, but this only works when there are few parties and bargaining costs are low. With thousands of people affected by air pollution, it does not work.
- **Doing nothing has costs too**: leaving externalities and missing markets unaddressed causes continuing welfare losses.

**Conclusion**
The risk of government failure is a reason to intervene **carefully**, not a reason never to intervene. Where market failure is large (public goods, severe pollution, essential merit goods), intervention is justified even if imperfect. Where the market failure is small, information is very poor, or the policy is likely to create black markets, a lighter approach (information, property rights) may be better. The best rule is to intervene when the expected gain is clearly larger than the likely government failure, and to choose policies that need the least information to work.`,
          },
        ],
        games: [
          { name: "Hire or Fire", idea: "Students run a factory and add workers one at a time, seeing the marginal product fall and the MRP drop on a live chart.", how: "Each turn a new worker card shows extra output. Students calculate MRP at the current product price and decide to hire if MRP is at least the wage. Event cards change the product price, the wage, or bring in a minimum wage, and a final 'monopsony town' level shows the MCL curve and how a minimum wage can raise employment.", teaches: "8.3" },
          { name: "Polluter Pays Auction", idea: "A cap-and-trade simulation where firms with different clean-up costs buy and sell a fixed number of pollution permits.", how: "Each team is a factory with a secret cost of cutting pollution. The government (teacher) caps total permits. Teams trade permits, and the class sees that firms with cheap clean-up sell permits and cut pollution, while high-cost firms buy. A second round uses a flat tax instead so students compare outcomes and spot government failure when the tax is set wrongly.", teaches: "8.1, 8.4" },
        ],
      },
      "9": {
        gaps: "The notes gave the multiplier and credit multiplier formulas but no worked numbers, did not show the accelerator with a capital-output ratio, and did not explain how money demand and money supply set the interest rate or what underemployment and hidden unemployment mean.",
        quick: `## Must-know definitions
- **Multiplier**: the number of times a change in national income exceeds the change in injections that caused it. k = 1 ÷ MPW (MPW = MPS + MPT + MPM).
- **Accelerator**: the theory that the level of net investment depends on the **rate of change** of national income (or sales).
- **Liquidity preference**: the demand to hold wealth as money rather than as interest-bearing assets, for transactions, precautionary and speculative motives.
- **Credit creation**: commercial banks create new deposits by lending out a proportion of the deposits they receive.
- **Underemployment**: people in work who want more hours or are in jobs below their skill level. **Hidden unemployment**: people without work who want a job but are not counted (e.g. they have given up looking).
- **Sustainable growth**: growth that meets present needs without reducing the ability of future generations to meet theirs.

## Common mistakes
- Using MPC in the multiplier for an open economy with government. With taxes and imports, use **1 ÷ MPW**, not 1 ÷ MPS.
- Saying the accelerator means investment rises when output is high. It depends on whether output is **growing faster**: slower growth can cut investment even while sales rise.
- Forgetting the credit multiplier gives the **maximum** possible deposits; real banks hold extra reserves and people hold cash.
- Writing MV = PT as proof that more money always causes inflation. That needs V and T to be constant.

## Exam technique
- Multiplier answers: MPW, then k, then ΔY = k × ΔJ. State the units (Rs bn).
- Interest rate diagram: interest rate on the vertical axis, quantity of money on the horizontal; vertical money supply, downward-sloping liquidity preference (Md); a shift in Md or Ms changes the equilibrium rate.
- Sustainability essays: separate **actual growth** from **sustainable** growth and evaluate with environmental costs, resource depletion, green technology and the time period.`,
        questions: [
          {
            id: "a-economics-9-1",
            part: "9.1",
            paper: "P4",
            cmd: "Calculate",
            marks: 3,
            stem: "In an open economy the marginal propensity to save is 0.1, the marginal propensity to pay tax is 0.2 and the marginal propensity to import is 0.2. A foreign firm invests an extra Rs 4 bn in a new port.",
            q: "Calculate the eventual increase in national income resulting from this investment.",
            scheme: [
              "1 mark: MPW = 0.1 + 0.2 + 0.2 = 0.5",
              "1 mark: k = 1 ÷ 0.5 = 2",
              "1 mark: ΔY = 2 × Rs 4 bn = Rs 8 bn",
            ],
            model: `MPW = MPS + MPT + MPM = 0.1 + 0.2 + 0.2 = **0.5**

Multiplier k = 1 ÷ MPW = 1 ÷ 0.5 = **2**

Increase in national income = k × injection = 2 × Rs 4 bn = **Rs 8 bn**`,
          },
          {
            id: "a-economics-9-2",
            part: "9.4",
            paper: "P4",
            cmd: "Explain",
            marks: 3,
            stem: "Commercial banks in an economy keep 10% of deposits as reserves. A customer deposits an extra Rs 1 million in cash.",
            q: "Calculate the maximum increase in total bank deposits and explain why the actual increase may be smaller.",
            scheme: [
              "1 mark: credit multiplier = 1 ÷ 0.1 = 10",
              "1 mark: maximum increase in deposits = 10 × Rs 1 m = Rs 10 m (new loans up to Rs 9 m)",
              "1 mark: smaller because banks may keep extra reserves, borrowers may hold some loans as cash (leakage), or there may be too little demand for loans from creditworthy borrowers",
            ],
            model: `Credit multiplier = 1 ÷ reserve ratio = 1 ÷ 0.1 = **10**

Maximum increase in total deposits = 10 × Rs 1 m = **Rs 10 m** (the original Rs 1 m plus up to Rs 9 m created through lending).

The actual increase is likely to be smaller because:
- banks may choose to hold **more** than 10% as reserves when they are worried about bad loans;
- some of each loan is withdrawn as **cash** and not redeposited, so it leaks out of the banking system;
- there may not be enough creditworthy borrowers who **want** to borrow.`,
          },
          {
            id: "a-economics-9-3",
            part: "9.1",
            paper: "P4",
            cmd: "Explain",
            marks: 4,
            stem: "A bottling firm needs one machine for every 100 cases it sells per week. Weekly sales were 1 000 cases in Year 1, 1 200 in Year 2 and 1 300 in Year 3. Ignore replacement of worn-out machines.",
            q: "Using the data, explain the accelerator effect.",
            scheme: [
              "1 mark: define accelerator: net investment depends on the rate of change of output/sales",
              "1 mark: Year 2 needs 12 machines (10 before), so net investment = 2 machines",
              "1 mark: Year 3 needs 13 machines, so net investment = 1 machine",
              "1 mark: investment halved even though sales still rose, because sales grew more slowly; this makes investment volatile",
            ],
            model: `The **accelerator** theory says that **net investment** depends on the **rate of change** of output, not on its level.

- Year 1: 1 000 cases, so 10 machines.
- Year 2: 1 200 cases, so 12 machines needed: net investment = **2 machines**.
- Year 3: 1 300 cases, so 13 machines needed: net investment = **1 machine**.

Sales still rose in Year 3, but by less (100 cases instead of 200), **so** investment **halved**. Small changes in the growth of demand cause much bigger swings in investment, **which is why** investment is the most volatile part of AD and can make the economic cycle worse.`,
          },
          {
            id: "a-economics-9-4",
            part: "9.4",
            paper: "P4",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "Explain the motives for holding money, and explain how the demand for money and the supply of money determine the rate of interest.",
            scheme: [
              "Up to 3 marks: transactions motive (everyday spending, rises with income); precautionary motive (unexpected expenses, rises with income); speculative motive (holding money rather than bonds, inversely related to the interest rate because of the opportunity cost of holding money and expectations of bond prices).",
              "Up to 2 marks: liquidity preference curve slopes down; money supply drawn as vertical (set by central bank).",
              "Up to 2 marks: equilibrium rate where Md = Ms; if the rate is above equilibrium, excess supply of money, people buy bonds, bond prices rise, rate falls (and vice versa).",
              "Up to 1 mark: shift example: rise in money supply lowers the rate, or rise in income shifts Md right and raises the rate.",
            ],
            model: `**Motives for holding money (Keynes' liquidity preference)**
1. **Transactions motive**: to pay for everyday spending between pay days. It rises with **income**.
2. **Precautionary motive**: to cover unexpected expenses such as a medical bill. It also rises with income.
3. **Speculative motive**: holding money instead of bonds. When interest rates are **high**, the opportunity cost of holding money is high and bond prices are expected to rise, **so** people hold less money. When rates are low, they hold more. So speculative demand is **inversely related to the interest rate**.

**Determining the interest rate**
**Diagram**: interest rate on the vertical axis, quantity of money on the horizontal. The **money supply** (Ms) is vertical, because it is set by the central bank. The **liquidity preference** curve (Md) slopes downward. The equilibrium interest rate is where Md = Ms.

If the interest rate is above equilibrium, people hold more money than they want, **so** they buy bonds. Bond prices rise, **which means** the yield (interest rate) on bonds falls, until Md = Ms. The opposite happens below equilibrium.

**Changes**: if the central bank increases the money supply, Ms shifts right and the interest rate falls. If national income rises, transactions and precautionary demand increase, Md shifts right and the interest rate rises.`,
          },
          {
            id: "a-economics-9-5",
            part: "9.2",
            paper: "P4",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether rapid economic growth is compatible with sustainable development.",
            scheme: [
              "Analysis (up to 6 marks): define economic growth (rise in real GDP / productive capacity) and sustainability. Growth raises incomes, tax revenue and funds for health, education and green investment. Conflicts: higher output uses more energy and resources, more pollution and emissions, resource depletion, loss of biodiversity; costs fall on future generations (negative externalities not in GDP).",
              "Evaluation (up to 6 marks): depends on the source of growth (services and technology vs heavy industry, renewable vs fossil energy); environmental Kuznets idea that pollution may fall at higher incomes (contested); policies (carbon taxes, permits, regulation) can make growth greener; measurement: GDP ignores depletion. Justified conclusion.",
            ],
            model: `**Definitions**: **economic growth** is an increase in real GDP (actual growth) or in productive capacity (potential growth). **Sustainable development** means meeting present needs without reducing the ability of future generations to meet their own.

**Why rapid growth may conflict with sustainability (analysis)**
- Producing more output needs more energy and raw materials. If that energy comes from fossil fuels, **emissions and pollution rise**, **which imposes** external costs on people now and in the future. These costs are not subtracted from GDP, so GDP growth can overstate real progress.
- Rapid growth can **deplete non-renewable resources** (fish stocks, sand, groundwater) and damage ecosystems such as coral reefs and lagoons that a tourism economy depends on. Future output then falls.
- Fast urbanisation and car ownership increase congestion and land use.

**Why they can be compatible (analysis)**
- Growth raises incomes and **tax revenue**, **so** the government can afford renewable energy, waste treatment and environmental protection.
- Richer societies tend to demand cleaner environments, and new technology can raise output while using less energy per unit.

**Evaluation**
- It **depends on the source of growth**: growth based on services, ICT and renewable energy uses far fewer resources than growth based on heavy industry or coal power.
- It **depends on policy**: carbon taxes, tradable permits and regulation make firms pay for external costs, so growth becomes "greener". Without them, the market ignores the damage.
- The idea that pollution first rises and then falls as income grows is not guaranteed; some damage (species loss, climate change) cannot be reversed later.
- **Time period**: rapid growth in the short run may cause damage that reduces potential growth in the long run.

**Judgement**: rapid economic growth is not automatically compatible with sustainability, because markets do not price environmental costs. However, the two can be compatible if growth is driven by cleaner technology and supported by policies that make polluters pay. The **type** of growth matters more than its **speed**.`,
          },
        ],
        games: [
          { name: "Ripple Rupees", idea: "A visual multiplier chain where a Rs 100 injection passes from person to person around the class, with leakages removed at each step.", how: "Each student draws a card showing their MPS, MPT and MPM, keeps or leaks the right share and passes the rest on. A live counter adds up total income created. Students compare rounds with different leakage cards and must predict the final total with k = 1 ÷ MPW before the chain finishes.", teaches: "9.1" },
          { name: "Bank Run Builder", idea: "Students play commercial banks that receive a deposit and lend out what they can under a reserve ratio, building money supply round by round.", how: "Teams lend to the next team, who deposits and lends again, tracking total deposits on a board. Twist cards raise the reserve ratio, make borrowers hold cash, or cause depositors to panic and withdraw, showing why real credit creation is smaller than the multiplier and why the central bank is lender of last resort.", teaches: "9.4" },
        ],
      },
      "10": {
        gaps: "The notes listed policy trade-offs but did not explain why expectations make the long-run Phillips curve vertical, how a supply shock creates stagflation step by step, or how to structure a 20-mark policy evaluation essay.",
        quick: `## Must-know definitions
- **Phillips curve (short run)**: a curve showing an inverse relationship between the rate of unemployment and the rate of inflation.
- **Natural rate of unemployment**: the rate of unemployment when the labour market is in equilibrium; it consists of frictional and structural unemployment. Sometimes called the NAIRU (non-accelerating inflation rate of unemployment).
- **Stagflation**: high inflation together with high unemployment and low or negative growth.
- **Adaptive expectations**: people form expectations of future inflation based on past inflation.
- **Policy mix**: the combination of fiscal, monetary and supply-side policies used together.

## Common mistakes
- Drawing the long-run Phillips curve as downward sloping. In the monetarist view it is **vertical** at the natural rate.
- Saying demand-side policy can permanently push unemployment below the natural rate. It only works until expectations adjust.
- Listing policies without saying which **objective** each helps and which it harms.
- Ending a 20-mark essay with "it depends" and no judgement.

## Exam technique
- Expectations story: AD up -> unemployment falls below natural rate -> inflation rises -> workers expect higher inflation and demand higher wages -> SRPC shifts up -> unemployment returns to natural rate at higher inflation.
- Policy essays: for each policy give **mechanism -> objective it helps -> objective it may harm**, then evaluate with time lags, spare capacity, cause of the problem, confidence and openness of the economy.
- Use an AD/AS diagram for supply shocks (SRAS left) and a Phillips curve diagram for expectations.`,
        questions: [
          {
            id: "a-economics-10-1",
            part: "10.2",
            paper: "P4",
            cmd: "Explain",
            marks: 3,
            stem: "Extract: After a sharp rise in world oil prices, an oil-importing economy saw inflation rise from 3% to 7% and unemployment rise from 6% to 9% within a year.",
            q: "Using the extract, explain why the economy experienced rising inflation and rising unemployment at the same time.",
            scheme: [
              "1 mark: higher oil prices raise firms' costs of production (cost-push)",
              "1 mark: SRAS shifts left: price level rises and real output falls",
              "1 mark: lower output means firms need fewer workers, so unemployment rises with inflation (stagflation), using the data",
            ],
            model: `Oil is a key input for transport, electricity and manufacturing, **so** higher oil prices raised firms' costs. This shifted **SRAS to the left**. The price level rose (inflation up from 3% to 7%) while real output fell. With lower output, firms needed fewer workers, **so** unemployment rose from 6% to 9%. Rising inflation and unemployment together is **stagflation**, caused by a negative supply shock rather than by AD.`,
          },
          {
            id: "a-economics-10-2",
            part: "10.1, 10.2",
            paper: "P4",
            cmd: "Explain",
            marks: 4,
            stem: null,
            q: "Explain why using higher interest rates to reduce inflation may conflict with the objective of reducing a current account deficit in the short run.",
            scheme: [
              "1 mark: higher interest rates attract hot money inflows / increase demand for the currency",
              "1 mark: the currency appreciates",
              "1 mark: exports become more expensive abroad and imports cheaper at home",
              "1 mark: export volumes fall and imports rise, so the deficit may widen (partly offset as lower AD reduces imports)",
            ],
            model: `Higher interest rates make deposits in the country more rewarding, **so** foreign investors move **hot money** in, increasing demand for the currency. The currency **appreciates**.

After an appreciation, exports cost more in foreign currency and imports cost less in domestic currency. **So** foreign buyers buy fewer of the country's exports and domestic consumers switch to imports, **which widens** the current account deficit.

There is a partial offset: higher interest rates also reduce consumption, so fewer imports are bought. But if the exchange rate effect is stronger, the policy that reduces inflation makes the deficit worse in the short run.`,
          },
          {
            id: "a-economics-10-3",
            part: "10.2",
            paper: "P4",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "With the help of a diagram, explain the difference between the short-run and long-run Phillips curves.",
            scheme: [
              "Up to 2 marks: short-run Phillips curve: inverse relationship between unemployment and inflation; reasoning: higher AD lowers unemployment but creates demand-pull and wage pressure.",
              "Up to 2 marks: long-run Phillips curve vertical at the natural rate of unemployment.",
              "Up to 3 marks: expectations mechanism: expansion moves the economy up the SRPC; workers' expected inflation rises; they demand higher wages; SRPC shifts up; unemployment returns to the natural rate at a higher inflation rate.",
              "Up to 1 mark: implication: demand management cannot permanently reduce unemployment below the natural rate; supply-side policies needed to shift the LRPC left.",
              "Max 5 without a diagram or a clear description.",
            ],
            model: `**Short-run Phillips curve (SRPC)**
The SRPC shows an **inverse** relationship between unemployment and inflation. When AD rises, firms hire more workers, **so** unemployment falls. As the labour market tightens, firms bid up wages and demand-pull pressure grows, **so** inflation rises. This suggests a trade-off: lower unemployment at the cost of higher inflation.

**Long-run Phillips curve (LRPC)**
The monetarist view is that the LRPC is **vertical** at the **natural rate of unemployment**, so in the long run there is **no trade-off**.

**Diagram (described)**: inflation on the vertical axis, unemployment on the horizontal. A vertical LRPC at the natural rate (say 5%). SRPC1 crosses it at 2% inflation (point A). SRPC2 lies above SRPC1 and crosses the LRPC at 4% inflation (point C).

**The expectations mechanism**
1. The economy starts at A: 5% unemployment, 2% inflation, and people expect 2% inflation.
2. The government raises AD. Firms hire more and unemployment falls to 3%, with inflation rising to 4%: a movement **along** SRPC1 to point B.
3. Workers realise that prices are rising faster than they expected, **so** their real wages have fallen. They **expect** 4% inflation and demand higher money wages.
4. Higher wage costs mean firms cut back hiring, **so** unemployment returns to 5%. The SRPC **shifts up** to SRPC2: the economy is at C, with the same unemployment but higher inflation.

**Implication**: demand-side policy can only reduce unemployment below the natural rate **temporarily**. To lower unemployment permanently, the government must reduce the natural rate itself with **supply-side policies** (training, better job information), which shift the LRPC to the left.`,
          },
          {
            id: "a-economics-10-4",
            part: "10.3",
            paper: "P4",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether an independent central bank is likely to be more successful at keeping inflation low than a government that controls interest rates itself.",
            scheme: [
              "Analysis (up to 6 marks): independence removes political pressure to cut rates before elections; credibility anchors inflation expectations, so wage and price setters expect low inflation and inflation stays low; clear inflation target improves accountability; government control may give short-termism and an inflationary bias.",
              "Evaluation (up to 6 marks): independence does not help with cost-push or imported inflation; monetary policy has time lags and may be weak if transmission is poor (small banking sector, fixed exchange rate); coordination with fiscal policy matters: loose fiscal policy can undermine it; democratic accountability concerns; credibility depends on track record. Justified conclusion.",
            ],
            model: `**Definition**: an independent central bank sets interest rates itself, usually to meet an inflation target, without instructions from the government.

**Why it may be more successful (analysis)**
- **No political cycle**: a government may cut interest rates before an election to boost spending and jobs, **so** AD rises, **which leads to** higher inflation after the election. An independent bank has no reason to do this.
- **Credibility and expectations**: if firms and workers believe the bank will raise rates whenever inflation goes above target, they **expect** low inflation. **So** they set modest price rises and wage demands, **which keeps** actual inflation low with smaller interest rate changes. Expectations become self-fulfilling in a good way.
- **Expertise and focus**: the bank can focus on one target rather than balancing many political goals.

**Limits (evaluation)**
- **Cause of inflation**: if inflation comes from world oil or food prices, raising interest rates cannot lower those prices and may cause a recession. Independence does not solve cost-push or imported inflation.
- **Transmission**: in an economy where few households borrow from banks, or with a fixed exchange rate, interest rates have weak effects on spending, so even a credible bank has limited power.
- **Fiscal policy**: if the government runs large deficits and spends heavily, AD rises and the bank must raise rates sharply, which can harm growth. Success needs **coordination**.
- **Accountability**: unelected officials make decisions that affect jobs and mortgages; independence must come with transparency.
- Credibility is earned over time; a newly independent bank may not be trusted at first.

**Judgement**: an independent central bank is likely to be more successful at keeping **demand-pull** inflation low, mainly because it removes political short-termism and anchors expectations. However, it is less useful against imported cost-push inflation and depends on sensible fiscal policy. Independence improves the chances of low inflation but does not guarantee it.`,
          },
          {
            id: "a-economics-10-5",
            part: "10.1, 10.3",
            paper: "P4",
            cmd: "Evaluate",
            marks: 20,
            stem: null,
            q: "Evaluate whether supply-side policies are the most effective way for a government to achieve all of its macroeconomic objectives at the same time.",
            scheme: [
              "Knowledge and analysis (up to 12 marks): identify objectives (growth, low unemployment, low and stable inflation, balance of payments stability). Explain market-based and interventionist supply-side policies and how shifting LRAS right raises output, lowers the price level, reduces structural/natural unemployment and improves competitiveness (current account) at once. AD/LRAS diagram. Contrast with demand-side policies that create trade-offs (Phillips curve, growth vs current account).",
              "Evaluation (up to 8 marks): long time lags; costly (budget deficit) and uncertain results; market-based policies may increase inequality; do not help with cyclical unemployment or a sudden recession, where demand-side policy is needed; effects depend on implementation and on demand being there to buy extra output; the best approach is a policy mix. Clear conclusion on 'most effective' and 'at the same time'.",
              "Max 10 if no evaluation.",
            ],
            model: `**Introduction**
The main macroeconomic objectives are **sustained economic growth, low unemployment, low and stable inflation, and a stable balance of payments** (current account). **Supply-side policies** aim to increase the economy's productive capacity, shifting LRAS to the right. They can be **market-based** (tax cuts, deregulation, privatisation, labour market reform) or **interventionist** (education and training, infrastructure, research grants).

**Why supply-side policies can meet all objectives together (analysis)**
**Diagram**: AD and a vertical (or Keynesian) LRAS. LRAS shifts right from LRAS1 to LRAS2. With AD unchanged, real output rises (Y1 to Y2) and the price level falls (P1 to P2).
- **Growth**: higher productive capacity allows **sustained** growth in real GDP without the economy overheating.
- **Inflation**: because supply rises, the price level falls or rises more slowly; productivity gains reduce unit costs and **cost-push** pressure.
- **Unemployment**: training and better job information reduce **structural and frictional** unemployment, lowering the natural rate (shifting the long-run Phillips curve left).
- **Current account**: lower unit costs and better quality make exports more competitive and domestic goods better substitutes for imports, **so** the current account improves.

This is the key strength: demand-side policies usually involve **trade-offs**. Raising AD lowers unemployment but raises inflation and imports; cutting AD lowers inflation but raises unemployment. Supply-side policies avoid these conflicts.

**Limitations (evaluation)**
- **Time lags**: training a workforce or building a port takes years. In a sudden recession, supply-side policy does nothing for **cyclical** unemployment now; expansionary fiscal or monetary policy is needed.
- **Cost and the budget**: interventionist policies need large government spending, and tax cuts reduce revenue. This can widen the budget deficit and national debt.
- **Uncertain results**: tax cuts may not raise work effort or investment if other factors (confidence, infrastructure, demand) are weak. Deregulation and labour market reform may reduce job security and **increase inequality**.
- **Demand still matters**: extra capacity only becomes extra output if there is enough AD to buy it; otherwise the economy simply has more spare capacity.
- **Short-term demand effects**: infrastructure spending also raises AD in the short run, which can add to inflation before capacity increases.
- **External shocks**: a world oil price rise or global recession can push objectives off course whatever the domestic supply-side policy.

**Policy mix**
The most realistic approach is to use **demand-side policies to stabilise the cycle in the short run** (monetary policy for inflation, fiscal policy in deep recessions) and **supply-side policies to raise long-run capacity**. For a small open economy, supply-side improvements in skills, infrastructure and export competitiveness are especially important for the current account.

**Conclusion**
Supply-side policies are the policy type most able to improve all the macroeconomic objectives **together** in the long run, because they shift LRAS and avoid the trade-offs of demand management. However, they are not the most effective in the **short run**, are costly and uncertain, and cannot deal with cyclical problems or external shocks. So they are the most effective **long-run** foundation, but must be combined with demand-side policies to achieve all objectives at the same time.`,
          },
        ],
        games: [
          { name: "Expectation Trap", idea: "A Phillips curve board where students play the government trying to keep unemployment low, while a 'workers' team updates inflation expectations each round.", how: "The government team chooses to boost AD or hold steady. Unemployment falls at first, but the workers' team then raises its expected inflation, shifting the short-run curve up. After a few rounds the class sees the economy back at the natural rate with higher inflation. A supply-side card lets them try shifting the long-run curve instead.", teaches: "10.2" },
          { name: "Four Dials", idea: "A dashboard with four dials (growth, unemployment, inflation, current account) and a hand of policy cards with hidden side effects.", how: "Each turn teams play one policy card (interest rate rise, infrastructure, tax cut, tariff, training). The dials move after a lag set by the card type, and each card has a hidden side effect on another dial. Teams must explain the trade-off before the next turn. Scenario cards (oil shock, global recession, tourism boom) test which policy mix works.", teaches: "10.1, 10.2, 10.3" },
        ],
      },
      "11": {
        gaps: "The notes stated the Marshall-Lerner condition but did not apply it to numbers, did not explain trade creation and trade diversion step by step, did not give the three HDI dimensions precisely, and did not weigh fixed against floating exchange rates for a small open economy.",
        quick: `## Must-know definitions
- **Marshall-Lerner condition**: a depreciation will improve the current account only if the sum of the price elasticities of demand for exports and imports is greater than 1.
- **J-curve effect**: after a depreciation, the current account first worsens (demand is inelastic in the short run) and then improves as quantities adjust.
- **Trade creation**: when joining a customs union causes a country to switch from a higher-cost domestic producer to a lower-cost producer in a member country.
- **Trade diversion**: when joining a customs union causes a country to switch from a lower-cost producer outside the union to a higher-cost producer inside it, because of the common external tariff.
- **Human Development Index (HDI)**: a composite measure of development based on life expectancy at birth, education (mean and expected years of schooling) and GNI per capita at PPP. It ranges from 0 to 1.
- **Foreign direct investment (FDI)**: investment by a firm in productive assets in another country, such as a factory or hotel, with a lasting controlling interest.

## Common mistakes
- Using the signs in Marshall-Lerner. Add the **absolute** values of the two PEDs.
- Saying a customs union is always good because tariffs fall. Trade diversion can reduce welfare.
- Treating growth and development as the same thing. Development includes health, education, freedom and choice.
- Listing FDI benefits without evaluating who keeps the profits and whether skills transfer.

## Exam technique
- Data on development: compare **at least two** indicators and explain why they disagree (distribution, spending on health and education, informal sector).
- Exchange rate essays: compare systems on **certainty, adjustment, monetary independence, reserves and inflation discipline**, then decide for the economy in the question (small, open, import-dependent).
- Development essays: always take the **host country's** point of view and give a time dimension (short run vs long run).`,
        questions: [
          {
            id: "a-economics-11-1",
            part: "11.1",
            paper: "P4",
            cmd: "Explain",
            marks: 3,
            stem: "An economy's currency depreciates by 10%. The price elasticity of demand for its exports is estimated at -0.3 and for its imports at -0.4.",
            q: "Using the Marshall-Lerner condition, explain the likely effect of the depreciation on the current account.",
            scheme: [
              "1 mark: Marshall-Lerner condition stated: sum of PEDs for exports and imports must exceed 1 (absolute values)",
              "1 mark: 0.3 + 0.4 = 0.7, which is less than 1",
              "1 mark: so the current account balance is likely to worsen: export revenue rises only slightly while spending on dearer imports rises",
            ],
            model: `The **Marshall-Lerner condition** says a depreciation improves the current account only if the sum of the price elasticities of demand for exports and imports (ignoring signs) is **greater than 1**.

Here: 0.3 + 0.4 = **0.7**, which is **less than 1**.

Demand for both is price inelastic, **so** export volumes rise only a little and import volumes fall only a little. Because each import now costs more in domestic currency, total spending on imports **rises**. The current account is therefore likely to **worsen**, at least until elasticities increase in the long run.`,
          },
          {
            id: "a-economics-11-2",
            part: "11.3, 11.4",
            paper: "P4",
            cmd: "Explain",
            marks: 3,
            stem: "Data for two economies:\n\n| | Country P | Country Q |\n|---|---|---|\n| GNI per capita (PPP, US$) | 30 000 | 18 000 |\n| HDI | 0.72 | 0.80 |\n| Life expectancy (years) | 66 | 76 |",
            q: "Using the data, explain why Country P has a higher GNI per capita but a lower HDI than Country Q.",
            scheme: [
              "1 mark: HDI includes health (life expectancy) and education, not only income",
              "1 mark: use of data: Country P's life expectancy is 10 years lower, pulling its HDI down",
              "1 mark: reason: income may be unequally distributed (e.g. from a single resource such as oil) or less is spent on health and education, so high average income does not translate into wider development",
            ],
            model: `HDI combines **three** dimensions: income (GNI per capita at PPP), **health** (life expectancy) and **education** (years of schooling). GNI per capita measures income only.

Country P has higher income (US$ 30 000 vs US$ 18 000) but life expectancy is **10 years lower** (66 vs 76), which pulls its HDI down.

A likely reason is that P's income is **unequally distributed**, for example earned mainly from a natural resource and kept by a small group, or that less of it is spent on **health and education**. So high average income has not been turned into longer, healthier, better-educated lives for most people.`,
          },
          {
            id: "a-economics-11-3",
            part: "11.6",
            paper: "P4",
            cmd: "Explain",
            marks: 4,
            stem: "Country R joins a customs union with its neighbours.\n\n- Steel rods: before joining, R's own producers supplied the market at Rs 500 per rod, because imports faced a high tariff and cost Rs 560. After joining, a member country sells steel rods in R at Rs 450 with no tariff.\n- Cement: before joining, R imported cement from Country Z (outside the union) at Rs 300 per bag, including a 20% tariff. After joining, a member country sells cement in R at Rs 290 with no tariff, while cement from Z faces the union's common external tariff and now costs Rs 330.",
            q: "Using the data, explain the difference between trade creation and trade diversion.",
            scheme: [
              "1 mark: trade creation: switching from a higher-cost source to a lower-cost producer within the union, increasing trade and efficiency",
              "1 mark: trade diversion: switching from a lower-cost non-member to a higher-cost member because of the common external tariff",
              "1 mark: application: steel rods: R switches from its own producers (Rs 500) to the cheaper member (Rs 450), so this is trade creation",
              "1 mark: application: cement: without the tariff Z's cement costs Rs 250 (300 ÷ 1.2), cheaper than the member's Rs 290, so switching to the member is trade diversion",
            ],
            model: `**Trade creation** happens when joining a customs union means a country switches from a **higher-cost** producer to a **lower-cost** producer inside the union, so more efficient producers supply the market. **Steel rods**: R used to buy from its own producers at Rs 500; now it buys from the member at Rs 450. Consumers pay less, more is traded, and resources move to the more efficient producer.

**Trade diversion** happens when the **common external tariff** makes a country switch from a **lower-cost** producer outside the union to a **higher-cost** producer inside it. **Cement**: without any tariff, Z's cement costs 300 ÷ 1.2 = **Rs 250**, cheaper to produce than the member's Rs 290. But the common external tariff raises Z's price to Rs 330, **so** R now buys from the member. R's consumers pay a little less than before (Rs 290 instead of Rs 300), but the lowest-cost producer has been replaced by a less efficient one, and R's government loses the tariff revenue it used to collect on cement from Z.`,
          },
          {
            id: "a-economics-11-4",
            part: "11.5",
            paper: "P4",
            cmd: "Explain",
            marks: 8,
            stem: null,
            q: "Explain how foreign direct investment (FDI) by multinational companies may affect a developing economy.",
            scheme: [
              "Up to 2 marks: define FDI and multinational company.",
              "Up to 4 marks: benefits developed as chains: jobs and incomes (multiplier); transfer of technology and management skills raising productivity; tax revenue funding public services; export earnings improving the current account; infrastructure built.",
              "Up to 2 marks: costs developed: repatriation of profits (primary income outflow); low-skill jobs with little skill transfer; environmental damage and use of natural resources; local firms crowded out; influence over government policy, tax incentives reduce revenue.",
              "Max 5 if only benefits or only costs.",
            ],
            model: `**Definitions**: **FDI** is investment by a firm in productive assets in another country with a lasting controlling interest, such as a hotel, factory or call centre. A **multinational company** is a firm that produces in more than one country.

**Possible benefits**
- **Jobs and incomes**: building and running a factory employs local workers, **so** household incomes rise, **which leads to** more spending and a **multiplier** effect on national income.
- **Technology and skills**: multinationals bring modern machinery and management methods. Local workers and suppliers learn these, **so** productivity rises beyond the multinational itself.
- **Tax revenue**: corporate and income taxes paid by the firm and its workers fund schools, health and infrastructure.
- **Current account**: export-oriented FDI (e.g. textile or ICT exports) raises export earnings.

**Possible costs**
- **Profit repatriation**: profits sent back to the parent company are an outflow of **primary income**, so the gain to national income is smaller than the gain to output (GDP rises more than GNI).
- **Limited skill transfer**: if most jobs are low-skilled and managers are brought from abroad, the long-term development benefit is small.
- **Environmental damage** and over-use of natural resources, especially if regulation is weak.
- **Local firms** may be driven out by a large, efficient competitor, and governments may offer large tax breaks to attract FDI, reducing the revenue gained.

Whether FDI helps development overall depends on the type of investment, how long the firm stays, links with local suppliers and how well the government regulates and taxes it.`,
          },
          {
            id: "a-economics-11-5",
            part: "11.2",
            paper: "P4",
            cmd: "Assess",
            marks: 12,
            stem: null,
            q: "Assess whether a fixed exchange rate system is better than a floating exchange rate system for a small, open economy that imports most of its food and fuel.",
            scheme: [
              "Analysis (up to 6 marks): fixed: certainty for traders and investors, lower transaction risk, discipline against inflation, avoids imported inflation from depreciation; requires reserves and interest rates set to defend the peg. Floating: automatic adjustment of current account imbalances, independent monetary policy, no need for large reserves; but volatility and uncertainty, imported inflation when the currency falls.",
              "Evaluation (up to 6 marks): depends on level of foreign reserves, credibility of the peg, whether the peg is set at the right level (overvalued peg harms exports), size of external shocks, inflation history, which currency it pegs to; managed float as a compromise. Justified conclusion for the economy described.",
            ],
            model: `**Definitions**: under a **fixed** exchange rate, the central bank keeps the currency at a set value against another currency (or a basket) by buying and selling foreign reserves and adjusting interest rates. Under a **floating** system, the exchange rate is set by demand and supply in the foreign exchange market.

**Case for a fixed rate (analysis)**
- **Price stability**: the economy imports most of its food and fuel. Under a float, a fall in the currency raises the domestic price of these essentials, **so** inflation rises and the poor suffer most. A fixed rate removes this source of **imported inflation**.
- **Certainty**: exporters, importers and foreign investors know the future exchange rate, **so** trade and FDI face less risk, **which encourages** investment and tourism.
- **Discipline**: the government cannot allow high inflation without threatening the peg, so policy must stay responsible.

**Case for a floating rate (analysis)**
- **Automatic adjustment**: if the current account goes into deficit, demand for the currency falls and it depreciates, **so** exports become cheaper and imports dearer, helping to correct the deficit without the government acting.
- **Independent monetary policy**: interest rates can be set to suit the domestic economy rather than to defend the peg.
- **No need for large reserves**: defending a peg can drain foreign currency reserves, which a small economy may not have.

**Evaluation**
- **Reserves and credibility**: a fixed rate only works if the central bank has enough reserves and markets believe the peg will hold. If speculators think it will be devalued, they sell the currency and can force a crisis.
- **Is the peg at the right level?** An overvalued peg makes exports uncompetitive and widens the deficit; an undervalued one adds to inflation.
- **Elasticities**: because food and fuel imports are price inelastic, a floating depreciation would do little to cut import volumes, weakening the main advantage of floating for this economy.
- **Shocks**: with a fixed rate, a large external shock (a fall in tourism) must be absorbed through lower output and jobs instead of a currency fall.
- A **managed float** offers a compromise: the central bank smooths sharp movements but lets the rate adjust over time.

**Judgement**: for a small, open economy that depends on imported food and fuel, a fixed or tightly managed rate has strong advantages because it limits imported inflation and gives certainty to trade and tourism. However, it is only better **if** the economy has enough reserves, a credible central bank and a peg at a sustainable level. Without these, a managed float is likely to be safer than a hard peg.`,
          },
        ],
        games: [
          { name: "Customs Union Draft", idea: "Students play countries choosing whether to join a customs union, with price cards for each product from members, non-members and domestic firms.", how: "Each team sees the cost of buying cement, rice and phones from different sources before and after the common external tariff. They decide to join or stay out, then the game totals consumer savings, lost tariff revenue and whether each switch was trade creation or trade diversion. Teams defend their choice to the class.", teaches: "11.6, 11.5" },
          { name: "Development Detective", idea: "A data puzzle where students get indicator cards for mystery countries (income, life expectancy, schooling, informal employment, dependency ratio) and must rank and explain them.", how: "Teams first rank countries by GNI per capita, then by HDI, and must explain every country that changes place using the data. Bonus cards reveal one fact (oil exporter, high remittances, young population) that confirms or breaks their explanation. Ends with a 'which policy first' vote for one country.", teaches: "11.3, 11.4" },
        ],
      },
    },
  },
];
