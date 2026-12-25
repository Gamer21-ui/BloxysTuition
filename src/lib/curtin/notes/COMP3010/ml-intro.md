[!] Built from standard machine learning material. Curtin's unit will likely use Python (NumPy, pandas, scikit-learn); check the outline for the exact tools and maths level.

**Machine learning** means learning a rule from examples instead of writing it by hand.

## The three main kinds

| Kind | Learns from | Example |
|---|---|---|
| **Supervised** | examples with the right answer (labels) | predict a student's exam mark from their quiz scores |
| **Unsupervised** | data with no labels | group students with similar study habits (clustering) |
| **Reinforcement** | rewards from acting in an environment | a game bot learning to win |

Supervised learning splits into **regression** (predict a number) and **classification** (predict a category).

## The workflow

1. Frame the question and collect data.
2. Clean it (missing values, wrong types) and explore it (plots!).
3. Split into **training** and **test** sets (often 80/20). The test set is touched once, at the end.
4. Choose features and a model, train it.
5. Evaluate on data the model hasn't seen.
6. Improve, then deploy and monitor.

## Features

Each example is a vector of **features** (x) and a **label** (y). Turning raw data into good features matters more than the fanciest model. Scale features to similar ranges (standardise: subtract the mean, divide by the standard deviation) so one big number doesn't dominate.

## The maths you'll lean on

Vectors and matrices (MATH1019 and break weeks 5-6), derivatives and gradients (week 7), probability and statistics (weeks 4 and 8). The dot product is everywhere: a linear model's prediction is just w . x + b.

## Ethics

Models learn the biases in their data. Ask who could be harmed by a wrong prediction, and never train on personal data (like your tuition students' results) without consent.

## Check yourself

1. Is predicting tomorrow's temperature regression or classification?
2. Why must the test set stay untouched until the end?
3. Why standardise features?
