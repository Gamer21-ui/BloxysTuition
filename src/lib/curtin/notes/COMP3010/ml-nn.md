## A neuron

A neuron computes a weighted sum and passes it through an **activation function**: output = f(w . x + b). With the sigmoid as f, one neuron *is* logistic regression.

## Networks

Stack neurons into **layers**: an input layer, one or more **hidden** layers, and an output layer. With non-linear activations (**ReLU**: f(z) = max(0, z) is the common choice), a network can learn very complicated patterns. Without them, any number of layers collapses into one linear model.

## Training: backpropagation

1. **Forward pass**: compute the prediction and the loss.
2. **Backward pass**: use the chain rule to get the gradient of the loss with respect to every weight, layer by layer from the end.
3. Update every weight with gradient descent (in practice, on small **mini-batches** of data).

Libraries (PyTorch, TensorFlow) do step 2 automatically.

## Making them work

- **Overfitting** is easy with millions of weights: use more data, **dropout**, early stopping, regularisation.
- **Learning rate** and batch size matter a lot; optimisers like **Adam** adapt the step size.
- Special shapes for special data: **CNNs** for images, **RNNs / transformers** for sequences and text (the transformer is the architecture behind large language models like the one helping you here).

## Try it small first

Before a library, build a 2-layer network for XOR in NumPy by hand. It's about 40 lines, and afterwards backpropagation stops being magic. That's milestone 3 of your ML project.

## Check yourself

1. Why do networks need non-linear activation functions?
2. Which rule from calculus does backpropagation use?
3. Name two ways to fight overfitting in a neural network.
