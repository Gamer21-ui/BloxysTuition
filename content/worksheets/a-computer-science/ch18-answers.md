# Answer scheme
**A Level Computer Science (9618) · Chapter 18: Artificial Intelligence (AI)**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Show [6 marks]
*P3 style, syllabus 18.1*

> A delivery app models towns in Mauritius as a graph. The edge weights are travel times in minutes:
> Port Louis-Moka 15, Port Louis-Quatre Bornes 20, Moka-Quatre Bornes 10, Moka-Flacq 30, Moka-Curepipe 18, Quatre Bornes-Curepipe 12, Curepipe-Mahebourg 25, Curepipe-Flacq 28, Flacq-Mahebourg 35

Use Dijkstra's algorithm to find the shortest route from Port Louis to Mahebourg. Show your working and state the route and its total time.

**Mark points**

- 1 mark: Port Louis 0; Moka 15 and Quatre Bornes 20 from Port Louis
- 1 mark: visiting Moka gives Curepipe 33 and Flacq 45 (Quatre Bornes stays 20)
- 1 mark: visiting Quatre Bornes updates Curepipe to 32 via Quatre Bornes
- 1 mark: visiting Curepipe gives Mahebourg 57; Flacq stays 45
- 1 mark: Flacq visited, Mahebourg stays 57 (80 is larger); Mahebourg visited
- 1 mark: route Port Louis, Quatre Bornes, Curepipe, Mahebourg, 57 minutes

**Model answer**

Rule: visit the unvisited town with the **smallest** distance, then update its neighbours if the new total is smaller.

| Step: visit | Moka | Quatre Bornes | Curepipe | Flacq | Mahebourg |
|---|---|---|---|---|---|
| Port Louis (0) | **15** (PL) | 20 (PL) | - | - | - |
| Moka (15) | done | 20 (25 is worse) | 33 (Moka) | 45 (Moka) | - |
| Quatre Bornes (20) | done | done | **32 (QB)** | 45 | - |
| Curepipe (32) | done | done | done | 45 (60 is worse) | 57 (Cur) |
| Flacq (45) | done | done | done | done | 57 (80 is worse) |
| Mahebourg (57) | | | | | **final** |

Backtrack with the previous-node column: Mahebourg came from Curepipe, Curepipe from Quatre Bornes, Quatre Bornes from Port Louis.

**Route: Port Louis, Quatre Bornes, Curepipe, Mahebourg = 57 minutes.** (Going through Moka and Curepipe would be 58, so the update at Quatre Bornes mattered.)

## 2. Explain [3 marks]
*P3 style, syllabus 18.1*

Explain how the A* algorithm differs from Dijkstra's algorithm and why this can make it faster for finding a route to one destination.

**Mark points**

- 1 mark: A* uses a heuristic, an estimate of the remaining cost from a node to the goal (e.g. straight-line distance)
- 1 mark: A* chooses the next node by f = g + h (cost so far plus heuristic); Dijkstra uses only the cost so far
- 1 mark: so A* is directed towards the goal and explores fewer nodes / does not search in all directions

**Model answer**

Dijkstra chooses the next node using only **g**, the cost from the start so far, so it spreads out in every direction. A* adds a **heuristic h**, an estimate of the remaining cost to the goal (for example the straight-line distance), and chooses the node with the smallest **f = g + h**. This steers the search **towards the destination**, so it usually **visits fewer nodes** and finds the route faster.

## 3. Identify [6 marks]
*P3 style, syllabus 18.1*

> Three projects at a Mauritian technology park use machine learning:
> (i) A bank trains a system on 50 000 past card payments, each marked 'fraud' or 'genuine', to flag new suspicious payments.
> (ii) A supermarket chain groups its loyalty-card customers by shopping habits without deciding the groups in advance.
> (iii) A robot cleaner for hotel corridors gains points for cleaning tiles and loses points for bumping into walls.

Identify the category of machine learning used in each project and explain your choice.

**Mark points**

- (i) 1 mark: supervised learning
- 1 mark: training data is labelled with the correct output (fraud / genuine)
- (ii) 1 mark: unsupervised learning
- 1 mark: data is unlabelled; the system finds patterns / clusters itself
- (iii) 1 mark: reinforcement learning
- 1 mark: the agent learns by trial and error from rewards and penalties to maximise its reward

**Model answer**

(i) **Supervised learning**: every training payment is **labelled** with the correct answer (fraud or genuine), so the system learns to map inputs to the known output and then classifies new payments.

(ii) **Unsupervised learning**: the customer data has **no labels**; the system finds **clusters** of customers with similar habits by itself.

(iii) **Reinforcement learning**: the robot is an **agent** that tries actions and receives **rewards** (cleaned tiles) and **penalties** (bumps), learning over time which actions maximise its total reward.

## 4. Describe [5 marks]
*P3 style, syllabus 18.1*

Describe the structure of an artificial neural network and how back propagation is used to train it.

**Mark points**

- Structure, max 3:
- 1 mark: an input layer, one or more hidden layers and an output layer of nodes (neurons)
- 1 mark: nodes in one layer are connected to nodes in the next, and each connection has a weight
- 1 mark: each node calculates a weighted sum of its inputs and applies an activation function to give its output
- Training, max 3:
- 1 mark: training data with known expected outputs is fed forward through the network
- 1 mark: the actual output is compared with the expected output to calculate the error
- 1 mark: the error is passed backwards through the layers and the weights are adjusted to reduce it
- 1 mark: this is repeated many times until the error is acceptably small
- Max 5

**Model answer**

**Structure:** an ANN has an **input layer**, one or more **hidden layers** and an **output layer** of nodes. Each node is connected to the nodes in the next layer and every connection has a **weight**. A node multiplies each input by its weight, **adds them up**, and passes the total through an **activation function** to give its output.

**Back propagation:** training data with **known correct outputs** is fed forward through the network. The actual output is compared with the expected output to find the **error**. The error is then sent **backwards** from the output layer through the hidden layers, and each **weight is adjusted** a little in the direction that reduces the error. This is repeated over many examples until the error is small enough.

## 5. Explain [2 marks]
*P3 style, syllabus 18.1*

> An estate agent in Grand Baie wants a system to predict the selling price of a villa from its floor area, number of rooms and distance from the beach.

Explain why this is a regression problem.

**Mark points**

- 1 mark: the output is a continuous numeric value (a price), not a category
- 1 mark: the system models the relationship between the input variables (area, rooms, distance) and the price to predict new values

**Model answer**

The output is a **continuous number** (a price in rupees), not a category such as 'cheap' or 'expensive'. Regression learns the **relationship between the inputs** (floor area, rooms, distance from the beach) **and the price** from past sales, then uses it to predict the price of a new villa.
