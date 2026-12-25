# Answer scheme
**O Level Computer Science (2210) · Chapter 6: Automated and emerging technologies**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Describe [6 marks]
*P1 style, syllabus 6.1*

> A sugar cane estate in the north of Mauritius uses an automated irrigation system to keep the soil moist.

Describe how the automated irrigation system uses sensors, a microprocessor and actuators to keep the soil at the right moisture level.

**Mark points**

- 1 mark: a moisture sensor measures the moisture level of the soil
- 1 mark: the analogue reading is converted to digital using an ADC
- 1 mark: the reading is sent to the microprocessor
- 1 mark: the microprocessor compares the reading with a stored value / pre-set range
- 1 mark: if the soil is too dry, the microprocessor sends a signal to an actuator to open a valve / turn on a pump
- 1 mark: if the moisture is at or above the stored value, the microprocessor sends a signal to close the valve / turn off the pump
- 1 mark: the process repeats continuously
- Max 6. 'Sensor controls the valve' scores no mark for that point

**Model answer**

- A **moisture sensor** in the field measures the soil moisture.
- The reading is analogue, so an **ADC** converts it to digital and it is sent to the **microprocessor**.
- The microprocessor **compares** the reading with a **stored value**.
- If the soil is **too dry**, the microprocessor sends a signal to an **actuator** that **opens a valve** (or starts a pump) to water the cane.
- When the reading reaches the stored value, the microprocessor signals the actuator to **close the valve**.
- This **repeats continuously**, so the soil stays at the right moisture level.

## 2. State [3 marks]
*P1 style, syllabus 6.2*

State the three characteristics of a robot.

**Mark points**

- 1 mark: it has a mechanical structure / framework
- 1 mark: it has electrical components, such as sensors, a microprocessor and actuators
- 1 mark: it is programmable

**Model answer**

- A **mechanical structure** (framework).
- **Electrical components**, such as sensors, a microprocessor and actuators.
- It is **programmable**.

## 3. Explain [4 marks]
*P1 style, syllabus 6.2*

> A textile factory in Mauritius plans to use robots to cut and stitch T-shirts.

Explain two advantages and two disadvantages to the factory of using robots.

**Mark points**

- Advantages, 1 mark each, max 2:
- Can work 24/7 without breaks, so more T-shirts are produced
- Consistent / accurate cutting and stitching, so fewer faulty T-shirts and less wasted fabric
- Lower running cost than paying wages over time
- Disadvantages, 1 mark each, max 2:
- High initial cost to buy and install
- Need regular maintenance / expensive repairs; production stops if a robot breaks down
- Need to be reprogrammed for new designs / cannot easily handle unusual situations
- Staff may need retraining / workers may lose jobs, which can harm staff morale

**Model answer**

**Advantages**

- Robots can work **24/7 without breaks**, so the factory produces **more T-shirts**.
- They cut and stitch **consistently and accurately**, so there are **fewer faulty T-shirts** and less fabric is wasted.

**Disadvantages**

- They have a **high initial cost** to buy and install.
- They need **regular maintenance**, and if one breaks down production stops; they also need **reprogramming** whenever the T-shirt design changes.

## 4. Explain [5 marks]
*P1 style, syllabus 6.3*

> A garage in Quatre Bornes uses an expert system to help mechanics find faults in cars.

Explain how the expert system is used to find a fault in a car.

**Mark points**

- 1 mark: the user interface asks the mechanic questions about the car (e.g. symptoms)
- 1 mark: the mechanic enters answers through the interface
- 1 mark: the knowledge base stores facts about cars and faults
- 1 mark: the rule base stores IF...THEN rules
- 1 mark: the inference engine applies the rules in the rule base to the facts and the answers given
- 1 mark: the inference engine may ask further questions to narrow down the fault
- 1 mark: the system outputs a possible fault / diagnosis, possibly with a probability or suggested repair
- Max 5

**Model answer**

- The **user interface** asks the mechanic questions, for example "Does the engine turn over?", and the mechanic **enters the answers**.
- The **knowledge base** holds facts about cars and their faults, and the **rule base** holds **IF...THEN** rules.
- The **inference engine** applies the **rules** to the **facts and the answers**, and decides which question to ask next to narrow down the fault.
- The system **outputs a diagnosis**, such as "battery fault", often with a **probability** and a suggested repair.

## 5. Explain [3 marks]
*P1 style, syllabus 6.3*

> A streaming app recommends films to users. The more the user watches, the better the recommendations become.

Explain how this is an example of machine learning.

**Mark points**

- 1 mark: the program collects data about what the user watches / rates / skips
- 1 mark: it uses this data to change its own rules / model, without being reprogrammed by a person
- 1 mark: so its recommendations improve over time / it learns and adapts
- 1 mark: it can find patterns in data from many users that were not programmed in
- Max 3

**Model answer**

- The app **collects data** about which films the user watches, finishes and skips.
- It uses that data to **adjust its own rules**, without a programmer having to rewrite the program.
- So its **performance improves** over time: it has **learnt and adapted** to the user's taste, which is what machine learning means.
