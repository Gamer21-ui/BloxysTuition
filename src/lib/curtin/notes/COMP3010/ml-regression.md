## Linear regression

Predict y from x with a straight line: **y-hat = w x + b** (with many features: y-hat = w . x + b).

## Loss: how wrong are we?

**Mean squared error**: MSE = (1/n) x sum of (y - y-hat)^2. Squaring punishes big mistakes more and makes the maths smooth.

Example: true values 3, 5, 7; predictions 2, 5, 9. Errors 1, 0, -2; squared 1, 0, 4; MSE = 5/3, about 1.67.

## Gradient descent

Start with any w and b, then repeat:

- work out the **gradient**: how the loss changes as each parameter changes (its derivative);
- step a little **downhill**: w = w - (learning rate) x (dLoss/dw).

For MSE with one feature: dLoss/dw = (2/n) x sum of (y-hat - y) x, and dLoss/db = (2/n) x sum of (y-hat - y).

The **learning rate** matters: too small and it crawls; too big and it jumps past the minimum and blows up.

## Example of one step

One example x = 2, y = 10, starting at w = 1, b = 0, learning rate 0.1. Prediction 2, error (y-hat - y) = -8. dLoss/dw = 2 x (-8) x 2 = -32, so w = 1 - 0.1 x (-32) = 4.2. (The prediction moved from 2 toward 10.)

## Polynomial features and overfitting

Adding x^2, x^3... lets a "linear" model fit curves. Too many and it fits the noise of the training data: perfect on training, poor on new data. That's **overfitting**. **Regularisation** (adding a penalty on big weights, like L2 / ridge) pulls it back.

## Check yourself

1. Work out the MSE for true 1, 2, 3 and predictions 2, 2, 2.
2. What happens with a learning rate that's far too big?
3. How would you notice overfitting?
