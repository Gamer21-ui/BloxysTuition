# Quick notes
**A Level Computer Science (9618) · Chapter 18: Artificial Intelligence (AI)**

## Must-know definitions

- **Graph**: a set of **nodes (vertices)** joined by **edges**, which may have **weights** (cost, distance, time). Used in AI to represent states, maps or networks.
- **Dijkstra's algorithm**: finds the **shortest path** from a start node to every other node by always visiting the unvisited node with the smallest known distance.
- **A* algorithm**: like Dijkstra but chooses nodes by **f = g + h**, where g = cost from start so far and h = a **heuristic** estimate of the cost to the goal. Usually explores fewer nodes.
- **Machine learning**: a program improves its performance at a task by learning from data, without being explicitly programmed with the rules.
- **Supervised learning**: trained on **labelled** data (inputs with correct outputs). **Unsupervised**: finds patterns or clusters in **unlabelled** data. **Reinforcement**: an agent learns by trial and error from **rewards and penalties**.
- **Back propagation**: the error between actual and expected output is sent **backwards** through the network and the **weights are adjusted** to reduce it.
- **Regression**: predicting a **continuous numeric value** from the relationship between variables.
- **Deep learning**: machine learning using ANNs with **many hidden layers**.

## Common mistakes

- In Dijkstra, stopping when the goal first gets a distance. It is only final when the goal is **visited** (smallest unvisited).
- Saying AI "thinks like a human". Use the technical description.
- Mixing up classification (a category) and regression (a number).

## Exam technique

- Dijkstra: keep a table of node, distance, previous node, visited. Show every update. Backtrack with the previous column to give the route.
- For learning types, name the type, say what data it uses, then link to the scenario.
