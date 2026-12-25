// Cambridge International AS & A Level Business 9609 question bank (as-business, a-business).
// Questions are original, written in Cambridge style for practice; they are not taken from past papers or mark schemes.

const asChapters = {};
const aChapters = {};

asChapters["1"] = {
  gaps: "The notes never define opportunity cost, incorporated vs unincorporated status, separate legal personality or the triple bottom line, and say nothing about family businesses or the difference between objectives, strategy and tactics.",
  quick: `### Must-know definitions
- **Opportunity cost**: the benefit of the next best alternative given up when a choice is made.
- **Added value**: the difference between the selling price of a product and the cost of the bought-in materials and components.
- **Unincorporated business**: no separate legal identity from its owner(s), so the owners have unlimited liability (sole trader, most partnerships).
- **Incorporated business**: a company with a **separate legal personality**; it can own assets, sue and be sued in its own name, and shareholders have limited liability.
- **Triple bottom line**: judging a business on profit, people (social impact) and planet (environmental impact).
- **Corporate objective** vs **strategy** vs **tactic**: the goal, the long-term plan to reach it, the short-term action within the plan.

### Common mistakes
- Saying a plc is "owned by the government". Public limited company is private sector; public sector means state-owned.
- Treating limited liability as "the business cannot lose money". Only the shareholders' personal assets are protected.
- Writing that every business wants profit maximisation. A start-up may want survival, a social enterprise a social aim.
- Forgetting family businesses: quick decisions and trust, but possible conflict between family and business aims and weak succession planning.

### Exam technique
- Define the key term in the first line of every answer.
- Stakeholder questions: name the specific stakeholder in the case and say what they gain or lose.
- 20-mark essays: two developed sides, then a judgement that says "it depends on..." with a reason linked to type, size or stage of business.`,
  questions: [
    {
      id: "as-business-1-1", part: "1.1", paper: "P1", cmd: "Define", marks: 2, stem: null,
      q: "Define the term 'added value'.",
      scheme: [
        "2 marks: the difference between the selling price of a product and the cost of the bought-in materials/components used to make it.",
        "1 mark: partial answer, e.g. 'increasing the value of a product' or 'price minus costs' without reference to bought-in inputs.",
      ],
      model: `Added value is the difference between the price a business sells its product for and the cost of the bought-in materials and components used to make it.`,
    },
    {
      id: "as-business-1-2", part: "1.2", paper: "P1", cmd: "Explain", marks: 3, stem: null,
      q: "Explain why a social enterprise might still aim to make a profit.",
      scheme: [
        "1 mark: knowledge of social enterprise (a business with social/environmental aims that trades to fund them).",
        "1 mark: a reason, e.g. profit is needed to survive, reinvest or fund the social aim.",
        "1 mark: developed explanation of how the profit supports the social aim (because... so...).",
      ],
      model: `A social enterprise is a business that sells goods or services to achieve social or environmental objectives, not just financial ones. It still needs profit because it has costs like wages and rent to cover, so without a surplus it would not survive. The profit it makes is reinvested into its cause, for example a café that trains young unemployed people can only take on more trainees if it earns enough to pay for them, which means profit is the tool that lets it grow its social impact.`,
    },
    {
      id: "as-business-1-3", part: "1.3", paper: "P2", cmd: "Calculate", marks: 2,
      stem: "Kaveri Spices Ltd (KS) is a family-owned private limited company in Rose-Hill that sells packaged spice blends to supermarkets. Last year KS had revenue of Rs 18m in a national market for spice blends worth Rs 120m. The founder, Mrs Pillay, owns 60% of the shares and her two sons own the rest. The sons want to convert KS into a public limited company (plc) to raise Rs 40m for a new factory. Mrs Pillay worries about losing control and about the company's promise to buy chillies at fair prices from small local farmers.",
      q: "Calculate KS's market share last year.",
      scheme: [
        "1 mark: correct method, Rs 18m ÷ Rs 120m × 100.",
        "1 mark: correct answer 15% (with % sign).",
        "Correct answer with no working = 2 marks.",
      ],
      model: `Market share = firm's sales ÷ total market sales × 100
= Rs 18m ÷ Rs 120m × 100
= 15%`,
    },
    {
      id: "as-business-1-4", part: "1.2", paper: "P2", cmd: "Analyse", marks: 8,
      stem: "Kaveri Spices Ltd (KS) is a family-owned private limited company in Rose-Hill that sells packaged spice blends to supermarkets. Last year KS had revenue of Rs 18m in a national market for spice blends worth Rs 120m. The founder, Mrs Pillay, owns 60% of the shares and her two sons own the rest. The sons want to convert KS into a public limited company (plc) to raise Rs 40m for a new factory. Mrs Pillay worries about losing control and about the company's promise to buy chillies at fair prices from small local farmers.",
      q: "Analyse two benefits to KS of becoming a public limited company.",
      scheme: [
        "Knowledge (max 2): features of a plc, e.g. shares sold to the public on a stock exchange, access to large amounts of capital, no repayment or interest on share capital, higher status.",
        "Application (max 2): use of case, e.g. the Rs 40m needed for the new factory, family currently own all shares, market share of 15%.",
        "Analysis (max 4): developed chains of reasoning showing how each benefit helps KS (e.g. Rs 40m without interest so cash flow is protected while the factory is built; higher profile with supermarkets so bargaining power rises).",
        "Two benefits needed for full analysis marks; one benefit only, max 6.",
      ],
      model: `Knowledge: a public limited company (plc) is a limited company that can sell its shares to the general public, usually through a stock exchange.

Benefit 1, a large amount of finance with no repayment. Understanding: when a plc sells new shares, the money is permanent capital. There is no interest to pay and no fixed repayment date, so the company's cash flow is not drained the way it would be with a loan. Application: KS needs Rs 40m for a new factory, more than twice its yearly revenue of Rs 18m, so a bank may refuse to lend that much or charge high interest. Analysis: by raising the Rs 40m from new shareholders, KS can build the factory without adding repayments during the years when the factory is still being built and earning nothing, which means it is less likely to run into a cash flow crisis.

Benefit 2, higher status and easier future growth. Understanding: plcs must publish detailed accounts, so suppliers, banks and big customers see them as more established. Application: KS already holds 15% of the national market and sells to supermarkets. Analysis: as a plc it may win bigger supermarket contracts and better credit terms from suppliers, so its revenue could grow faster, and later expansion (for example exporting) could again be financed by issuing shares.

Overall, both benefits link to the main problem in the case: finding Rs 40m and growing beyond a 15% share.`,
    },
    {
      id: "as-business-1-5", part: "1.5", paper: "P2", cmd: "Evaluate", marks: 12,
      stem: "Kaveri Spices Ltd (KS) is a family-owned private limited company in Rose-Hill that sells packaged spice blends to supermarkets. Last year KS had revenue of Rs 18m in a national market for spice blends worth Rs 120m. The founder, Mrs Pillay, owns 60% of the shares and her two sons own the rest. The sons want to convert KS into a public limited company (plc) to raise Rs 40m for a new factory. Mrs Pillay worries about losing control and about the company's promise to buy chillies at fair prices from small local farmers.",
      q: "Evaluate whether KS should convert to a public limited company.",
      scheme: [
        "Knowledge (max 2): features, advantages and disadvantages of a plc (finance, loss of control, takeover risk, cost and disclosure, short-term pressure from shareholders).",
        "Application (max 2): Rs 40m factory, Mrs Pillay's 60% stake, the fair-price promise to farmers, family ownership.",
        "Analysis (max 4): developed arguments for and against using the case.",
        "Evaluation (max 4): a justified judgement on whether KS should convert, e.g. weighing the need for finance against the risk to control and to the ethical objective; 'it depends on' factors; alternative such as a bank loan or selling a minority stake.",
        "An unsupported one-word decision earns no evaluation marks.",
      ],
      model: `Knowledge: a plc can sell shares to the public on a stock exchange, while a private limited company can only sell shares privately.

For converting. Understanding: share capital never has to be repaid and carries no interest. Application: KS needs Rs 40m, over twice its Rs 18m revenue, which would be a huge loan for a family firm. Analysis: raising it through shares means the new factory does not create monthly repayments, so KS keeps its cash for buying chillies and paying staff while the factory gets going.

Against converting. Understanding: anyone can buy plc shares, so the original owners can lose control, and outside shareholders often want high, quick dividends. Application: Mrs Pillay owns 60% now. If enough new shares are sold to raise Rs 40m, her stake could fall below 50%. Analysis: new shareholders could then vote to cut costs by buying cheaper imported chillies, breaking the fair-price promise to local farmers, which could hurt KS's reputation and the farmers who depend on it. Becoming a plc is also costly (legal fees, publishing accounts) and opens KS to takeover.

Evaluation: overall, conversion solves the finance problem but threatens the two things Mrs Pillay values most: control and the ethical objective. It depends on how many shares must be sold. If the family can keep over 50%, the risk is smaller. However, KS is a mid-sized business with a 15% share, so a stock market listing may be too expensive for the size of the firm. A better choice may be to stay a private limited company and combine a bank loan with selling a minority stake to one investor who supports the fair-price policy. KS should only convert if the family keeps majority control written into its plans.`,
    },
  ],
  games: [
    { name: "Liability Ladder", idea: "Students run a fictional Mauritian stall that grows step by step from sole trader to plc, and each rung changes who can lose what.", how: "Each round deals an event card (a big debt, a lawsuit, a need for Rs 40m). Teams choose to stay or climb to the next legal structure, then reveal what happens to the owners' personal savings and control. Points for choices that fit the business's size and aims.", teaches: "1.2, 1.3" },
    { name: "Stakeholder Tug", idea: "A tug-of-war board where each stakeholder pulls a decision towards their interest.", how: "A decision card is drawn (close a factory, raise prices, pay a dividend). Students play stakeholder cards with power and interest values from a Mendelow grid; the side with the most weighted pull wins, then the class must name the conflict and suggest a compromise.", teaches: "1.4, 1.5" },
  ],
};

asChapters["2"] = {
  gaps: "The notes give theory names but not the definitions examiners want (recruitment vs selection, job enrichment vs enlargement vs rotation, empowerment), the absenteeism and productivity formulas, Maslow's level names, or the common error that Herzberg sees pay as a motivator.",
  quick: `### Must-know definitions
- **Recruitment**: attracting suitable applicants for a vacancy. **Selection**: choosing the best applicant from those who applied.
- **Job enlargement**: adding more tasks at the same level (horizontal). **Job enrichment**: adding tasks with more responsibility and challenge (vertical). **Job rotation**: moving workers between tasks of similar difficulty.
- **Empowerment**: giving workers the authority to make decisions about their own work.
- **Absenteeism rate** = days absent ÷ total possible working days × 100. **Labour productivity** = output ÷ number of workers (per period).
- **Maslow's levels**: physiological, safety, social (love and belonging), esteem, self-actualisation.

### Common mistakes
- Saying Herzberg thinks pay motivates. In his theory pay is a **hygiene factor**: poor pay causes dissatisfaction, but more pay does not create lasting motivation.
- Mixing up job enlargement and job enrichment.
- Describing a theory with no link to the case. A theory only earns marks once it explains the workers in front of you.
- Calling leadership and management the same thing.

### Exam technique
- Labour turnover and absenteeism: show the formula, then interpret (high, low, compared with what?).
- Motivation answers: name the theory, explain the mechanism, apply to the job in the case (piece-rate suits measurable output, not a nurse or receptionist).
- Leadership "best style" questions: always conclude "it depends on" the task, the workers' skills and the time available.`,
  questions: [
    {
      id: "as-business-2-1", part: "2.2", paper: "P1", cmd: "Explain", marks: 3, stem: null,
      q: "Explain the difference between hygiene factors and motivators in Herzberg's two-factor theory.",
      scheme: [
        "1 mark: hygiene factors defined, e.g. pay, working conditions, company policy, job security; they prevent dissatisfaction if adequate.",
        "1 mark: motivators defined, e.g. achievement, recognition, responsibility, the work itself, advancement; they create satisfaction/motivation.",
        "1 mark: clear statement of the difference: improving hygiene factors removes dissatisfaction but does not motivate; only motivators raise motivation.",
      ],
      model: `Hygiene factors are parts of a job such as pay, working conditions and job security. If they are poor, workers become dissatisfied, but making them better only removes the dissatisfaction, it does not make people work harder. Motivators are things like recognition, responsibility and a sense of achievement, which come from the job itself and actually make workers want to perform better. So the difference is that hygiene factors stop workers being unhappy, while motivators make them motivated.`,
    },
    {
      id: "as-business-2-2", part: "2.1", paper: "P2", cmd: "Calculate", marks: 2,
      stem: "Lagoon Hotel is a beach hotel in Belle Mare with an average of 120 employees. Last year 30 employees left. Most leavers were young housekeeping and kitchen staff, who complained that the general manager, Mr Ramsamy, 'never listens'. Mr Ramsamy makes all decisions himself. The hotel's owners want him to introduce job enrichment for supervisors and a monthly team bonus linked to guest review scores.",
      q: "Calculate Lagoon Hotel's labour turnover for last year.",
      scheme: [
        "1 mark: correct method, 30 ÷ 120 × 100.",
        "1 mark: 25%.",
      ],
      model: `Labour turnover = number of staff leaving in a year ÷ average number of staff × 100
= 30 ÷ 120 × 100
= 25%`,
    },
    {
      id: "as-business-2-3", part: "2.1", paper: "P2", cmd: "Analyse", marks: 8,
      stem: "Lagoon Hotel is a beach hotel in Belle Mare with an average of 120 employees. Last year 30 employees left. Most leavers were young housekeeping and kitchen staff, who complained that the general manager, Mr Ramsamy, 'never listens'. Mr Ramsamy makes all decisions himself. The hotel's owners want him to introduce job enrichment for supervisors and a monthly team bonus linked to guest review scores.",
      q: "Analyse two effects of high labour turnover on Lagoon Hotel.",
      scheme: [
        "Knowledge (max 2): meaning of labour turnover; effects such as higher recruitment and training costs, loss of experience, lower quality of service, low morale among remaining staff, disruption.",
        "Application (max 2): 25% turnover, 30 leavers, housekeeping and kitchen roles, guest reviews, hotel service context.",
        "Analysis (max 4): developed chains showing consequences for costs, service quality, reputation or profit.",
        "One effect only: max 6.",
      ],
      model: `Knowledge: labour turnover measures the percentage of workers who leave a business over a period. At Lagoon Hotel it is 25%, so one in four workers left last year.

Effect 1, higher recruitment and training costs. Understanding: every leaver must be replaced, so the hotel pays for advertising, interviews and induction training, and new staff work slowly at first. Application: 30 housekeeping and kitchen staff left, so Lagoon Hotel had to recruit and train about 30 replacements in one year. Analysis: these costs come straight off profit, and while new staff learn, rooms may be cleaned more slowly, so managers may need to pay overtime to existing staff, raising costs further.

Effect 2, weaker service quality and reputation. Understanding: experienced staff know the hotel's standards and regular guests; when they leave, mistakes become more likely. Application: in a beach hotel, guests notice dirty rooms or slow meals at once and write online reviews. Analysis: worse reviews mean fewer bookings or lower room prices, which cuts revenue. It also hurts the owners' new bonus plan, because the bonus is tied to review scores, so remaining staff may miss the bonus and become demotivated, which could push turnover even higher.

Overall, high turnover hits Lagoon Hotel twice: it raises costs and lowers revenue.`,
    },
    {
      id: "as-business-2-4", part: "2.2", paper: "P2", cmd: "Evaluate", marks: 12,
      stem: "Lagoon Hotel is a beach hotel in Belle Mare with an average of 120 employees. Last year 30 employees left. Most leavers were young housekeeping and kitchen staff, who complained that the general manager, Mr Ramsamy, 'never listens'. Mr Ramsamy makes all decisions himself. The hotel's owners want him to introduce job enrichment for supervisors and a monthly team bonus linked to guest review scores.",
      q: "Evaluate whether a monthly team bonus is the best way for Lagoon Hotel to reduce its labour turnover.",
      scheme: [
        "Knowledge (max 2): financial and non-financial motivation methods; relevant theory (Herzberg, Maslow, Mayo, Taylor).",
        "Application (max 2): leavers complain Mr Ramsamy 'never listens', autocratic style, 25% turnover, review-linked bonus, job enrichment for supervisors.",
        "Analysis (max 4): how a team bonus could or could not reduce turnover; comparison with alternatives such as changing leadership style or job enrichment.",
        "Evaluation (max 4): justified judgement, e.g. the main cause is the manager's style so a bonus alone treats the symptom; depends on bonus size and fairness.",
      ],
      model: `Knowledge: a team bonus is a financial reward paid to a group when it meets a target, here guest review scores.

Why it could work. Understanding: extra money raises take-home pay and a team target encourages staff to help each other. Application: housekeeping and kitchen staff are often low paid, so an extra monthly payment may give them a reason to stay rather than move to another hotel. Analysis: using Maslow, extra pay helps meet physiological and safety needs, and a shared goal may build social ties between staff, so fewer may leave.

Why it may not be the best way. Understanding: Herzberg argues pay is a hygiene factor; it can remove dissatisfaction but does not create lasting motivation. Application: the leavers did not complain mainly about pay, they complained that Mr Ramsamy 'never listens' and he makes every decision himself. Analysis: the cause of the 25% turnover seems to be the autocratic leadership style, so a bonus treats the symptom, not the cause. Also, review scores depend on things staff cannot control (weather, food quality, room condition), so staff may feel the bonus is unfair, which could make them more frustrated.

Evaluation: overall the bonus is unlikely to be the best single method. It depends on how large and how fair it is, but because the real problem is not being listened to, the most effective step is to change how Mr Ramsamy manages: regular team meetings, asking staff for ideas, and the planned job enrichment for supervisors so staff have someone with authority close to them. The bonus is still useful as a support, because once staff feel valued, a reward linked to guest satisfaction reinforces the change. The best answer is a combination, led by the change in management style.`,
    },
    {
      id: "as-business-2-5", part: "2.3", paper: "P1", cmd: "Evaluate", marks: 20, stem: null,
      q: "'A democratic leadership style is always the most effective way to manage employees.' Evaluate this view.",
      scheme: [
        "Knowledge (max 3): definitions of democratic, autocratic and laissez-faire styles; relevant theory (McGregor X/Y, situational leadership).",
        "Application (max 3): use of business examples or contexts (e.g. hospital emergency, software firm, factory with new staff, crisis).",
        "Analysis (max 6): developed arguments why democratic leadership can be effective (motivation, ideas, ownership) and why it may not be (slow decisions, unskilled staff, crises, confidentiality).",
        "Evaluation (max 8): judgement on 'always'; it depends on the task, time, skills of workers, culture and size of business; supported conclusion.",
        "Answers with no judgement: max 12.",
      ],
      model: `Introduction (knowledge): leadership style is the way a manager makes decisions and deals with staff. A democratic leader involves employees in decisions and listens to their views before deciding. An autocratic leader decides alone and gives orders. A laissez-faire leader leaves most decisions to the staff.

Argument for democratic leadership. Understanding: when workers help make a decision, they understand it and feel ownership of it. Using McGregor, this treats them as Theory Y workers who want responsibility. Application: in a software company, programmers often know more about the technical problem than the manager. Analysis: by asking them, the manager gets better ideas, workers feel valued (meeting Maslow's esteem needs), so motivation and productivity rise and labour turnover falls, saving recruitment costs.

Argument against. Understanding: consultation takes time and needs workers with the skills to contribute. Application: in an emergency, such as a fire in a factory or a product recall, decisions are needed in minutes. With new, unskilled seasonal workers at a fruit packing plant, staff may not have the knowledge to add useful ideas. Analysis: democratic leadership here would slow decisions, cause confusion and could even put safety at risk, so an autocratic style is more effective. Some decisions, like redundancies or confidential takeover talks, cannot be openly discussed at all.

A third view. Laissez-faire can suit highly skilled, self-motivated teams such as a design studio, where even consultation can feel like interference.

Evaluation and judgement: the statement is wrong because of the word 'always'. Democratic leadership is often the most effective for skilled workers on long-term decisions, and it is good for motivation. However, the best style depends on the situation: the time available, the skills and attitudes of the workforce, the type of decision and the culture of the business. A good manager adapts, being autocratic in a crisis and democratic when planning. So democratic leadership is usually effective, but no single style is always the most effective.`,
    },
  ],
  games: [
    { name: "Hygiene or Hero?", idea: "A fast sorting game where workplace changes slide in and students drop them into Herzberg's hygiene or motivator bins, then predict the effect on a worker's mood meter.", how: "Cards like 'new air conditioning', 'chosen to train newcomers', '5% pay rise' appear. Correct sorting fills the mood meter; hygiene cards only stop it falling, motivator cards make it rise, so students feel the theory in the scoring.", teaches: "2.2" },
    { name: "Crisis Captain", idea: "Students lead a team through short scenarios and pick a leadership style for each, scored on speed and staff morale.", how: "Scenario cards (kitchen fire, planning next year's menu, new trainee team, creative ad campaign) each carry a timer and a staff skill level. Picking autocratic, democratic or laissez-faire changes two bars, decision speed and morale; students must justify the choice before the reveal.", teaches: "2.3" },
  ],
};

asChapters["3"] = {
  gaps: "The notes miss USP and product differentiation, the market growth formula, how to read a PED figure (elastic vs inelastic and the revenue rule), and the YED formula with its meaning for normal and inferior goods.",
  quick: `### Must-know definitions
- **Unique selling point (USP)**: a feature that makes a product different from all rivals and gives customers a reason to choose it.
- **Product differentiation**: making a product distinct from competitors' so it is less easy to substitute.
- **Market growth (%)** = (change in market size ÷ original market size) × 100.
- **Price elasticity of demand (PED)** = % change in quantity demanded ÷ % change in price. Ignore the minus sign when judging size: above 1 = price elastic, below 1 = price inelastic.
- **Income elasticity of demand (YED)** = % change in quantity demanded ÷ % change in income. Positive = normal good, negative = inferior good.
- **Brand**: a name, design or symbol that identifies a product and separates it from rivals.

### Common mistakes
- Saying "demand falls" when price rises. Quantity demanded falls; demand (the whole curve) only shifts with non-price factors.
- Calling primary research "always better". It is more specific but costly; small firms often rely on secondary data.
- Listing all 4Ps with no link to the target market or life cycle stage.

### Exam technique
- Revenue rule: price inelastic, raise price, revenue rises. Price elastic, cut price, revenue rises. Prove it with figures from the case.
- Research questions: comment on sample size, bias and cost.
- For the mix, show how each P supports the others (a premium price needs premium packaging and selective places).`,
  questions: [
    {
      id: "as-business-3-1", part: "3.1", paper: "P1", cmd: "Define", marks: 2, stem: null,
      q: "Define the term 'market orientation'.",
      scheme: [
        "2 marks: an approach where the business bases its decisions (e.g. what products to make) on the needs and wants of customers identified through market research.",
        "1 mark: partial, e.g. 'focusing on customers'.",
      ],
      model: `Market orientation is an approach where a business finds out what customers want, through market research, and then designs and sells products to meet those wants.`,
    },
    {
      id: "as-business-3-2", part: "3.2", paper: "P1", cmd: "Explain", marks: 3, stem: null,
      q: "Explain one reason why a business might use quota sampling rather than random sampling.",
      scheme: [
        "1 mark: knowledge of quota sampling (a set number of people chosen from each segment, e.g. by age or gender) or random sampling.",
        "1 mark: a reason, e.g. quicker/cheaper, ensures each target group is represented, no full list of the population needed.",
        "1 mark: development of why this matters for the business.",
      ],
      model: `Quota sampling means the researcher interviews a fixed number of people from each group, for example 50 teenagers and 50 parents. One reason to use it is that it makes sure the groups the business cares about are all included. With random sampling, by chance very few teenagers might be chosen, so if the product is a new energy drink aimed at teenagers the results would not reflect its real customers. Quota sampling is also cheaper and quicker because no complete list of the population is needed, so it suits a business with a small research budget.`,
    },
    {
      id: "as-business-3-3", part: "3.1", paper: "P2", cmd: "Calculate", marks: 3,
      stem: "Island Brew Ltd (IB) in Port Louis makes bottled iced tea sold in supermarkets and school canteens. Last month IB raised its price from Rs 50 to Rs 55 per bottle. Weekly sales fell from 4,000 to 3,800 bottles. IB's marketing manager, Anjali, now plans to launch a sugar-free range aimed at health-conscious adults, after the government's campaign against sugary drinks.",
      q: "Calculate the price elasticity of demand for IB's iced tea.",
      scheme: [
        "1 mark: % change in quantity demanded = (3,800 - 4,000) ÷ 4,000 × 100 = -5%.",
        "1 mark: % change in price = (55 - 50) ÷ 50 × 100 = +10%.",
        "1 mark: PED = -5 ÷ 10 = -0.5 (accept 0.5).",
        "Correct answer with no working = 3 marks.",
      ],
      model: `PED = % change in quantity demanded ÷ % change in price
% change in quantity = (3,800 - 4,000) ÷ 4,000 × 100 = -5%
% change in price = (55 - 50) ÷ 50 × 100 = +10%
PED = -5% ÷ 10% = -0.5
So demand is price inelastic (0.5 is less than 1).`,
    },
    {
      id: "as-business-3-4", part: "3.1", paper: "P2", cmd: "Analyse", marks: 8,
      stem: "Island Brew Ltd (IB) in Port Louis makes bottled iced tea sold in supermarkets and school canteens. Last month IB raised its price from Rs 50 to Rs 55 per bottle. Weekly sales fell from 4,000 to 3,800 bottles. IB's marketing manager, Anjali, now plans to launch a sugar-free range aimed at health-conscious adults, after the government's campaign against sugary drinks.",
      q: "Analyse two ways IB could use its price elasticity of demand result in its marketing decisions.",
      scheme: [
        "Knowledge (max 2): meaning of PED; inelastic demand; link between PED and revenue.",
        "Application (max 2): PED of -0.5, revenue rose from Rs 200,000 to Rs 209,000 per week, supermarkets and canteens, new sugar-free range.",
        "Analysis (max 4): developed chains, e.g. pricing decisions and revenue, setting the price of the new range, deciding promotional spending, sales forecasting.",
        "One way only: max 6.",
      ],
      model: `Knowledge: PED measures how much quantity demanded responds to a change in price. IB's PED is -0.5, so its iced tea is price inelastic.

Way 1, setting future prices to raise revenue. Understanding: when demand is price inelastic, quantity falls by a smaller percentage than price rises, so total revenue goes up. Application: before the change IB earned 4,000 × Rs 50 = Rs 200,000 a week; after, 3,800 × Rs 55 = Rs 209,000, an extra Rs 9,000 a week. Analysis: IB now has evidence that customers are loyal, so it could raise prices again in future (for example when sugar costs rise) without losing much revenue. However it should be careful, because each rise brings the price closer to rivals and PED may become more elastic at higher prices.

Way 2, forecasting sales and production. Understanding: PED lets a business predict how many units it will sell at a new price. Application: if IB knows that a 10% rise cuts weekly sales by about 5%, it can plan how many bottles to produce. Analysis: this avoids making too many bottles that go out of date or too few for the supermarkets, which keeps costs down and protects its relationship with retailers. It can also use the inelastic result to argue that the sugar-free range could be priced slightly higher, since IB's brand seems to have loyal buyers.

Overall, the PED figure gives IB evidence for pricing and production plans, as long as it remembers that PED can change over time.`,
    },
    {
      id: "as-business-3-5", part: "3.3", paper: "P2", cmd: "Evaluate", marks: 12,
      stem: "Island Brew Ltd (IB) in Port Louis makes bottled iced tea sold in supermarkets and school canteens. Last month IB raised its price from Rs 50 to Rs 55 per bottle. Weekly sales fell from 4,000 to 3,800 bottles. IB's marketing manager, Anjali, now plans to launch a sugar-free range aimed at health-conscious adults, after the government's campaign against sugary drinks.",
      q: "Evaluate the importance of an integrated marketing mix to the success of IB's sugar-free range.",
      scheme: [
        "Knowledge (max 2): the marketing mix (4Ps); meaning of an integrated (coordinated) mix that suits the target market.",
        "Application (max 2): health-conscious adults, sugar-free, government campaign, current channels (school canteens, supermarkets), price of Rs 55.",
        "Analysis (max 4): how each element must fit the others and the target market; consequences of a mismatch.",
        "Evaluation (max 4): judgement on importance relative to other factors (product quality, market research, competition, finance); depends on factors.",
      ],
      model: `Knowledge: the marketing mix is the set of decisions on product, price, promotion and place. An integrated mix means all four work together and send the same message to the same target market.

Why it matters. Understanding: customers judge a product by every element together, so one wrong P can spoil the others. Application: the sugar-free range targets health-conscious adults. The product needs healthy, clean packaging; promotion could use fitness influencers and link to the government's anti-sugar campaign; place should be gyms, offices and supermarket health aisles rather than school canteens, which reach children. Price could be a little above Rs 55 to signal quality, since IB's buyers are price inelastic. Analysis: if, for example, IB promoted the drink as premium and healthy but sold it next to sugary sodas in canteens at a discount, adults would get mixed signals and children would not be the buyers, so sales would be weak and the launch money wasted.

Other factors. Understanding: a well-integrated mix cannot save a product that tastes poor or that nobody wants. Application: sugar-free drinks often taste different, and big international brands already sell sugar-free versions. Analysis: market research and taste testing may matter more at first, because the product itself must be right before the mix can work.

Evaluation: overall an integrated mix is very important because the range's whole USP is 'healthy', and every P must support that message to reach adults rather than the children IB currently sells to. However, it depends on the product being good and on IB having enough budget to promote against bigger rivals. The mix is necessary but not sufficient: it is the most important factor IB controls once research confirms the product is wanted.`,
    },
  ],
  games: [
    { name: "Elastic Band Market", idea: "Students run a drinks stall and set prices round by round against hidden demand curves with different elasticities, then work out PED from their own results.", how: "Each product card hides a PED value. Teams set a price, the game reveals units sold and revenue. After three rounds they calculate PED from two of their rounds and say whether they should have raised or cut price; the team with the highest revenue and a correct PED reading wins.", teaches: "3.1" },
    { name: "Mix Mismatch", idea: "A card-matching game where each target market needs a matching product, price, promotion and place, and some decks contain a deliberate saboteur card.", how: "Groups receive a target market (e.g. tourists in Grand Baie, students, health-conscious adults) and draw 4P cards. They build a mix, then swap with another group to spot the one P that does not fit and explain why it would hurt sales.", teaches: "3.3, 3.1" },
  ],
};

asChapters["4"] = {
  gaps: "The notes miss the difference between efficiency and effectiveness, the meaning of the transformation process and value added in services, the reorder quantity on an inventory chart, and the difference between outsourcing and subcontracting spare capacity.",
  quick: `### Must-know definitions
- **Efficiency**: producing output at the lowest possible cost per unit, using as few resources as possible. **Effectiveness**: meeting the objective (the right output for the customer). A firm can be efficient but not effective.
- **Transformation process**: inputs (land, labour, capital, enterprise) are turned into outputs of greater value. Services transform too, e.g. a hotel turns staff time and rooms into a stay.
- **Buffer inventory**: the minimum stock held to cover late deliveries or sudden demand.
- **Lead time**: the time between placing an order and receiving it.
- **Reorder quantity**: the amount ordered each time, normally maximum level minus buffer level.
- **Outsourcing**: using another business to carry out a function the firm used to do itself.

### Common mistakes
- Saying 100% capacity utilisation is ideal. It leaves no time for maintenance, no room for new orders and can overwork staff.
- Confusing productivity (output per input) with production (total output).
- Assuming JIT suits every business. It needs reliable, nearby suppliers and steady demand, which island firms relying on shipping often lack.

### Exam technique
- Calculations: write the formula, substitute, give units (%, units, planks).
- Capacity answers: say whether utilisation is high or low, then the effect on unit fixed costs.
- Outsourcing evaluation: weigh cost and expertise against control, quality and reputation, and say which matters more for this firm.`,
  questions: [
    {
      id: "as-business-4-1", part: "4.2", paper: "P1", cmd: "Explain", marks: 3, stem: null,
      q: "Explain one disadvantage of just-in-time (JIT) inventory management for a manufacturer on an island that imports most of its raw materials.",
      scheme: [
        "1 mark: knowledge of JIT (materials arrive only when needed, little or no buffer inventory).",
        "1 mark: a disadvantage, e.g. risk of running out if deliveries are delayed; higher ordering/transport costs; loss of bulk discounts.",
        "1 mark: application/development to an island importer, e.g. long shipping lead times, weather or port delays stop production.",
      ],
      model: `JIT means a business holds little or no buffer stock and orders materials so that they arrive just as they are needed. For an island manufacturer the disadvantage is the risk of production stopping. Raw materials come by ship, so the lead time is long and a storm or port delay can hold up a delivery for days. With no buffer inventory, the factory would have nothing to work with, workers would be paid to stand idle and customer orders would be late, which means lost sales and damaged reputation.`,
    },
    {
      id: "as-business-4-2", part: "4.3", paper: "P2", cmd: "Calculate", marks: 2,
      stem: "Moka Furniture Ltd (MF) makes wooden dining chairs using batch production. Its factory can make a maximum of 2,500 chairs a month, but last month it made 1,750. MF uses 50 planks of wood a day. The supplier's lead time is 6 days, MF keeps a buffer inventory of 200 planks and its maximum inventory level is 1,000 planks. MF also makes its own seat cushions. A company in Phoenix has offered to make the cushions for MF at a lower cost per cushion.",
      q: "Calculate MF's capacity utilisation last month.",
      scheme: [
        "1 mark: 1,750 ÷ 2,500 × 100.",
        "1 mark: 70%.",
      ],
      model: `Capacity utilisation = actual output ÷ maximum possible output × 100
= 1,750 ÷ 2,500 × 100
= 70%`,
    },
    {
      id: "as-business-4-3", part: "4.2", paper: "P2", cmd: "Calculate", marks: 2,
      stem: "Moka Furniture Ltd (MF) makes wooden dining chairs using batch production. Its factory can make a maximum of 2,500 chairs a month, but last month it made 1,750. MF uses 50 planks of wood a day. The supplier's lead time is 6 days, MF keeps a buffer inventory of 200 planks and its maximum inventory level is 1,000 planks. MF also makes its own seat cushions. A company in Phoenix has offered to make the cushions for MF at a lower cost per cushion.",
      q: "Calculate MF's reorder level for planks.",
      scheme: [
        "1 mark: reorder level = buffer + (lead time × daily usage) = 200 + (6 × 50).",
        "1 mark: 500 planks.",
      ],
      model: `Reorder level = buffer inventory + (lead time × usage per day)
= 200 + (6 × 50)
= 200 + 300
= 500 planks`,
    },
    {
      id: "as-business-4-4", part: "4.3", paper: "P2", cmd: "Evaluate", marks: 12,
      stem: "Moka Furniture Ltd (MF) makes wooden dining chairs using batch production. Its factory can make a maximum of 2,500 chairs a month, but last month it made 1,750. MF uses 50 planks of wood a day. The supplier's lead time is 6 days, MF keeps a buffer inventory of 200 planks and its maximum inventory level is 1,000 planks. MF also makes its own seat cushions. A company in Phoenix has offered to make the cushions for MF at a lower cost per cushion.",
      q: "Evaluate whether MF should outsource the production of its seat cushions.",
      scheme: [
        "Knowledge (max 2): meaning of outsourcing; benefits (lower cost, specialist skills, flexibility, frees capacity) and drawbacks (loss of control, quality risk, dependence, job losses, reliability).",
        "Application (max 2): lower cost per cushion, 70% capacity utilisation, supplier in Phoenix nearby, batch production of chairs.",
        "Analysis (max 4): developed arguments for and against.",
        "Evaluation (max 4): justified decision; recognises that low utilisation (70%) makes outsourcing less attractive because it would leave even more spare capacity; depends on quality checks and contract terms.",
      ],
      model: `Knowledge: outsourcing means paying another business to do work that MF currently does itself, here making seat cushions.

For outsourcing. Understanding: a specialist cushion maker produces in larger volumes and has the right machines, so its cost per cushion is lower. Application: the Phoenix company has offered a lower cost per cushion and is close to MF in Moka, so deliveries should be quick. Analysis: each chair would cost less to make, so MF could either cut prices to win orders or keep prices and earn a higher profit margin. MF's managers could also focus on what it does best, making the wooden frames.

Against outsourcing. Understanding: outsourcing means less control over quality and delivery, and the firm depends on its supplier. Application: MF's factory is already only at 70% capacity utilisation. Analysis: if cushion production moves out, the factory space and the workers who made cushions become idle, so MF's fixed costs are spread over even less output and the unit cost of each chair could rise, cancelling some of the saving. If the cushions are poor, customers will blame MF, not the supplier, and returns would hurt its reputation. Workers who lose cushion jobs may also lower morale for the rest.

Evaluation: overall the decision depends on how big the saving is compared with the cost of the spare capacity it creates. Because MF is already under-using its factory, the stronger option may be to keep making cushions and instead raise utilisation by finding more chair orders. However, if MF can redeploy the cushion workers to chair making to meet rising demand, outsourcing becomes sensible. MF should only outsource with a trial order, a contract that sets quality standards and delivery dates, and a plan for using the freed capacity.`,
    },
    {
      id: "as-business-4-5", part: "4.1", paper: "P1", cmd: "Evaluate", marks: 20, stem: null,
      q: "Evaluate whether increasing labour productivity is the most effective way for a manufacturing business to become more competitive.",
      scheme: [
        "Knowledge (max 3): labour productivity = output ÷ workers; competitiveness; ways to raise productivity (training, technology, motivation, better methods).",
        "Application (max 3): use of examples or business contexts (e.g. labour-intensive clothing factory vs automated bottling plant).",
        "Analysis (max 6): how higher productivity lowers unit labour costs and allows lower prices or higher margins; other routes to competitiveness (quality, product differentiation, branding, capital productivity, lean production, marketing).",
        "Evaluation (max 8): judgement on 'most effective'; depends on labour-intensity, market (price vs quality competition), cost of raising productivity, risk to quality or morale.",
      ],
      model: `Introduction (knowledge): labour productivity is output per worker over a period, for example 40 shirts per worker per day. A business is competitive when it can win customers from rivals, either by offering a lower price or a better product.

Why productivity matters. Understanding: if each worker makes more in the same time, the labour cost of each unit falls (wages are spread over more output). Application: a clothing factory in a country with rising wages competes with factories abroad where wages are lower. Analysis: by training workers or improving the layout of the production line so each worker produces more, the factory lowers its unit cost, so it can cut prices or keep prices and raise profit margins, which it can reinvest. For a labour-intensive firm where wages are the biggest cost, this is a powerful route.

Limits and alternatives. Understanding: competitiveness is not only about cost. Application: a firm making luxury watches competes on quality and brand, not on low price. Analysis: pushing workers to produce more could lower quality and raise defects, which would damage the brand. For capital-intensive businesses, such as an automated drinks bottling plant, labour costs are a small share of total costs, so labour productivity changes little; capital productivity, reliable machines and lean production matter more. Raising productivity through new technology also costs money and may lead to redundancies that hurt morale. Other routes, such as product differentiation, better design or stronger marketing, can make customers willing to pay more, which may be more effective than cutting costs.

Evaluation and judgement: increasing labour productivity is most effective for labour-intensive firms that compete on price in mass markets. It is less important where firms are capital-intensive or compete on quality and brand. It also depends on how productivity is raised: training and better motivation can lift output and quality together, while simply pushing staff harder can backfire. So productivity is one important tool, but the most effective route depends on what the firm's customers value; a business should first decide whether it competes on price or on differentiation, then choose the operations changes that support that.`,
    },
  ],
  games: [
    { name: "Stockout Island", idea: "Students manage a factory's plank store on an island where shipping delays are random, plotting their own inventory control chart as they play.", how: "Each day tile uses up planks; students decide when to order and how much, knowing the lead time. Storm cards delay ships. They score for days without a stockout minus holding costs for excess stock, then compare their chart with the ideal reorder level.", teaches: "4.2" },
    { name: "Make or Pay", idea: "A decision race where teams run a small furniture firm and choose which jobs to keep in-house and which to outsource while watching a capacity gauge.", how: "Job cards (cushions, delivery, IT, varnishing) show in-house cost, outsource cost and a quality risk. Teams decide, then the capacity gauge updates and random quality-failure cards hit outsourced jobs. The winner has the best mix of low cost, high utilisation and reputation.", teaches: "4.3, 4.1" },
  ],
};

asChapters["5"] = {
  gaps: "The notes miss the definitions of liquidity and cash flow, the difference between revenue and cash inflow (credit sales), how to find profit from contribution, and the warning that a sole trader or partnership cannot issue shares.",
  quick: `### Must-know definitions
- **Cash flow**: the movement of money into and out of a business over a period. **Liquidity**: the ability to pay short-term debts when they are due.
- **Revenue** is earned when a sale is made; a **cash inflow** happens only when the customer pays. Credit sales are revenue now but cash later.
- **Contribution** = revenue - total variable costs. **Profit** = total contribution - fixed costs.
- **Margin of safety**: the amount by which actual (or planned) output exceeds break-even output.
- **Variance**: the difference between a budgeted and an actual figure. **Favourable** if it raises profit, **adverse** if it lowers profit.
- **Zero-based budgeting**: each budget starts at zero and every item of spending must be justified.

### Common mistakes
- Saying a sole trader or partnership can sell shares. Only companies can.
- Calling an overdraft long-term finance. It is short-term and can be withdrawn by the bank.
- Treating profit and cash as the same: a business can be profitable and still run out of cash.
- Writing break-even as a money figure when the question asks for units, or forgetting units altogether.

### Exam technique
- Cash flow tables: opening balance + net cash flow = closing balance; this month's closing is next month's opening.
- Break-even: contribution per unit first, then fixed costs ÷ contribution per unit. Round up to whole units if needed.
- Sources of finance: match the term of finance to the use, then check the legal structure, cost and control.`,
  questions: [
    {
      id: "as-business-5-1", part: "5.1", paper: "P1", cmd: "Define", marks: 2, stem: null,
      q: "Define the term 'working capital'.",
      scheme: [
        "2 marks: current assets minus current liabilities; the finance available for day-to-day running of the business.",
        "1 mark: partial, e.g. 'money for day-to-day spending' only.",
      ],
      model: `Working capital is current assets minus current liabilities. It is the money available to pay for the day-to-day running of the business, such as buying inventory and paying short-term debts.`,
    },
    {
      id: "as-business-5-2", part: "5.5", paper: "P1", cmd: "Explain", marks: 3, stem: null,
      q: "Explain one benefit to a business of using zero-based budgeting.",
      scheme: [
        "1 mark: knowledge of zero-based budgeting (every budget starts at zero; spending must be justified).",
        "1 mark: a benefit, e.g. removes wasteful spending, resources go to where they are most needed, managers review their spending.",
        "1 mark: developed explanation of the effect on the business.",
      ],
      model: `Zero-based budgeting means every department's budget starts at zero each year, and managers must justify every item they want to spend money on. The benefit is that it cuts wasteful spending. With an incremental budget, a department gets last year's amount plus a bit more even if some spending is no longer needed. Under zero-based budgeting that spending has to be explained, so money that is not needed is removed and can be moved to areas that help the business more, which lowers costs and can raise profit.`,
    },
    {
      id: "as-business-5-3", part: "5.4", paper: "P2", cmd: "Calculate", marks: 4,
      stem: "Nadia runs Coco Bakes, a sole trader business in Flacq making celebration cakes. She sells each cake for Rs 120. The variable cost per cake is Rs 70 and her fixed costs are Rs 30,000 per month. She sells 900 cakes a month. All sales are for cash and all costs are paid in the month they occur. Her opening cash balance for March is Rs 20,000, and in March she must also repay Rs 25,000 of a bank loan. Nadia wants to buy a new industrial oven costing Rs 400,000 to supply hotels on the east coast.",
      q: "Calculate (i) Coco Bakes' break-even output per month and (ii) its margin of safety.",
      scheme: [
        "1 mark: contribution per cake = Rs 120 - Rs 70 = Rs 50.",
        "1 mark: break-even = Rs 30,000 ÷ Rs 50.",
        "1 mark: 600 cakes.",
        "1 mark: margin of safety = 900 - 600 = 300 cakes (own figure rule applies).",
      ],
      model: `(i) Contribution per cake = price - variable cost per cake = Rs 120 - Rs 70 = Rs 50
Break-even output = fixed costs ÷ contribution per unit = Rs 30,000 ÷ Rs 50 = 600 cakes per month
(ii) Margin of safety = actual output - break-even output = 900 - 600 = 300 cakes`,
    },
    {
      id: "as-business-5-4", part: "5.3", paper: "P2", cmd: "Calculate", marks: 3,
      stem: "Nadia runs Coco Bakes, a sole trader business in Flacq making celebration cakes. She sells each cake for Rs 120. The variable cost per cake is Rs 70 and her fixed costs are Rs 30,000 per month. She sells 900 cakes a month. All sales are for cash and all costs are paid in the month they occur. Her opening cash balance for March is Rs 20,000, and in March she must also repay Rs 25,000 of a bank loan. Nadia wants to buy a new industrial oven costing Rs 400,000 to supply hotels on the east coast.",
      q: "Calculate Coco Bakes' forecast closing cash balance for March.",
      scheme: [
        "1 mark: cash inflow = 900 × Rs 120 = Rs 108,000.",
        "1 mark: cash outflows = Rs 63,000 + Rs 30,000 + Rs 25,000 = Rs 118,000 (net cash flow = -Rs 10,000).",
        "1 mark: closing balance = Rs 20,000 - Rs 10,000 = Rs 10,000.",
      ],
      model: `Cash inflow = 900 × Rs 120 = Rs 108,000
Cash outflows = variable costs (900 × Rs 70 = Rs 63,000) + fixed costs Rs 30,000 + loan repayment Rs 25,000 = Rs 118,000
Net cash flow = Rs 108,000 - Rs 118,000 = -Rs 10,000
Closing balance = opening balance + net cash flow = Rs 20,000 + (-Rs 10,000) = Rs 10,000`,
    },
    {
      id: "as-business-5-5", part: "5.2", paper: "P2", cmd: "Evaluate", marks: 12,
      stem: "Nadia runs Coco Bakes, a sole trader business in Flacq making celebration cakes. She sells each cake for Rs 120. The variable cost per cake is Rs 70 and her fixed costs are Rs 30,000 per month. She sells 900 cakes a month. All sales are for cash and all costs are paid in the month they occur. Her opening cash balance for March is Rs 20,000, and in March she must also repay Rs 25,000 of a bank loan. Nadia wants to buy a new industrial oven costing Rs 400,000 to supply hotels on the east coast.",
      q: "Evaluate the most suitable source of finance for Nadia to buy the new oven.",
      scheme: [
        "Knowledge (max 2): relevant sources (bank loan, leasing, hire purchase, retained profit, microfinance, personal savings, taking a partner); note shares not available to a sole trader.",
        "Application (max 2): Rs 400,000 cost, monthly profit of Rs 15,000 (300 × Rs 50), closing cash only Rs 10,000, existing loan repayments, sole trader, hotel contracts.",
        "Analysis (max 4): developed advantages and disadvantages of at least two sources in Nadia's situation.",
        "Evaluation (max 4): justified recommendation of one source, with conditions.",
      ],
      model: `Knowledge: a source of finance is where a business gets money from. As a sole trader Nadia cannot issue shares, so her realistic options are retained profit, a bank loan, or leasing/hire purchase.

Retained profit. Application: Nadia's monthly profit is 300 cakes above break-even × Rs 50 = Rs 15,000. Analysis: using her own profit has no interest, but at Rs 15,000 a month it would take over two years to save Rs 400,000, and her March closing cash is only Rs 10,000, so she cannot pay now without risking her liquidity. She would miss the hotel opportunity.

Bank loan. Understanding: a loan gives the full amount now, repaid with interest over several years. Application: Nadia is already repaying a loan (Rs 25,000 in March), and her cash balance is falling. Analysis: a second loan adds more monthly repayments; if a hotel contract is delayed, she may struggle to pay both, and as a sole trader she has unlimited liability, so her house could be at risk.

Leasing or hire purchase. Understanding: the oven is paid for in instalments, and with leasing the supplier often provides maintenance. Analysis: there is no large payment up front, so her cash stays positive, and the oven starts earning money from the hotels while it is being paid for. The total cost is higher than buying outright, and with leasing she never owns the oven.

Evaluation: overall hire purchase or leasing is most suitable, because Nadia's main problem is liquidity, not profitability: she makes a profit but holds only Rs 10,000 of cash and already has loan repayments. Spreading the cost matches payments to the extra income the oven earns. However, it depends on securing the hotel contracts first; she should only commit once at least one hotel has signed, otherwise the extra monthly payment could cause a cash flow crisis.`,
    },
  ],
  games: [
    { name: "Break-even Bakery", idea: "Students set prices and output for a cake shop on a live chart that draws revenue and cost lines as they play.", how: "Each round gives fixed and variable costs and a demand card. Students choose a price and output; the chart redraws, showing break-even and margin of safety. Bonus points for predicting the break-even output before the chart reveals it.", teaches: "5.4" },
    { name: "Cash Crunch Calendar", idea: "A month-by-month cash flow board game where events hit inflows and outflows and students must stay above zero.", how: "Students fill a six-month cash flow table. Event cards (customer pays late, oven breaks, wedding season boom) change figures. If a closing balance goes negative they must pick a short-term fix (overdraft, delay suppliers, debt factoring) and pay its cost. Lowest total cost of fixes wins.", teaches: "5.3, 5.2, 5.1" },
  ],
};

aChapters["6"] = {
  gaps: "The notes list the tools but miss the difference between strategy and tactics, how to calculate the effect of an exchange rate change, the expected value method for decision trees, and the limits of each strategic tool.",
  quick: `### Must-know definitions
- **Strategy**: a long-term plan to achieve the corporate objectives, decided by senior managers. **Tactic**: a short-term action to carry out part of a strategy.
- **Exchange rate depreciation**: a fall in the value of a currency against others. For an exporter paid in foreign currency, each sale is worth more in local currency; imported inputs cost more.
- **Expected value (EV)** = sum of (probability × financial outcome) for each outcome. **Net gain** = EV - cost of the option.
- **Core competence**: an important strength that is hard for rivals to copy and gives access to many markets.
- **Contingency planning**: preparing for unlikely but damaging events before they happen.

### Common mistakes
- Using SWOT or PESTLE as a list. Examiners reward the one or two factors that matter most for this business, and why.
- Saying a weaker currency is always bad. It helps exporters' competitiveness and hurts firms that rely on imports.
- Treating decision tree results as certain. Probabilities and outcomes are estimates, and the method ignores qualitative factors and risk attitude.
- Confusing Ansoff (product/market choice) with Porter's generic strategies (how to compete).

### Exam technique
- Exchange rate maths: convert using the old and new rate, then give the change and the % change.
- Decision trees: work right to left, circle = chance node, square = decision; show EV for each option, subtract the cost, then choose.
- Paper 4: analyse the case with a tool, then make a clear, justified, conditional recommendation.`,
  questions: [
    {
      id: "a-business-6-1", part: "6.1", paper: "P3", cmd: "Calculate", marks: 3,
      stem: "Tropical Fruits Ltd (TF) is a Mauritian company that cans pineapple and exports most of it to supermarkets in Europe. TF sells each can for €1.20. Over the last year the rupee depreciated from Rs 50 = €1 to Rs 54 = €1. Interest rates in Mauritius have also risen, and TF has a large variable-rate bank loan. The directors are considering two strategies: Option A, launching bottled fruit juice for Mauritian supermarkets and hotels; Option B, expanding canned pineapple exports to new European customers.",
      q: "Calculate the change in TF's rupee revenue per can caused by the change in the exchange rate.",
      scheme: [
        "1 mark: old rupee revenue = €1.20 × 50 = Rs 60.",
        "1 mark: new rupee revenue = €1.20 × 54 = Rs 64.80.",
        "1 mark: increase of Rs 4.80 per can (accept 8% increase).",
      ],
      model: `Old revenue per can = €1.20 × Rs 50 = Rs 60.00
New revenue per can = €1.20 × Rs 54 = Rs 64.80
Change = Rs 64.80 - Rs 60.00 = +Rs 4.80 per can (an 8% increase: 4.80 ÷ 60 × 100)`,
    },
    {
      id: "a-business-6-2", part: "6.1", paper: "P3", cmd: "Explain", marks: 3,
      stem: "Tropical Fruits Ltd (TF) is a Mauritian company that cans pineapple and exports most of it to supermarkets in Europe. TF sells each can for €1.20. Over the last year the rupee depreciated from Rs 50 = €1 to Rs 54 = €1. Interest rates in Mauritius have also risen, and TF has a large variable-rate bank loan. The directors are considering two strategies: Option A, launching bottled fruit juice for Mauritian supermarkets and hotels; Option B, expanding canned pineapple exports to new European customers.",
      q: "Explain how the rise in Mauritian interest rates could affect TF's profit.",
      scheme: [
        "1 mark: knowledge, e.g. higher interest rates increase the cost of borrowing.",
        "1 mark: application, TF's large variable-rate loan means its interest payments rise.",
        "1 mark: analysis, higher interest costs reduce profit (profit before tax/profit for the year), or lower local consumer spending reduces demand for Option A.",
      ],
      model: `A rise in interest rates makes borrowing more expensive. TF has a large variable-rate bank loan, so its interest payments go up straight away. Interest is an expense, so the higher payments reduce TF's profit for the year, and less money is left to reinvest in either new strategy.`,
    },
    {
      id: "a-business-6-3", part: "6.2", paper: "P3", cmd: "Calculate", marks: 5,
      stem: "Tropical Fruits Ltd (TF) is a Mauritian company that cans pineapple and exports most of it to supermarkets in Europe. The directors have drawn a decision tree. Option A (fruit juice) costs Rs 15m: there is a 0.6 probability of high demand giving returns of Rs 40m and a 0.4 probability of low demand giving returns of Rs 10m. Option B (more exports) costs Rs 5m: there is a 0.7 probability of success giving returns of Rs 20m and a 0.3 probability of failure giving returns of Rs 8m.",
      q: "Calculate the expected net gain of each option and state which option TF should choose on financial grounds.",
      scheme: [
        "1 mark: EV of A = (0.6 × 40) + (0.4 × 10) = Rs 28m.",
        "1 mark: net gain A = 28 - 15 = Rs 13m.",
        "1 mark: EV of B = (0.7 × 20) + (0.3 × 8) = Rs 16.4m.",
        "1 mark: net gain B = 16.4 - 5 = Rs 11.4m.",
        "1 mark: choose Option A (higher expected net gain), own figure rule.",
      ],
      model: `Option A: EV = (0.6 × Rs 40m) + (0.4 × Rs 10m) = Rs 24m + Rs 4m = Rs 28m
Net gain A = Rs 28m - Rs 15m = Rs 13m
Option B: EV = (0.7 × Rs 20m) + (0.3 × Rs 8m) = Rs 14m + Rs 2.4m = Rs 16.4m
Net gain B = Rs 16.4m - Rs 5m = Rs 11.4m
On financial grounds TF should choose Option A, because its expected net gain is Rs 1.6m higher.`,
    },
    {
      id: "a-business-6-4", part: "6.2", paper: "P3", cmd: "Evaluate", marks: 12,
      stem: "Tropical Fruits Ltd (TF) is a Mauritian company that cans pineapple and exports most of it to supermarkets in Europe. Option A (bottled fruit juice for Mauritian supermarkets and hotels) costs Rs 15m and has an expected net gain of Rs 13m. Option B (more canned exports to new European customers) costs Rs 5m and has an expected net gain of Rs 11.4m. The rupee has recently depreciated and interest rates have risen. TF has no experience of selling to Mauritian consumers.",
      q: "Using Ansoff's matrix and the decision tree results, evaluate which option TF should choose.",
      scheme: [
        "Knowledge (max 2): Ansoff's matrix (market penetration, market development, product development, diversification) and risk; decision tree limitations.",
        "Application (max 2): A = new product in a new market (diversification, related); B = existing product in new markets (market development); expected net gains Rs 13m vs Rs 11.4m; costs Rs 15m vs Rs 5m; depreciation helps exports; higher interest rates.",
        "Analysis (max 4): risk and return of each option; effect of the external environment.",
        "Evaluation (max 4): justified choice; recognises that the small difference in EV may not justify triple the cost and higher risk; depends on reliability of probabilities.",
      ],
      model: `Knowledge: Ansoff's matrix shows growth strategies by whether the product and the market are new or existing; risk rises as a firm moves away from what it knows. A decision tree gives an expected value for each option, based on estimated probabilities.

Option A. Application: juice is a new product and Mauritian shoppers and hotels are a new market for TF, so this is diversification, although related, since it uses the same fruit and processing skills. Analysis: diversification is the riskiest Ansoff strategy because TF has no experience of local branding, distribution or competing with established juice brands. Its expected net gain is the higher one (Rs 13m), but it costs Rs 15m, so if demand is low TF loses Rs 5m (Rs 10m return minus Rs 15m cost), and with higher interest rates any borrowing for it is now dearer.

Option B. Application: canned pineapple in new European customers is market development. Analysis: TF already knows the product, the quality standards and the export process, so risk is lower. The depreciated rupee makes each can worth Rs 64.80 instead of Rs 60, so exports are now more profitable or can be priced more competitively. Even the bad outcome (Rs 8m) is above the Rs 5m cost, so it never loses money in the tree.

Evaluation: the decision tree favours A by only Rs 1.6m, which is small compared with A's triple cost and much higher downside. The probabilities are estimates made by the directors themselves, and diversification estimates are the least reliable because TF lacks local market data. Overall TF should choose Option B now: it suits current conditions (weak rupee), needs less borrowing at high interest rates and builds on TF's core competence. However, if exchange rates move back or European demand falls, Option A is a useful way to spread risk later, ideally after test marketing juice with a few hotels.`,
    },
    {
      id: "a-business-6-5", part: "6.2", paper: "P4", cmd: "Evaluate", marks: 20,
      stem: "Tropical Fruits Ltd (TF) is a Mauritian company that cans pineapple and exports most of it to supermarkets in Europe. Its strengths include long-standing supplier links with pineapple growers and a reputation for quality. It relies on a small number of large European customers. Recent external changes include a weaker rupee, higher interest rates, rising shipping costs and growing consumer interest in low-sugar foods.",
      q: "Evaluate the usefulness of SWOT analysis and PESTLE analysis in helping TF to develop a successful long-term strategy.",
      scheme: [
        "Knowledge (max 3): SWOT (internal strengths/weaknesses, external opportunities/threats) and PESTLE (political, economic, social, technological, legal, environmental).",
        "Application (max 3): use of TF's strengths (grower links, quality), weakness (reliance on few customers), and external factors (rupee, interest rates, shipping costs, low-sugar trend).",
        "Analysis (max 6): how each tool helps TF identify and prioritise issues and link them to strategic choice; limitations (snapshot in time, subjective, no ranking or decision, quickly outdated).",
        "Evaluation (max 8): judgement on usefulness; tools are a starting point that must be combined with other tools (Ansoff, decision trees, investment appraisal) and good implementation; depends on quality of data and how often updated.",
      ],
      model: `Introduction (knowledge): SWOT analysis lists a business's internal strengths and weaknesses and its external opportunities and threats. PESTLE analysis examines the external environment under political, economic, social, technological, legal and environmental headings. Both are strategic analysis tools used before strategic choice.

Usefulness of PESTLE. Understanding: PESTLE makes managers look outside the business so they spot changes early. Application: for TF, the economic factors are clear: the weaker rupee raises export revenue per can, while higher interest rates and shipping costs raise costs. The social trend towards low-sugar food could threaten canned fruit in syrup. Analysis: by spotting the low-sugar trend, TF could plan products such as fruit in juice or no-added-sugar ranges before customers switch, protecting long-term sales.

Usefulness of SWOT. Understanding: SWOT brings internal and external factors together so managers can match strengths to opportunities. Application: TF's strength in grower relationships and quality could be matched to the opportunity of new European customers made easier by the weak rupee, while reducing its weakness of relying on a few large buyers. Analysis: this points TF to a clear strategic direction, market development, that uses what it is good at and lowers its dependence risk.

Limitations. Understanding: both tools are a snapshot and depend on the judgement of whoever writes them. Analysis: exchange rates and shipping costs change quickly, so a PESTLE written today may be wrong in six months. Neither tool ranks factors or tells TF what to do: SWOT might list 'reliance on few customers' without showing how serious it is. Managers may also be biased, overstating strengths.

Evaluation and judgement: SWOT and PESTLE are very useful starting points for TF because its success depends heavily on external factors it cannot control, and the tools force managers to face them. However, on their own they do not create a strategy. Their usefulness depends on reliable data, regular updating and being followed by tools that support decisions, such as Ansoff's matrix, decision trees or investment appraisal, and then by good implementation. For TF, the most useful output is the link between its quality reputation and the weak rupee, which supports expanding exports to more customers; but the plan must be reviewed often because the external factors behind it are unstable.`,
    },
  ],
  games: [
    { name: "Currency Tide", idea: "Students trade as a Mauritian exporter and importer while the rupee rises and falls each round, watching their profit swing.", how: "Each team holds contracts priced in euros or dollars and costs in rupees (or the reverse for importers). An exchange-rate dial is spun each round; teams convert and record profit, then choose whether to fix prices or change suppliers. Debrief: who gained from depreciation, who lost, and why.", teaches: "6.1" },
    { name: "Branching Boardroom", idea: "A build-your-own decision tree game where teams draw branches on a giant floor grid and earn or lose money as chance cards are flipped.", how: "Teams get two strategy options with costs, probabilities and payoffs. They calculate EVs and choose. Then the class flips chance cards to see the real outcome, showing that EV is an average, not a promise. Teams then add one qualitative factor that could change their choice.", teaches: "6.2" },
  ],
};

aChapters["7"] = {
  gaps: "The notes miss exam definitions of delegation, authority and accountability, the link between span of control and number of levels, the absenteeism formula, and the main barriers to change such as resistance and the cost of retraining.",
  quick: `### Must-know definitions
- **Span of control**: the number of subordinates directly managed by one manager. Wider spans mean fewer levels (a flatter structure) for the same number of staff.
- **Delegation**: passing authority to a subordinate to carry out a task. Authority can be delegated; final **accountability** stays with the manager.
- **Delayering**: removing one or more levels of hierarchy from an organisational structure.
- **Absenteeism rate** = number of days absent ÷ total possible working days × 100.
- **Hard HRM**: treats workers as a resource to be used efficiently (cost focus). **Soft HRM**: treats workers as valuable assets to be developed (commitment focus).
- **Emotional intelligence**: the ability to recognise and manage your own emotions and those of others.

### Common mistakes
- Saying a flat structure is always better. Wide spans can overload managers and reduce supervision of inexperienced staff.
- Mixing delegation with consultation. Consultation asks for views; delegation hands over authority.
- Writing "communication will improve" with no mechanism. Say why: fewer layers, so less distortion and faster feedback.
- Treating hard and soft HRM as good vs bad. Many firms use both for different groups of workers.

### Exam technique
- Structure questions: link the change to costs, communication speed, motivation and control, and to this firm's size and strategy.
- HR measures: calculate, compare with a benchmark or previous year, then suggest causes.
- Leadership essays: use one theory properly (Tannenbaum-Schmidt, Goleman, contingency) rather than listing many.`,
  questions: [
    {
      id: "a-business-7-1", part: "7.4", paper: "P3", cmd: "Calculate", marks: 2,
      stem: "Ocean View Resorts plc (OVR) owns four hotels in Mauritius and employs 240 staff. Its structure has seven levels of hierarchy, and most managers have a span of control of three. Guests' complaints often take days to reach someone who can act. The new CEO, Mrs Lam, plans to delayer to four levels. Last year staff could have worked a total of 60,000 days, but 1,320 days were lost to absence. The trade union representing housekeeping staff is worried about job losses and heavier workloads.",
      q: "Calculate OVR's absenteeism rate last year.",
      scheme: [
        "1 mark: 1,320 ÷ 60,000 × 100.",
        "1 mark: 2.2%.",
      ],
      model: `Absenteeism rate = days absent ÷ total possible working days × 100
= 1,320 ÷ 60,000 × 100
= 2.2%`,
    },
    {
      id: "a-business-7-2", part: "7.2", paper: "P3", cmd: "Explain", marks: 3,
      stem: "Ocean View Resorts plc (OVR) owns four hotels in Mauritius and employs 240 staff. Its structure has seven levels of hierarchy, and most managers have a span of control of three. Guests' complaints often take days to reach someone who can act. The new CEO, Mrs Lam, plans to delayer to four levels.",
      q: "Explain one way OVR's current structure acts as a barrier to effective communication.",
      scheme: [
        "1 mark: knowledge, e.g. many levels / long chain of command / narrow spans.",
        "1 mark: application, seven levels, complaints take days to reach someone who can act.",
        "1 mark: analysis, messages pass through many people so they are slow and may be distorted; guests' problems not solved quickly.",
      ],
      model: `OVR has seven levels of hierarchy, which makes the chain of command long. A guest's complaint must pass up through several managers before it reaches someone with authority to act, so it takes days. At each level the message can be delayed or changed, which means problems are not fixed quickly and guests leave unhappy.`,
    },
    {
      id: "a-business-7-3", part: "7.1", paper: "P3", cmd: "Analyse", marks: 8,
      stem: "Ocean View Resorts plc (OVR) owns four hotels in Mauritius and employs 240 staff. Its structure has seven levels of hierarchy, and most managers have a span of control of three. Guests' complaints often take days to reach someone who can act. The new CEO, Mrs Lam, plans to delayer to four levels. The trade union representing housekeeping staff is worried about job losses and heavier workloads.",
      q: "Analyse two benefits to OVR of delayering its organisational structure.",
      scheme: [
        "Knowledge (max 2): meaning of delayering; benefits such as lower salary costs, faster communication, wider spans, more delegation and empowerment.",
        "Application (max 2): seven to four levels, span of control of three, slow complaint handling, 240 staff, four hotels.",
        "Analysis (max 4): developed chains, e.g. fewer managers so lower costs and higher profit; faster decisions so better guest experience and reviews.",
        "One benefit only: max 6.",
      ],
      model: `Knowledge: delayering means removing levels of hierarchy, so each remaining manager has a wider span of control.

Benefit 1, faster communication and decisions. Understanding: with fewer levels, messages pass through fewer people, so they arrive faster and are less likely to be distorted. Application: at OVR, complaints currently take days because they climb through seven levels. Cutting to four levels means a complaint reaches a manager with authority much sooner. Analysis: problems such as a broken air conditioner would be fixed the same day, so guests are more satisfied, give better reviews and are more likely to return, raising OVR's occupancy and revenue.

Benefit 2, lower costs and more empowerment. Understanding: managers are among the highest-paid staff, so removing a layer cuts the salary bill, and wider spans force managers to delegate. Application: with spans of only three, OVR has many managers for 240 staff. Analysis: removing three levels reduces fixed salary costs, which raises profit margins. Because each manager now supervises more staff, they must delegate decisions, so front-line staff such as receptionists can solve guest problems themselves; this gives them more responsibility, which Herzberg would see as a motivator.

Overall, delayering tackles OVR's two weaknesses: slow response to guests and a costly management layer.`,
    },
    {
      id: "a-business-7-4", part: "7.4", paper: "P3", cmd: "Evaluate", marks: 12,
      stem: "Ocean View Resorts plc (OVR) owns four hotels in Mauritius and employs 240 staff. Its absenteeism rate last year was 2.2%. The new CEO, Mrs Lam, plans to delayer from seven levels to four. The trade union representing housekeeping staff is worried about job losses and heavier workloads. Mrs Lam wants OVR to compete on excellent personal service rather than low prices. Some directors want to cut costs by moving housekeeping staff onto temporary contracts.",
      q: "Evaluate whether OVR should adopt a soft HRM strategy.",
      scheme: [
        "Knowledge (max 2): hard vs soft HRM; features (training, empowerment, consultation, long-term contracts vs cost control, flexible/temporary contracts).",
        "Application (max 2): strategy of excellent personal service, union concerns, delayering, temporary contracts proposal, 2.2% absenteeism.",
        "Analysis (max 4): how soft HRM supports service quality and smooth change; costs and risks; arguments for hard HRM.",
        "Evaluation (max 4): justified decision linked to OVR's corporate strategy; may recommend mainly soft with some flexibility.",
      ],
      model: `Knowledge: soft HRM treats employees as assets to be developed through training, consultation and empowerment. Hard HRM treats them as a cost to be minimised, for example with temporary contracts and tight control.

For soft HRM. Understanding: service quality depends on staff who know the hotel, care about guests and can make decisions. Application: Mrs Lam wants OVR to compete on excellent personal service, and delayering means front-line staff will need to make more decisions themselves. Analysis: training and empowering staff gives them the skills and confidence to solve guests' problems, so service improves and guests return. Consulting the union about delayering would reduce resistance and the risk of industrial action, so the change is introduced smoothly. Low absenteeism (2.2%) suggests staff are fairly committed already, which soft HRM can build on.

For hard HRM. Understanding: temporary contracts and minimal training keep costs low and flexible. Application: tourism in Mauritius is seasonal, and some directors want temporary housekeeping contracts. Analysis: OVR could match staff numbers to occupancy and cut wage costs in quiet months. However, temporary staff are less loyal and less trained, and the union's fears would be confirmed, so morale and service quality could fall, damaging the strategy Mrs Lam has chosen.

Evaluation: overall OVR should adopt a mainly soft HRM strategy because its competitive advantage is personal service, which only committed, trained staff can deliver; hard HRM conflicts with that strategy. Soft HRM costs more in training and wages, so it depends on OVR being able to charge premium prices. A sensible compromise is a core of permanent, empowered staff with a small number of seasonal workers for peak months, introduced after consulting the union.`,
    },
    {
      id: "a-business-7-5", part: "7.3", paper: "P4", cmd: "Evaluate", marks: 20,
      stem: "Ocean View Resorts plc (OVR) owns four hotels in Mauritius. The new CEO, Mrs Lam, is introducing major changes: delayering from seven levels to four, a new booking and guest-feedback system, and a strategy of competing on personal service. Many long-serving staff are anxious, and the trade union has warned that trust in senior management is low.",
      q: "Evaluate the importance of emotional intelligence to Mrs Lam's success in leading OVR through these changes.",
      scheme: [
        "Knowledge (max 3): emotional intelligence (Goleman: self-awareness, self-regulation, motivation, empathy, social skills); other leadership approaches (situational, Tannenbaum-Schmidt continuum).",
        "Application (max 3): delayering, new IT system, anxious long-serving staff, low trust, union, personal service strategy.",
        "Analysis (max 6): how EI helps manage resistance to change, build trust, communicate and motivate; other factors that matter (resources, clear plan, training, the right structure, union relations).",
        "Evaluation (max 8): judgement on how important EI is relative to other factors; depends on stage of change and workforce.",
      ],
      model: `Introduction (knowledge): emotional intelligence (EI) is the ability of a leader to understand and manage their own emotions and those of others. Goleman identifies five parts: self-awareness, self-regulation, motivation, empathy and social skills. Leading change means guiding people from the current way of working to a new one, which often creates fear and resistance.

Why EI matters for Mrs Lam. Understanding: people resist change when they feel threatened or ignored. Application: OVR's long-serving staff are anxious and the union says trust is low; delayering threatens some managers' jobs and the new system changes everyone's daily routine. Analysis: with empathy, Mrs Lam can understand that staff fear losing status or failing to use the new system. With social skills, she can explain why changes are needed, listen to concerns and involve the union early. This builds trust, so resistance falls and staff are more willing to try the new system. Since the strategy is personal service, staff who feel respected are more likely to treat guests well.

Other factors that matter. Understanding: EI cannot replace a sound plan and resources. Application: the new booking system needs proper training and testing; delayering needs a clear new structure and fair selection for remaining roles. Analysis: if training is poor or the system fails, staff frustration will rise however empathetic the leader is. Some decisions, such as which management posts go, may need firm, quick, more autocratic leadership; on the Tannenbaum-Schmidt continuum, Mrs Lam may need to move between consulting and telling depending on the issue.

Evaluation and judgement: EI is highly important for OVR because the main obstacle is human: low trust and anxiety among experienced staff, in a business whose strategy depends on staff attitudes towards guests. However, it is not sufficient on its own. Success depends on combining EI with a clear plan, enough training and resources, and the ability to be decisive. EI matters most at the start, when trust must be won; later, effective systems and results keep the change going. Overall, EI is the most important leadership quality in this case, but only alongside good change management.`,
    },
  ],
  games: [
    { name: "Chain Reaction Hotel", idea: "A message relay where a guest complaint travels down different organisational charts, showing how levels and spans change speed and accuracy.", how: "Students stand as levels in a tall chart and a flat chart. A complaint card is whispered through each. Teams time it and compare the final message with the original. Then they redesign the chart, calculate spans and levels, and test again.", teaches: "7.1, 7.2" },
    { name: "Hard or Soft Shift", idea: "Students run a hotel's HR across a season, choosing hard or soft policies for each staff group and seeing service and cost results.", how: "Each month card shows occupancy and a staff event (union meeting, training request, peak season). Teams choose contracts, training and consultation for each group. Two meters, wage costs and guest satisfaction, move; a hidden turnover penalty hits teams that use only hard policies for key service staff.", teaches: "7.4, 7.3" },
  ],
};

aChapters["8"] = {
  gaps: "The notes name moving averages but never show how to calculate a four-quarter centred moving average or a seasonal variation, and they miss how to interpret elasticity values and the difference between correlation and causation in forecasting.",
  quick: `### Must-know definitions
- **Promotional elasticity of demand** = % change in quantity demanded ÷ % change in promotional spending. Above 1 means sales respond strongly to promotion.
- **Cross elasticity of demand (XED)**: positive = substitutes, negative = complements.
- **Moving average**: an average of a set number of consecutive periods, recalculated as each new period is added, used to show the trend.
- **Seasonal variation** = actual figure - trend (centred moving average) for that period.
- **Glocalisation**: a global brand that adapts parts of its marketing mix to local tastes, laws and culture.

### How to centre a four-quarter moving average
1. Add four quarters (e.g. Q1-Q4), then the next four (Q2-Q1 of the next year).
2. Add these two totals and divide by 8. This gives the trend for the third quarter of the first group.
3. Seasonal variation = actual - centred average. Average the variations for each quarter to forecast.

### Common mistakes
- Dividing a four-quarter total by 4 and placing it on a quarter. It sits between quarters, which is why centring is needed.
- Saying correlation proves cause. A link may be chance or due to a third factor.
- Assuming a pan-global strategy is cheaper and therefore better. It may fail where tastes, laws or incomes differ.

### Exam technique
- Show every total in a moving average question; method marks are given even if the final figure slips.
- Evaluate forecasts: past trends, stable conditions, quality of data, and time horizon.`,
  questions: [
    {
      id: "a-business-8-1", part: "8.1", paper: "P3", cmd: "Calculate", marks: 2,
      stem: "Dodo Snacks Ltd (DS) makes cassava and banana chips in Mauritius. Last year DS increased its advertising spending by 20% and its sales volume rose by 6%. DS's quarterly sales revenue (Rs 000) was: 2025 Q1 200, Q2 240, Q3 300, Q4 260; 2026 Q1 220, Q2 260. DS is planning to launch a new spicy range and to expand into East African markets.",
      q: "Calculate DS's promotional elasticity of demand.",
      scheme: [
        "1 mark: 6% ÷ 20%.",
        "1 mark: 0.3.",
      ],
      model: `Promotional elasticity = % change in quantity demanded ÷ % change in promotional spending
= 6% ÷ 20%
= 0.3 (sales are not very responsive to advertising)`,
    },
    {
      id: "a-business-8-2", part: "8.1", paper: "P3", cmd: "Calculate", marks: 4,
      stem: "Dodo Snacks Ltd (DS) makes cassava and banana chips in Mauritius. Last year DS increased its advertising spending by 20% and its sales volume rose by 6%. DS's quarterly sales revenue (Rs 000) was: 2025 Q1 200, Q2 240, Q3 300, Q4 260; 2026 Q1 220, Q2 260. DS is planning to launch a new spicy range and to expand into East African markets.",
      q: "Calculate the four-quarter centred moving average for 2025 Quarter 3 and the seasonal variation for that quarter.",
      scheme: [
        "1 mark: first four-quarter total 200 + 240 + 300 + 260 = 1,000.",
        "1 mark: second four-quarter total 240 + 300 + 260 + 220 = 1,020.",
        "1 mark: centred moving average = (1,000 + 1,020) ÷ 8 = 252.5 (Rs 252,500).",
        "1 mark: seasonal variation = 300 - 252.5 = +47.5 (Rs 47,500), own figure rule.",
      ],
      model: `Four-quarter total (2025 Q1 to Q4) = 200 + 240 + 300 + 260 = 1,000
Four-quarter total (2025 Q2 to 2026 Q1) = 240 + 300 + 260 + 220 = 1,020
Centred moving average for 2025 Q3 = (1,000 + 1,020) ÷ 8 = 252.5, so Rs 252,500
Seasonal variation = actual - trend = 300 - 252.5 = +47.5, so Q3 sales are Rs 47,500 above the trend`,
    },
    {
      id: "a-business-8-3", part: "8.2", paper: "P3", cmd: "Explain", marks: 3,
      stem: "Dodo Snacks Ltd (DS) makes cassava and banana chips in Mauritius. DS is planning to launch a new spicy range.",
      q: "Explain one benefit to DS of test marketing its new spicy range.",
      scheme: [
        "1 mark: knowledge, test marketing = launching in a limited area/sample before a full launch.",
        "1 mark: a benefit, e.g. reduces risk, reveals real customer reactions, allows changes to the mix.",
        "1 mark: application/analysis to DS, e.g. try it in a few shops in one town first so recipe, price or packaging can be changed before national production.",
      ],
      model: `Test marketing means selling a new product in a small area before launching it everywhere. DS could sell the spicy chips in a few supermarkets in one town first. This shows how real customers react: if they find them too hot or too expensive, DS can change the recipe or price before producing them in large quantities, which reduces the risk of wasting money on a failed national launch.`,
    },
    {
      id: "a-business-8-4", part: "8.1", paper: "P3", cmd: "Evaluate", marks: 12,
      stem: "Dodo Snacks Ltd (DS) makes cassava and banana chips in Mauritius. DS's quarterly sales revenue (Rs 000) was: 2025 Q1 200, Q2 240, Q3 300, Q4 260; 2026 Q1 220, Q2 260. Q3 sales are well above trend. The operations director wants to use moving averages to plan production and staffing for 2027. DS is about to launch a new spicy range and expand into East Africa.",
      q: "Evaluate the usefulness of moving average sales forecasts to DS.",
      scheme: [
        "Knowledge (max 2): moving averages, trend and seasonal variation; benefits and limits of quantitative forecasting.",
        "Application (max 2): clear Q3 peak (+47.5), upward trend, production and staff planning, new spicy range, East Africa expansion.",
        "Analysis (max 4): how forecasts help planning (inventory, staffing, cash flow); why they may be unreliable (past data, new products and markets with no history, external shocks).",
        "Evaluation (max 4): judgement; useful for the existing range in Mauritius but weak for new products/markets; combine with qualitative methods.",
      ],
      model: `Knowledge: a moving average smooths out short-term ups and downs to show the underlying trend; the gap between actual sales and the trend is the seasonal variation.

Usefulness. Understanding: if DS knows its trend and seasonal pattern, it can predict future sales and plan resources. Application: DS's Q3 sales are about Rs 47,500 above trend, and the trend is rising (252.5 for 2025 Q3). Analysis: the operations director can schedule extra production and temporary staff for Q3, buy more cassava in advance and arrange finance for the extra working capital. This avoids running out of stock in the busy quarter and having idle staff in quiet ones, which keeps unit costs down and protects sales.

Limitations. Understanding: moving averages assume the future will follow the past. Application: DS is about to launch a spicy range and enter East Africa, where it has no sales history at all. Analysis: the moving average says nothing about demand for a new product or a new country, so forecasts for 2027 could be badly wrong if most growth comes from these. External shocks, such as a rise in the price of cooking oil or a new competitor, would also break the pattern. With only six quarters of data, the trend is not very reliable.

Evaluation: overall moving averages are useful for DS's existing chips in Mauritius, because the seasonal pattern is clear and planning production around it saves money. However they are of little use for the new range and East African markets, which are the biggest changes in 2027. DS should combine them with qualitative methods, such as test-market results and the views of distributors in East Africa, and update forecasts each quarter.`,
    },
    {
      id: "a-business-8-5", part: "8.2", paper: "P4", cmd: "Evaluate", marks: 20,
      stem: "Dodo Snacks Ltd (DS) makes cassava and banana chips in Mauritius and has built a popular local brand with island-themed packaging. The domestic market is close to saturation. DS plans to enter several East African markets, where incomes, tastes and food labelling rules differ from country to country. DS has limited marketing experience outside Mauritius and a modest marketing budget.",
      q: "Evaluate whether DS should use a pan-global or a global localisation (glocalisation) marketing strategy for its expansion into East Africa.",
      scheme: [
        "Knowledge (max 3): pan-global (standardised mix everywhere) vs glocalisation (adapting parts of the mix to local markets); reasons for international marketing.",
        "Application (max 3): saturated home market, differing incomes, tastes and labelling rules, limited experience, modest budget, island-themed brand.",
        "Analysis (max 6): pan-global benefits (economies of scale, consistent brand, lower cost) and risks; glocalisation benefits (fit to local tastes and laws, higher sales) and costs.",
        "Evaluation (max 8): justified recommendation, e.g. a glocal approach with a standard core brand; depends on research, budget, method of entry.",
      ],
      model: `Introduction (knowledge): a pan-global strategy uses the same marketing mix in every country, treating the world as one market. Glocalisation keeps a global brand but adapts parts of the mix, such as flavour, pack size, price or promotion, to each local market. DS wants to expand abroad because its Mauritian market is close to saturation.

Case for pan-global. Understanding: using one product, one pack design and one campaign gives economies of scale in production and marketing. Application: DS has a modest budget and limited international experience. Analysis: a single standard range would keep costs low and keep the distinctive island brand consistent, so DS could enter several countries quickly without designing separate campaigns. However, if one flavour or price does not suit local buyers, sales will be poor in every market at once.

Case for glocalisation. Understanding: local adaptation increases the chance the product meets local needs and legal rules. Application: incomes, tastes and labelling rules differ between the East African countries. Analysis: DS must adapt labels anyway to meet each country's rules, so some localisation is unavoidable. Smaller, cheaper pack sizes in lower-income areas and flavours that match local preferences could raise sales and help DS compete with local snack producers. The drawback is higher cost: more product versions, more research and possibly shorter production runs, which raises unit costs and strains a modest budget.

Evaluation and judgement: a fully pan-global strategy is too risky because DS knows little about these markets and legal labelling differences force some change anyway. A fully localised mix in each country is too expensive for DS's budget. The best approach is a limited glocalisation: keep the core brand, island story and main recipes the same, but adapt labels, pack sizes and price to each market, adding new flavours only where research shows strong demand. It depends on good market research and on the method of entry; working with a local distributor or joint venture partner would give DS the local knowledge it lacks. DS should also start with one or two countries, learn, then expand, rather than entering all at once.`,
    },
  ],
  games: [
    { name: "Trend Hunters", idea: "Students uncover a hidden trend line under noisy quarterly sales by building moving averages bar by bar on a giant chart.", how: "Each team gets two years of snack sales with strong seasons. They calculate four-quarter totals, centre them and plot the trend on a floor chart, then mark seasonal variations as arrows. Finally they forecast next year's Q3 and the teacher reveals the 'real' figure, including a surprise shock card.", teaches: "8.1" },
    { name: "Passport Packaging", idea: "Teams take a Mauritian snack brand into imaginary markets and decide what to keep standard and what to adapt.", how: "Each market card lists income level, taste preference, a labelling rule and a competitor. Teams choose to standardise or adapt each of the 4Ps, paying a cost token for every adaptation. Hidden demand scores reward good fit; teams with the best sales after costs win, and must explain one adaptation they skipped.", teaches: "8.2" },
  ],
};

aChapters["9"] = {
  gaps: "The notes give the float formula but not how to find EST, LFT and the critical path step by step, and they miss the definitions of economies and diseconomies of scale, kaizen and benchmarking, and the cost of quality failures.",
  quick: `### Must-know definitions
- **Economies of scale**: falls in average (unit) cost as the scale of production increases. **Diseconomies of scale**: rises in average cost when a business grows too large, often from poor communication, coordination or motivation.
- **Critical path**: the sequence of activities with zero total float; any delay to them delays the whole project.
- **Total float** = LFT - duration - EST.
- **Kaizen**: continuous improvement through many small changes suggested by workers.
- **Benchmarking**: comparing performance with the best in the industry to find improvements.
- **Lean production**: producing with as little waste as possible of time, materials, space and labour.

### How to find the critical path
1. Forward pass: EST of each activity = the largest EFT (EST + duration) of the activities before it.
2. The last finish time is the minimum project duration.
3. Backward pass: LFT of each activity = the smallest LST (LFT - duration) of the activities after it.
4. Activities with zero float form the critical path.

### Common mistakes
- Taking the smallest finish time on the forward pass. Use the largest: an activity cannot start until all its predecessors finish.
- Saying quality control and TQM are the same. Control inspects at the end; TQM builds quality into every stage.
- Assuming a cheaper location is always better: hidden costs include training, transport, quality and reputation.

### Exam technique
- Location questions: weigh quantitative factors (costs, grants) against qualitative ones (infrastructure, stability, skills, ethics).`,
  questions: [
    {
      id: "a-business-9-1", part: "9.3", paper: "P3", cmd: "Calculate", marks: 4,
      stem: "MauriTex Ltd (MT) makes knitwear in Mauritius for European fashion brands. It is installing a new knitting line. The project activities are: A (order machines) 2 weeks, no predecessor; B (train staff) 5 weeks, after A; C (prepare factory floor) 3 weeks, after A; D (install machines) 4 weeks, after C; E (trial production) 2 weeks, after both B and D.",
      q: "Calculate the minimum duration of the project and the total float on activity B.",
      scheme: [
        "1 mark: ESTs correct, A 0, B 2, C 2, D 5, E 9.",
        "1 mark: minimum duration 11 weeks (critical path A, C, D, E).",
        "1 mark: LFT of B = 9 (EST of E / LST of E).",
        "1 mark: float on B = 9 - 5 - 2 = 2 weeks.",
      ],
      model: `Forward pass (EST): A = 0; B = 0 + 2 = 2; C = 0 + 2 = 2; D = 2 + 3 = 5; E = largest of (B: 2 + 5 = 7) and (D: 5 + 4 = 9) = 9
Project finishes at 9 + 2 = 11, so minimum duration = 11 weeks.
Critical path: A, C, D, E (2 + 3 + 4 + 2 = 11).
Backward pass: LFT of E = 11, so E must start by 9. B must finish by 9, so LFT of B = 9.
Total float on B = LFT - duration - EST = 9 - 5 - 2 = 2 weeks.`,
    },
    {
      id: "a-business-9-2", part: "9.1", paper: "P3", cmd: "Explain", marks: 3,
      stem: "MauriTex Ltd (MT) makes knitwear in Mauritius for European fashion brands. In five years it has grown from 150 to 900 employees across three sites, and managers say decisions now take much longer.",
      q: "Explain one diseconomy of scale MT may be experiencing.",
      scheme: [
        "1 mark: knowledge, diseconomy of scale = rising average costs as the firm grows too large; e.g. communication, coordination or motivation problems.",
        "1 mark: application, 150 to 900 staff, three sites, slow decisions.",
        "1 mark: analysis, leads to higher average costs (e.g. delays, mistakes, extra managers).",
      ],
      model: `A diseconomy of scale is when average costs start to rise because a business has grown too big. MT has grown from 150 to 900 staff over three sites, so coordination is harder: information must pass between more people and sites, and managers say decisions now take much longer. Slow decisions mean orders from European brands are delayed and more managers are needed to coordinate, so the cost of each garment rises.`,
    },
    {
      id: "a-business-9-3", part: "9.3", paper: "P3", cmd: "Analyse", marks: 8,
      stem: "MauriTex Ltd (MT) makes knitwear in Mauritius for European fashion brands. Its customers now want smaller orders delivered faster as fashion trends change quickly. MT holds large stocks of yarn and finished garments, and about 6% of garments are rejected at final inspection.",
      q: "Analyse two benefits to MT of introducing lean production.",
      scheme: [
        "Knowledge (max 2): lean production and techniques (JIT, kaizen, cell production, TQM, simultaneous engineering).",
        "Application (max 2): large stocks of yarn and garments, 6% rejects, smaller faster orders, changing fashion.",
        "Analysis (max 4): developed chains, e.g. lower inventory frees cash and cuts the risk of unsold out-of-fashion stock; fewer rejects lowers unit cost and protects reputation; faster response wins orders.",
        "One benefit only: max 6.",
      ],
      model: `Knowledge: lean production means producing with as little waste as possible, using methods such as just-in-time, kaizen and cell production.

Benefit 1, less inventory and faster response. Understanding: with JIT, materials arrive and goods are made only when needed, so less stock is held. Application: MT holds large stocks of yarn and finished garments, while its customers want smaller orders delivered faster. Analysis: cutting stock frees cash tied up in inventory and lowers storage costs. It also reduces the risk that garments go out of fashion before they are sold. Producing in small, flexible batches lets MT deliver quickly, so European brands are more likely to give it repeat orders.

Benefit 2, fewer defects. Understanding: lean methods such as kaizen and making each worker responsible for quality aim to prevent errors rather than find them at the end. Application: 6% of MT's garments are rejected at final inspection. Analysis: every reject wastes yarn and labour, raising the cost of each good garment. If small improvements suggested by workers cut the reject rate, unit costs fall and fewer late deliveries happen, which protects MT's reputation with demanding fashion brands.

Overall, lean production matches what MT's customers now want: small, fast and reliable orders at a competitive cost.`,
    },
    {
      id: "a-business-9-4", part: "9.2", paper: "P3", cmd: "Evaluate", marks: 12,
      stem: "MauriTex Ltd (MT) makes knitwear in Mauritius for European fashion brands. About 6% of garments are rejected at final inspection, and one major customer has warned it may switch suppliers. MT currently uses quality control inspectors at the end of each line. The operations director proposes introducing total quality management (TQM), which would need training for all 900 employees.",
      q: "Evaluate whether MT should replace its quality control system with total quality management.",
      scheme: [
        "Knowledge (max 2): quality control (inspection at end) vs TQM (quality is everyone's responsibility at every stage, zero defects, customer focus).",
        "Application (max 2): 6% rejects, customer threat, 900 employees to train, inspectors at end of line.",
        "Analysis (max 4): benefits of TQM (prevention, lower waste, reputation, motivation) vs costs and difficulties (training cost, time, culture change, results not immediate).",
        "Evaluation (max 4): justified decision; may recommend phased introduction keeping some inspection during transition.",
      ],
      model: `Knowledge: quality control means inspecting products at the end of production and rejecting faulty ones. Total quality management (TQM) makes every employee responsible for quality at every stage, aiming to prevent faults rather than catch them.

For TQM. Understanding: preventing a fault is cheaper than making a garment and then throwing it away. Application: MT rejects about 6% of garments, wasting yarn and labour, and a major customer is threatening to leave. Analysis: if each worker checks their own work and fixes causes of faults, the reject rate falls, unit costs drop and quality becomes reliable, so the customer is more likely to stay. Involving workers can also raise motivation, as Herzberg's motivators of responsibility and recognition are used.

Against TQM. Understanding: TQM is a change of culture, not just a new procedure, so it takes time and money. Application: all 900 employees must be trained. Analysis: the training cost is high and production may slow during the change. Workers used to inspectors catching mistakes may resist taking responsibility. Results may take months, but the customer's warning is immediate, so relying only on TQM could lose the contract.

Evaluation: overall MT should move to TQM because its quality problem is built into the process and inspection only catches faults after money is wasted; in the long run TQM protects its reputation with demanding fashion brands. However, the change should be phased: keep final inspection while TQM is introduced line by line, starting with the line supplying the unhappy customer. It depends on senior managers committing to the change and on MT being able to fund training; if it can, TQM is the better long-term system.`,
    },
    {
      id: "a-business-9-5", part: "9.1", paper: "P4", cmd: "Evaluate", marks: 20,
      stem: "MauriTex Ltd (MT) makes knitwear in Mauritius for European fashion brands. Wage costs in Mauritius have risen and MT's directors are considering moving one of its three sites to Madagascar, where the case data show wages for machine operators are about 40% lower. A new site would need training for new staff, and shipping from Madagascar adds about four days to delivery times. MT's customers increasingly ask suppliers to prove fair treatment of workers. Moving would mean about 300 redundancies in Mauritius.",
      q: "Evaluate the factors MT should consider when deciding whether to relocate one site to Madagascar.",
      scheme: [
        "Knowledge (max 3): quantitative and qualitative location factors; offshoring; reshoring.",
        "Application (max 3): 40% lower wages, training costs, extra four days delivery, ethical demands from customers, 300 redundancies, fashion customers wanting fast delivery.",
        "Analysis (max 6): developed analysis of cost savings vs hidden costs; delivery time vs customer needs; ethics and reputation; impact on remaining staff.",
        "Evaluation (max 8): judgement on which factors matter most and whether MT should relocate; depends on productivity, quality and customer requirements.",
      ],
      model: `Introduction (knowledge): location decisions weigh quantitative factors, which can be measured in money (wages, land, transport, grants), against qualitative factors, which cannot easily be measured (infrastructure, workforce skills, stability, ethics, reputation). Moving production abroad is called offshoring.

Quantitative factors. Understanding: knitwear is labour-intensive, so wages are a large share of costs. Application: the case data show operators' wages about 40% lower in Madagascar. Analysis: this could cut unit costs significantly and help MT compete on price with other suppliers. However, MT must set this against one-off costs: redundancy payments for 300 Mauritian staff, building or fitting out a site, and training new workers who will at first be less productive. If productivity is lower, the labour cost per garment may fall far less than 40%. MT should use investment appraisal, such as payback and NPV, to see whether the savings outweigh these costs.

Delivery and customer needs. Application: shipping from Madagascar adds about four days. Analysis: European fashion brands want fast, flexible delivery as trends change quickly. Four extra days could make MT less attractive than rivals, especially if it is moving towards lean, small-batch orders. Lost orders would wipe out wage savings.

Ethical and reputation factors. Application: customers increasingly demand proof of fair treatment of workers, and 300 people would lose their jobs in Mauritius. Analysis: MT must make sure working conditions at the new site meet customers' standards, which raises costs through audits and monitoring. Redundancies may damage morale at the two remaining Mauritian sites and MT's reputation at home.

Evaluation and judgement: the wage saving is the main reason to move, but it is only worthwhile if productivity and quality at the new site are close to Mauritian levels and if customers accept longer delivery times. Because MT's customers value speed and ethical standards, the qualitative factors may matter more than the wage gap. MT should not decide on wages alone; it should move only the work least sensitive to delivery time (for example basic, long-run styles) and keep fast, fashion-led orders in Mauritius. If investment appraisal shows a short payback after including all one-off costs, a partial move is justified; otherwise MT should first try to cut costs in Mauritius through lean production.`,
    },
  ],
  games: [
    { name: "Critical Path Escape", idea: "An escape-room style challenge where teams must find the critical path of a project to unlock each stage.", how: "Teams receive activity cards with durations and predecessors and lay them as a network on the table. The padlock code is the project duration, then the float of a named activity. A 'delay card' then hits one activity and teams must say whether the finish date moves.", teaches: "9.3" },
    { name: "Factory Map Pins", idea: "Teams pick a location for a new factory on a map of invented regions, balancing hidden costs and qualitative risks.", how: "Each region card shows wages, land cost, transport days, skills and an ethics rating. Teams score sites with weighted points, choose, then flip event cards (port strike, customer audit, skilled labour shortage) that reveal hidden costs. Teams that weighed qualitative factors well finish with the highest profit.", teaches: "9.1, 9.2" },
  ],
};

aChapters["10"] = {
  gaps: "The notes give ratio formulas but not how to find capital employed, how to read each ratio result, or the step-by-step method for payback in months and ARR, and they miss the link between gearing and the choice of debt or equity.",
  quick: `### Must-know definitions
- **Capital employed** = non-current liabilities + total equity.
- **Gearing (%)** = non-current liabilities ÷ capital employed × 100. Above about 50% is usually called highly geared.
- **Payback period**: the time taken for net cash inflows to repay the initial cost. Months part = (amount still needed ÷ that year's net cash flow) × 12.
- **ARR (%)** = average annual profit ÷ initial investment × 100, where average annual profit = (total net cash flows - initial cost) ÷ years.
- **Net present value (NPV)**: total discounted net cash flows minus the initial cost. Positive NPV means the project earns more than the chosen discount rate.

### Common mistakes
- Using profit for the year in ROCE. Use operating profit.
- Judging one ratio alone. Compare with last year, competitors or the industry.
- Forgetting to subtract the initial cost when working out ARR or NPV.
- Saying payback measures profitability. It measures how quickly cost is recovered, so it is about risk and liquidity.
- Recommending more debt without checking gearing and interest rates.

### Exam technique
- Write the formula, show each figure, give the unit (%, :1, years and months, Rs).
- After any calculation, say what it means for this business.
- Investment questions: combine the numbers (payback, ARR, NPV) with qualitative factors (risk, reliability of forecasts, objectives, competitors) and make a decision.`,
  questions: [
    {
      id: "a-business-10-1", part: "10.2", paper: "P3", cmd: "Calculate", marks: 3,
      stem: "Paradis Supermarkets plc (PS) runs eight supermarkets in Mauritius. Extract from its latest accounts (Rs m): revenue 50; cost of sales 30; operating expenses 12; non-current liabilities 20; total equity 60; current assets 15 (including inventory 6); current liabilities 10.",
      q: "Calculate PS's return on capital employed (ROCE).",
      scheme: [
        "1 mark: operating profit = 50 - 30 - 12 = Rs 8m.",
        "1 mark: capital employed = 20 + 60 = Rs 80m.",
        "1 mark: ROCE = 8 ÷ 80 × 100 = 10%.",
      ],
      model: `Operating profit = revenue - cost of sales - operating expenses = 50 - 30 - 12 = Rs 8m
Capital employed = non-current liabilities + total equity = 20 + 60 = Rs 80m
ROCE = operating profit ÷ capital employed × 100 = 8 ÷ 80 × 100 = 10%`,
    },
    {
      id: "a-business-10-2", part: "10.3", paper: "P3", cmd: "Calculate", marks: 5,
      stem: "Paradis Supermarkets plc (PS) is considering opening a new store in Flacq costing Rs 10m. Forecast net cash flows are: Year 1 Rs 3m, Year 2 Rs 4m, Year 3 Rs 4m, Year 4 Rs 3m. Discount factors at 10% are: Year 1 0.909, Year 2 0.826, Year 3 0.751, Year 4 0.683.",
      q: "Calculate (i) the payback period and (ii) the average rate of return (ARR) for the new store.",
      scheme: [
        "1 mark: cumulative cash flow Rs 7m after Year 2 (Rs 3m still needed).",
        "1 mark: 3 ÷ 4 × 12 = 9 months, so payback = 2 years 9 months.",
        "1 mark: total net cash flow 14 - 10 = Rs 4m profit.",
        "1 mark: average annual profit = 4 ÷ 4 = Rs 1m.",
        "1 mark: ARR = 1 ÷ 10 × 100 = 10%.",
      ],
      model: `(i) Payback
Cumulative cash: Year 1 = Rs 3m, Year 2 = Rs 7m. Still needed after Year 2 = 10 - 7 = Rs 3m.
Months into Year 3 = 3 ÷ 4 × 12 = 9 months
Payback = 2 years 9 months
(ii) ARR
Total net cash flows = 3 + 4 + 4 + 3 = Rs 14m; total profit = 14 - 10 = Rs 4m
Average annual profit = 4 ÷ 4 years = Rs 1m
ARR = average annual profit ÷ initial investment × 100 = 1 ÷ 10 × 100 = 10%`,
    },
    {
      id: "a-business-10-3", part: "10.3", paper: "P3", cmd: "Calculate", marks: 4,
      stem: "Paradis Supermarkets plc (PS) is considering opening a new store in Flacq costing Rs 10m. Forecast net cash flows are: Year 1 Rs 3m, Year 2 Rs 4m, Year 3 Rs 4m, Year 4 Rs 3m. Discount factors at 10% are: Year 1 0.909, Year 2 0.826, Year 3 0.751, Year 4 0.683.",
      q: "Calculate the net present value (NPV) of the new store at a discount rate of 10%.",
      scheme: [
        "1 mark: at least two correct present values (2.727, 3.304, 3.004, 2.049).",
        "1 mark: all four present values correct.",
        "1 mark: total present value = Rs 11.084m.",
        "1 mark: NPV = 11.084 - 10 = Rs 1.084m (accept Rs 1.08m), own figure rule.",
      ],
      model: `Present value = net cash flow × discount factor
Year 1: 3 × 0.909 = 2.727
Year 2: 4 × 0.826 = 3.304
Year 3: 4 × 0.751 = 3.004
Year 4: 3 × 0.683 = 2.049
Total present value = Rs 11.084m
NPV = 11.084 - 10 = Rs 1.084m (positive)`,
    },
    {
      id: "a-business-10-4", part: "10.3", paper: "P3", cmd: "Evaluate", marks: 12,
      stem: "Paradis Supermarkets plc (PS) is considering opening a new store in Flacq costing Rs 10m. The project has a payback of 2 years 9 months, ARR of 10% and NPV at 10% of Rs 1.084m. The store's lease runs for only four years. PS's current ROCE is 10%. A large international supermarket chain has announced plans to open in the east of Mauritius within two years. The cash flow forecasts were prepared by PS's marketing department.",
      q: "Evaluate whether PS should open the new store in Flacq.",
      scheme: [
        "Knowledge (max 2): meaning and limitations of payback, ARR and NPV; qualitative factors.",
        "Application (max 2): payback 2 years 9 months vs four-year lease, ARR 10% equal to current ROCE, NPV positive Rs 1.084m, competitor entry, forecasts from marketing department.",
        "Analysis (max 4): what each result shows; risks to the forecasts; strategic benefits.",
        "Evaluation (max 4): justified decision weighing financial results against risk; conditions.",
      ],
      model: `Knowledge: investment appraisal uses forecast cash flows to judge whether a project is worthwhile: payback shows how fast the cost is recovered, ARR shows average yearly return, and NPV allows for the time value of money.

Financial case for. Application: NPV is positive at Rs 1.084m, so at a 10% discount rate the store adds value. Payback of 2 years 9 months is within the four-year lease. Analysis: in theory, PS recovers its Rs 10m and earns a surplus, so opening is financially justified.

Financial case against. Application: the ARR of 10% only matches PS's existing ROCE of 10%. Payback leaves just 1 year 3 months of the lease after the cost is recovered. Analysis: the store would not raise PS's overall return, and most of the profit arrives in Years 3 and 4, the furthest and least certain years. If cash flows fall even slightly, NPV could turn negative: the margin of Rs 1.084m on a Rs 10m project is small.

Risk and qualitative factors. Application: a large international chain plans to open in the east within two years, exactly when the Flacq store expects its strongest cash flows. Forecasts came from the marketing department, which may be optimistic. Analysis: a strong new competitor could take customers, lowering Years 3 and 4 cash flows and turning the project into a loss. On the other hand, opening first could build customer loyalty in Flacq before the rival arrives, which is a strategic benefit the numbers do not show.

Evaluation: overall the figures are positive but weak: the NPV is small, ARR is no better than current returns and payback is late in a short lease, while the competitive threat increases risk. PS should only go ahead if it can negotiate a longer lease (which would add more years of cash inflow) and if independent forecasts, allowing for the new competitor, still give a positive NPV. Without these conditions the risk outweighs the small expected gain, so PS should delay.`,
    },
    {
      id: "a-business-10-5", part: "10.4", paper: "P4", cmd: "Evaluate", marks: 20,
      stem: "Paradis Supermarkets plc (PS) runs eight supermarkets in Mauritius and has a gearing ratio of 25%, ROCE of 10%, a current ratio of 1.5 and an acid test ratio of 0.9. Its directors want to raise Rs 60m over three years to open new stores and build an online delivery service. Interest rates in Mauritius have recently risen. The founding family owns 45% of the shares and wants to keep its influence over the company.",
      q: "Evaluate whether PS should finance its expansion mainly through long-term loans or mainly through issuing new shares.",
      scheme: [
        "Knowledge (max 3): features of debt (interest, repayment, gearing rises, no loss of control) and equity (no repayment, dividends optional, dilution of control); gearing.",
        "Application (max 3): gearing 25%, Rs 60m needed, capital employed Rs 80m, rising interest rates, family owns 45%, ROCE 10%, liquidity ratios.",
        "Analysis (max 6): effect of Rs 60m debt on gearing (80/140 = about 57%) and interest burden vs ROCE; effect of shares on family control and earnings per share; risk of online project.",
        "Evaluation (max 8): justified recommendation, possibly a mix; depends on interest rates, expected returns, family priorities, share price.",
      ],
      model: `Introduction (knowledge): long-term loans are debt finance: PS must pay interest and repay the amount, and gearing rises. Issuing new shares is equity finance: there is no repayment and dividends are not compulsory, but ownership is shared among more shareholders.

Case for loans. Understanding: debt does not dilute ownership. Application: the family owns 45% and wants to keep its influence; PS's gearing is currently low at 25%. Analysis: borrowing keeps the family's share unchanged, and with low gearing PS has room to borrow. If the new stores earn more than the interest rate, the extra profit goes to existing shareholders.

Case against loans. Application: if PS borrowed the full Rs 60m, non-current liabilities would rise from Rs 20m to Rs 80m and capital employed from Rs 80m to Rs 140m, so gearing would be about 80 ÷ 140 × 100 = 57%, making PS highly geared. Interest rates have just risen, and PS's ROCE is only 10%. Analysis: if the interest rate on new loans is close to or above 10%, the new stores may barely cover their interest, and an online delivery service is a riskier project whose returns are uncertain. High fixed interest payments also add pressure on liquidity, and PS's acid test ratio of 0.9 already shows it relies on selling inventory to meet short-term debts.

Case for shares. Understanding: equity has no fixed cost. Analysis: issuing shares keeps gearing low, so PS stays financially flexible if sales are weak or interest rates rise further, which suits a risky online project. Dividends can be cut in a bad year.

Case against shares. Application: the family owns 45%; a large share issue would dilute this, unless the family buys some of the new shares. Analysis: lower family influence could change the company's direction, and earnings are spread over more shares, which may lower earnings per share and the share price.

Evaluation and judgement: relying mainly on loans would push PS to about 57% gearing just as interest rates have risen and while ROCE is only 10%, which is too risky, especially for the online project. Relying only on shares would protect the balance sheet but weaken the family's control. PS should use a mix, for example loans for the new stores, whose returns are more predictable, and a rights issue for the online service, so existing shareholders, including the family, can buy new shares and keep their percentage. The final balance depends on the interest rate PS is offered and how much the family can invest. Phasing the Rs 60m over three years also lets PS check returns before raising the next tranche.`,
    },
  ],
  games: [
    { name: "Ratio Detective", idea: "Students receive the accounts of three mystery supermarkets and must match each to a story clue using ratios.", how: "Clue cards say things like 'this firm is about to struggle to pay suppliers' or 'this firm borrowed heavily to expand'. Teams calculate ROCE, current ratio, acid test and gearing for each firm, match clues to firms and defend their match with the figures; wrong matches cost a turn.", teaches: "10.1, 10.2" },
    { name: "Time Value Auction", idea: "Teams bid for project cards where cash arrives at different times, learning why a rupee later is worth less than a rupee now.", how: "Each project card shows a cost and yearly cash flows. Teams first bid using simple totals, then the teacher reveals discount factors and teams calculate NPV, payback and ARR. Points go to teams whose chosen projects have positive NPV and fit a secret objective card (e.g. 'cash back within 3 years').", teaches: "10.3, 10.4" },
  ],
};

export default [
  { course: "as-business", style: "business", chapters: asChapters },
  { course: "a-business", style: "business", chapters: aChapters },
];
