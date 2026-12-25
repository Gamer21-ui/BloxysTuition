# Answer scheme
**A Level Computer Science (9618) · Chapter 20: Further programming**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Write program code [10 marks]
*P4 style, syllabus 20.1*

> Lagoon Ferries sells tickets for crossings between Mauritius and Rodrigues. Every ticket has a ticket ID and a base price in rupees. A return ticket also stores the return route and costs 1.8 times the base price.

(a) Write program code or pseudocode for a class Ticket with private attributes TicketID and BasePrice, a constructor, and a public method GetPrice() that returns the base price. [4]
(b) Write program code or pseudocode for a class ReturnTicket that inherits from Ticket, has a private attribute ReturnRoute, a constructor, and a method GetPrice() that returns 1.8 times the base price. [4]
(c) Explain how your answer shows polymorphism. [2]

**Mark points**

- (a) 1 mark: class declaration with PRIVATE TicketID : STRING and BasePrice : REAL
- 1 mark: constructor taking two parameters
- 1 mark: constructor assigns parameters to the attributes
- 1 mark: public GetPrice method returning BasePrice
- (b) 1 mark: ReturnTicket INHERITS Ticket and PRIVATE ReturnRoute
- 1 mark: constructor with three parameters
- 1 mark: calls the parent constructor (SUPER.NEW / super().__init__) and sets ReturnRoute
- 1 mark: GetPrice overridden, returning 1.8 * parent's GetPrice (not accessing the private attribute directly)
- (c) 1 mark: the method GetPrice has the same name in both classes but is redefined/overridden in ReturnTicket
- 1 mark: the version run depends on the class of the object, e.g. a Ticket returns the base price, a ReturnTicket returns 1.8 times it

**Model answer**

**Understand.** Two kinds of ticket share an ID and base price, and only the price rule and the extra route differ. That is "a return ticket **is a** ticket", so inheritance fits.

**Decompose.** Parent: private attributes, constructor, getter. Child: extra private attribute, constructor that reuses the parent's constructor, and its own GetPrice.

~~~
CLASS Ticket
    PRIVATE TicketID : STRING
    PRIVATE BasePrice : REAL

    PUBLIC PROCEDURE NEW(GivenID : STRING, GivenPrice : REAL)
        TicketID ← GivenID
        BasePrice ← GivenPrice
    ENDPROCEDURE

    PUBLIC FUNCTION GetPrice() RETURNS REAL
        RETURN BasePrice
    ENDFUNCTION
ENDCLASS

CLASS ReturnTicket INHERITS Ticket
    PRIVATE ReturnRoute : STRING

    PUBLIC PROCEDURE NEW(GivenID : STRING, GivenPrice : REAL, GivenRoute : STRING)
        SUPER.NEW(GivenID, GivenPrice)     // parent sets ID and price
        ReturnRoute ← GivenRoute
    ENDPROCEDURE

    PUBLIC FUNCTION GetPrice() RETURNS REAL  // overrides the parent
        RETURN SUPER.GetPrice() * 1.8
    ENDFUNCTION
ENDCLASS
~~~

BasePrice is private to Ticket, so ReturnTicket gets it through **SUPER.GetPrice()** instead of reading it directly. That keeps the encapsulation.

**Python:**

~~~
class Ticket:
    def __init__(self, ticket_id, base_price):
        self.__ticket_id = ticket_id
        self.__base_price = base_price

    def get_price(self):
        return self.__base_price

class ReturnTicket(Ticket):
    def __init__(self, ticket_id, base_price, return_route):
        super().__init__(ticket_id, base_price)
        self.__return_route = return_route

    def get_price(self):
        return super().get_price() * 1.8

single = Ticket("LF101", 4000.0)
ret = ReturnTicket("LF102", 4000.0, "Port Mathurin to Port Louis")
print(single.get_price(), ret.get_price())   # 4000.0 7200.0
~~~

**(c)** **GetPrice** has the **same name** in both classes but ReturnTicket **overrides** it. When GetPrice is called, the version that runs depends on the **class of the object**: the Ticket object returns 4000, the ReturnTicket object returns 7200. That is polymorphism.

## 2. State [7 marks]
*P3 style, syllabus 20.1*

> A declarative program stores bus routes:
> 
>     01 route(port_louis, moka).
>     02 route(moka, flacq).
>     03 route(port_louis, quatre_bornes).
>     04 route(quatre_bornes, curepipe).
>     05 route(curepipe, mahebourg).
>     06 twostops(X, Z) :- route(X, Y), route(Y, Z).

(a) State the result(s) returned by the goal route(port_louis, Where). [2]
(b) State the result(s) returned by the goal twostops(port_louis, Z). [2]
(c) Write a recursive rule, reachable(X, Y), that is true if Y can be reached from X using one or more routes. [3]

**Mark points**

- (a) 1 mark: Where = moka
- 1 mark: Where = quatre_bornes (both, in this order)
- (b) 1 mark: Z = flacq
- 1 mark: Z = curepipe
- (c) 1 mark: base clause reachable(X, Y) :- route(X, Y).
- 1 mark: recursive clause using route(X, Z) ...
- 1 mark: ... followed by reachable(Z, Y)
- Accept IF for :- and AND for the comma

**Model answer**

Thinking path: a goal is matched against the clauses from the top. Uppercase names (Where, Z) are variables that Prolog fills in; lowercase names are constants.

**(a)** Clauses 01 and 03 match route(port_louis, ...):
Where = **moka**; Where = **quatre_bornes**

**(b)** Rule 06 needs route(port_louis, Y) then route(Y, Z).

- Y = moka, then route(moka, Z) gives Z = **flacq**
- Y = quatre_bornes, then route(quatre_bornes, Z) gives Z = **curepipe**

**(c)** Like any recursion it needs a base case (one direct route) and a general case (one route, then keep going):

    reachable(X, Y) :- route(X, Y).
    reachable(X, Y) :- route(X, Z), reachable(Z, Y).

For example reachable(port_louis, mahebourg) is true: port_louis to quatre_bornes, then quatre_bornes to curepipe, then curepipe to mahebourg.
(Some papers write :- as IF and the comma as AND; the meaning is the same.)

## 3. State [5 marks]
*P3 style, syllabus 20.1*

> Some memory locations hold these values. The index register (IX) contains 3.
> 
> | Address | Contents |
> |---|---|
> | 30 | 45 |
> | 31 | 12 |
> | 33 | 99 |
> | 45 | 7 |

(a) State the value loaded into the accumulator by each instruction:
    (i) LDM #30  (ii) LDD 30  (iii) LDI 30  (iv) LDX 30 [4]
(b) Describe relative addressing. [1]

**Mark points**

- (a)(i) 1 mark: 30 (immediate)
- (ii) 1 mark: 45 (direct: contents of address 30)
- (iii) 1 mark: 7 (indirect: address 30 holds 45, contents of 45)
- (iv) 1 mark: 99 (indexed: address 30 + 3 = 33)
- (b) 1 mark: the address used is the current instruction's address (program counter) plus an offset given in the instruction

**Model answer**

**(a)**

- (i) **LDM #30**, immediate: the operand itself is loaded, so ACC = **30**.
- (ii) **LDD 30**, direct: load the contents of address 30, so ACC = **45**.
- (iii) **LDI 30**, indirect: address 30 holds 45, which is the address to use; address 45 holds 7, so ACC = **7**.
- (iv) **LDX 30**, indexed: address = 30 + IX = 30 + 3 = 33, which holds 99, so ACC = **99**.

**(b)** **Relative addressing**: the operand is an **offset**, and the address used is the **current instruction's address plus that offset**, so the code still works wherever it is loaded in memory.

## 4. Write program code [8 marks]
*P4 style, syllabus 20.2*

> A teacher at a college in Moka saves test scores in a text file, Scores.txt, one whole number per line. Some lines were typed wrongly and contain text such as 'abs'.

Write program code for a function, AverageScore, that:

- opens Scores.txt and reads every line
- ignores any line that is not a whole number, and counts how many were ignored
- outputs how many lines were ignored
- returns the average of the valid scores
The function must use exception handling so the program does not crash if the file is missing or contains no valid scores. In these cases it outputs a suitable message and returns -1.

**Mark points**

- 1 mark: opens the file for reading inside a try / exception block
- 1 mark: loop that reads each line until end of file
- 1 mark: converts each line to an integer inside its own try block
- 1 mark: adds valid scores to a total and counts them
- 1 mark: catches the conversion error (e.g. ValueError) and increments an ignored counter
- 1 mark: catches file not found, outputs a message and returns -1
- 1 mark: handles no valid scores (count = 0 / division by zero), outputs a message and returns -1
- 1 mark: closes the file, outputs the ignored count and returns total / count

**Model answer**

**Step 1, understand.** Input: lines of text. Output: number ignored, and the average. Things that can go wrong at **run time**: the file does not exist, a line is not a number, every line is bad (dividing by zero).

**Step 2, decompose.** (1) open the file, protected; (2) loop over lines; (3) convert each line, protected, so one bad line does not stop the loop; (4) count good and bad; (5) check there is at least one good score before dividing.

**Step 3, pseudocode outline** (file part):

~~~
OPENFILE "Scores.txt" FOR READ
WHILE NOT EOF("Scores.txt")
    READFILE "Scores.txt", Line
    // try to convert Line to INTEGER, add to Total, Count ← Count + 1
    // if conversion fails, Ignored ← Ignored + 1
ENDWHILE
CLOSEFILE "Scores.txt"
~~~

**Step 4, Python:**

~~~
def average_score():
    total = 0
    count = 0
    ignored = 0
    try:
        with open("Scores.txt", "r") as file:   # closes the file automatically
            for line in file:
                try:
                    total += int(line.strip())
                    count += 1
                except ValueError:              # e.g. "abs"
                    ignored += 1
    except FileNotFoundError:
        print("Scores.txt could not be found")
        return -1

    print("Lines ignored:", ignored)
    if count == 0:
        print("No valid scores in the file")
        return -1
    return total / count
~~~

**Test plan.** Normal: file with 50, 70, 90 returns 70.0, ignored 0. Invalid: 50, abs, 70 returns 60.0, ignored 1. Extreme: all lines invalid returns -1 with a message. File renamed: returns -1 with the 'could not be found' message.

## 5. Write pseudocode [6 marks]
*P4 style, syllabus 20.2*

> Curepipe Gym stores member records in a random file, Members.dat. Each record is of type TMember, with fields Name : STRING and Points : INTEGER. A member's record is stored at the position equal to their member number.

(a) Write a pseudocode procedure, AddPoints, that takes a member number and a number of extra points as parameters, reads that member's record, adds the points and writes the updated record back to the same position. [5]
(b) Explain why random access is better than serial access for this task. [1]

**Mark points**

- (a) 1 mark: procedure header with two INTEGER parameters and a local variable of type TMember
- 1 mark: OPENFILE "Members.dat" FOR RANDOM
- 1 mark: SEEK to the member number then GETRECORD into the variable
- 1 mark: adds the extra points to the Points field
- 1 mark: SEEK to the same position, PUTRECORD and CLOSEFILE
- (b) 1 mark: it goes straight to the one record needed without reading all earlier records / faster for updating a single record

**Model answer**

**Thinking path.** Random file means I can jump to a position with SEEK. To update one record I must: read it, change it in memory, then write it back **to the same place**. I SEEK again before writing so the record is not written in the next position.

**(a)**

~~~
PROCEDURE AddPoints(MemberNumber : INTEGER, ExtraPoints : INTEGER)
    DECLARE ThisMember : TMember
    OPENFILE "Members.dat" FOR RANDOM
    SEEK "Members.dat", MemberNumber
    GETRECORD "Members.dat", ThisMember          // read the record
    ThisMember.Points ← ThisMember.Points + ExtraPoints
    SEEK "Members.dat", MemberNumber             // back to the same position
    PUTRECORD "Members.dat", ThisMember          // overwrite it
    CLOSEFILE "Members.dat"
ENDPROCEDURE
~~~

**(b)** With random access the program **goes straight to the member's record** using its position, instead of reading every record before it as serial access would, so the update is much faster for a large file.
