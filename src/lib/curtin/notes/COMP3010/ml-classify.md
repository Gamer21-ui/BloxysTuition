## Logistic regression

Despite the name, it's for classification. Compute z = w . x + b, then squash it into a probability with the **sigmoid**: p = 1 / (1 + e^-z). Predict class 1 if p >= 0.5. It's trained with **cross-entropy** loss and gradient descent.

## k-nearest neighbours (kNN)

To classify a new point, find the **k** closest training points (usually by Euclidean distance) and take a majority vote. No training at all, but slow on big data, and features must be scaled.

Example (k = 3): neighbours' classes are pass, pass, fail, so predict pass.

## Decision trees

A tree of yes/no questions on features ("quiz average > 60?"). Easy to read and explain. One deep tree overfits; a **random forest** averages many trees trained on random samples and is much more robust.

## Measuring a classifier: the confusion matrix

| | Predicted yes | Predicted no |
|---|---|---|
| **Actually yes** | TP (true positive) | FN (false negative) |
| **Actually no** | FP (false positive) | TN (true negative) |

- **Accuracy** = (TP + TN) / all. Misleading when one class is rare.
- **Precision** = TP / (TP + FP): of those flagged, how many were right?
- **Recall** = TP / (TP + FN): of the real positives, how many did we catch?
- **F1** = 2 x precision x recall / (precision + recall).

If only 2% of students fail, a model that always says "pass" is 98% accurate and completely useless for finding who needs help: recall is 0.

## Cross-validation

Split the training data into k folds; train on k - 1 and validate on the other, rotating. It gives a more reliable estimate than one split, and is how you tune settings like k in kNN.

## Check yourself

1. TP = 40, FP = 10, FN = 20. Work out precision and recall.
2. Why is accuracy misleading for rare classes?
3. Why must features be scaled for kNN?
