# Answer scheme
**AS Level Computer Science (9618) · Chapter 8: Databases**

**How to answer (Computer Science: think like the computer):** Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.

1. Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.
2. Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.
3. Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.
4. Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.
5. Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.

*Tip:* Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.

## 1. Explain [4 marks]
*P1 style, syllabus 8.1*

Explain two limitations of using a flat file to store data, compared with a relational database.

**Mark points**

- 1 mark for each limitation, 1 mark for the explanation, max 2 limitations:
- Data redundancy: the same data is stored many times, wasting storage space
- Data inconsistency: if repeated data is updated in one place but not another, copies disagree
- Data dependency / program-data dependence: programs are written for the file structure, so changing the structure means changing every program
- Difficult to search / query flexibly or to control access to parts of the data

**Model answer**

1. **Data redundancy**: the same data, such as a customer's address, is **repeated in many records**, which wastes storage space.
2. **Data inconsistency**: if that address changes and is updated in **some records but not others**, the copies **no longer agree**, so the data cannot be trusted.

## 2. Identify [3 marks]
*P1 style, syllabus 8.1*

> A music school in Quatre Bornes uses a relational database with three tables:
> 
> STUDENT(StudentID, SName, Phone)
> TEACHER(TeacherID, TName, Instrument)
> LESSON(LessonID, StudentID, TeacherID, LessonDate)

(a) Identify the foreign keys in the LESSON table. [1]
(b) State the relationship between STUDENT and LESSON and explain your answer. [2]

**Mark points**

- (a) 1 mark: StudentID and TeacherID (both needed)
- (b) 1 mark: one-to-many (1:M), from STUDENT to LESSON
- (b) 1 mark: one student can have many lessons, but each lesson is for only one student

**Model answer**

**(a)** **StudentID** and **TeacherID**: each is the primary key of another table.

**(b)** **One-to-many** (one STUDENT to many LESSON). One student can have **many lessons**, but each lesson record holds **only one** StudentID.

## 3. Write [4 marks]
*P1 style, syllabus 8.3*

> A music school in Quatre Bornes uses a relational database with three tables:
> 
> STUDENT(StudentID, SName, Phone)
> TEACHER(TeacherID, TName, Instrument)
> LESSON(LessonID, StudentID, TeacherID, LessonDate)

TeacherID is always 3 characters, for example T03. TName is up to 30 characters and Instrument is up to 20 characters. Write the SQL script to create the TEACHER table.

**Mark points**

- 1 mark: CREATE TABLE TEACHER( ... );
- 1 mark: TeacherID CHARACTER(3) or VARCHAR(3)
- 1 mark: TName VARCHAR(30) and Instrument VARCHAR(20)
- 1 mark: PRIMARY KEY (TeacherID) or PRIMARY KEY after the TeacherID definition

**Model answer**

Plan: one line per field with a suitable data type and size, then say which field is the primary key.

    CREATE TABLE TEACHER(
        TeacherID CHARACTER(3),
        TName VARCHAR(30),
        Instrument VARCHAR(20),
        PRIMARY KEY (TeacherID)
    );

CHARACTER(3) fits because the ID always has exactly 3 characters; VARCHAR suits names whose length varies.

## 4. Write [4 marks]
*P1 style, syllabus 8.3*

> A music school in Quatre Bornes uses a relational database with three tables:
> 
> STUDENT(StudentID, SName, Phone)
> TEACHER(TeacherID, TName, Instrument)
> LESSON(LessonID, StudentID, TeacherID, LessonDate)

Write an SQL query to display the name of each student and the date of each of their lessons with the teacher whose ID is T03. The results must be in date order, earliest first.

**Mark points**

- 1 mark: SELECT STUDENT.SName, LESSON.LessonDate
- 1 mark: FROM STUDENT INNER JOIN LESSON ON STUDENT.StudentID = LESSON.StudentID (or a WHERE join)
- 1 mark: WHERE LESSON.TeacherID = 'T03'
- 1 mark: ORDER BY LESSON.LessonDate (ASC optional)

**Model answer**

Plan: the name is in STUDENT and the date is in LESSON, so I need a **join** on the shared key StudentID, then a condition on TeacherID and a sort.

    SELECT STUDENT.SName, LESSON.LessonDate
    FROM STUDENT
    INNER JOIN LESSON ON STUDENT.StudentID = LESSON.StudentID
    WHERE LESSON.TeacherID = 'T03'
    ORDER BY LESSON.LessonDate;

ORDER BY sorts ascending (earliest first) by default.

## 5. Normalise [6 marks]
*P1 style, syllabus 8.1*

> A hardware shop in Rose-Belle stores orders in one unnormalised table:
> 
> ORDER(OrderID, OrderDate, CustomerID, CustomerName, ItemCode, ItemDescription, Quantity)
> 
> One order can contain many items, so ItemCode, ItemDescription and Quantity repeat for each order. Each item can appear on many orders.

Normalise this data to Third Normal Form (3NF). Show the tables at each stage and give the primary key of each table.

**Mark points**

- 1 mark: 1NF: repeating group removed, e.g. ORDER(OrderID, OrderDate, CustomerID, CustomerName) and ORDER_ITEM(OrderID, ItemCode, ItemDescription, Quantity)
- 1 mark: composite primary key OrderID + ItemCode identified for ORDER_ITEM
- 1 mark: 2NF: partial dependency removed: ItemDescription depends only on ItemCode, so ITEM(ItemCode, ItemDescription)
- 1 mark: ORDER_ITEM(OrderID, ItemCode, Quantity) with Quantity depending on the whole key
- 1 mark: 3NF: non-key dependency removed: CustomerName depends on CustomerID, so CUSTOMER(CustomerID, CustomerName)
- 1 mark: ORDER(OrderID, OrderDate, CustomerID) with CustomerID as a foreign key

**Model answer**

Primary keys are shown in **bold**.

**1NF: remove the repeating group** (the item details):

- ORDER(**OrderID**, OrderDate, CustomerID, CustomerName)
- ORDER_ITEM(**OrderID, ItemCode**, ItemDescription, Quantity): composite key, because one order has many items and one item is on many orders.

**2NF: remove partial dependencies.** ItemDescription depends only on **ItemCode**, not the whole key. Quantity depends on both (how many of this item on this order).

- ITEM(**ItemCode**, ItemDescription)
- ORDER_ITEM(**OrderID, ItemCode**, Quantity)
- ORDER(**OrderID**, OrderDate, CustomerID, CustomerName)

**3NF: remove non-key dependencies.** CustomerName depends on **CustomerID**, which is not the key of ORDER.

- CUSTOMER(**CustomerID**, CustomerName)
- ORDER(**OrderID**, OrderDate, CustomerID), where CustomerID is a foreign key
- ORDER_ITEM(**OrderID, ItemCode**, Quantity)
- ITEM(**ItemCode**, ItemDescription)
