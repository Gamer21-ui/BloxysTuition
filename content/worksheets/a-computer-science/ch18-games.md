# Game plans (tutor only)
**A Level Computer Science (9618) · Chapter 18: Artificial Intelligence (AI)**

## Island Courier
**Idea:** Students are the Dijkstra algorithm delivering parcels across a stylised Mauritius map with changing road times.

**How it plays:** Each turn they must choose the next town to visit (it must be the smallest unvisited distance) and type any updated distances into a live table. Traffic events change an edge weight between rounds. An A* mode adds a straight-line 'crow flies' estimate on each town so they can compare how many towns each method visits.

**Teaches:** 18.1

## Train the Neuron
**Idea:** A single neuron deciding whether to take an umbrella, with weight sliders students tune by hand before a computer does it.

**How it plays:** Inputs (cloud cover, humidity, forecast) feed a neuron with adjustable weights and a threshold. Labelled days are shown; each wrong answer shows the error and an arrow suggesting which weight to nudge, imitating back propagation. A final round lets an automatic trainer run so they see the weights settle.

**Teaches:** 18.1
