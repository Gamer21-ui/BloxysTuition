# as-computer-science chapter 8: practice questions
Total: 21 marks. Answer every part. Marks for each part are in [brackets].

**1.** Explain two limitations of using a flat file to store data, compared with a relational database. **[4]**

> A music school in Quatre Bornes uses a relational database with three tables:
> 
> STUDENT(StudentID, SName, Phone)
> TEACHER(TeacherID, TName, Instrument)
> LESSON(LessonID, StudentID, TeacherID, LessonDate)

**2.** (a) Identify the foreign keys in the LESSON table. [1]
(b) State the relationship between STUDENT and LESSON and explain your answer. [2] **[3]**

**3.** TeacherID is always 3 characters, for example T03. TName is up to 30 characters and Instrument is up to 20 characters. Write the SQL script to create the TEACHER table. **[4]**

**4.** Write an SQL query to display the name of each student and the date of each of their lessons with the teacher whose ID is T03. The results must be in date order, earliest first. **[4]**

> A hardware shop in Rose-Belle stores orders in one unnormalised table:
> 
> ORDER(OrderID, OrderDate, CustomerID, CustomerName, ItemCode, ItemDescription, Quantity)
> 
> One order can contain many items, so ItemCode, ItemDescription and Quantity repeat for each order. Each item can appear on many orders.

**5.** Normalise this data to Third Normal Form (3NF). Show the tables at each stage and give the primary key of each table. **[6]**

---
Real past papers and mark schemes: https://www.cambridgeinternational.org/programmes-and-qualifications/cambridge-international-as-and-a-level-computer-science-9618/past-papers/