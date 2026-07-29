create database sqlpractice

use sqlpractice


CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    Email VARCHAR(100)
)

INSERT INTO Customers VALUES
(1,'  Alice Johnson  ','alice@gmail.com'),
(2,'Bob Smith','bob@yahoo.com'),
(3,'Charlie Brown','charlie@gmail.com'),
(4,'David Lee','david@hotmail.com'),
(5,'Eva Green','eva@gmail.com'),
(6,'Frank White','frank@outlook.com'),
(7,'Grace Miller','grace@gmail.com'),
(8,'Henry Wilson','henry@yahoo.com');

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    Amount DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

INSERT INTO Orders VALUES
(101,1,'2026-06-20',2500),
(102,1,'2026-06-25',1800),
(103,2,'2026-05-15',3500),
(104,3,'2026-06-10',1200),
(105,3,'2026-06-28',4500),
(106,5,'2026-04-10',6000),
(107,7,'2026-06-15',3200);

CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(100)
);

INSERT INTO Departments VALUES
(1,'HR'),
(2,'IT'),
(3,'Finance'),
(4,'Sales');

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(100),
    Salary INT,
    DepartmentID INT,
    ManagerID INT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

INSERT INTO Employees VALUES
(1,'John',90000,2,NULL),
(2,'Emma',85000,2,1),
(3,'Chris',65000,2,1),
(4,'Sophia',95000,3,NULL),
(5,'Daniel',70000,3,4),
(6,'Olivia',50000,3,4),
(7,'James',45000,1,NULL),
(8,'Lucas',40000,1,7),
(9,'Mia',75000,4,NULL),
(10,'Noah',82000,4,9),
(11,'Liam',60000,4,9),
(12,'Ava',60000,4,9);

select * from Customers
select * from Orders
select * from Departments
select * from Employees

---customers with atleast 1 orders---

select C.CustomerName,count(OrderId) as totalcount
from Customers C
inner join 
Orders O on C.CustomerID = O.CustomerID
Group by C.CustomerName
order by totalcount desc

---customers with no orders---

select C.CustomerName
from Customers C
left join 
Orders O on C.CustomerID = O.CustomerID
where OrderID is Null

---dept having avg salary > 60000---

select DepartmentName,avg(Salary) as avg_sal
from Departments D
inner join
Employees E on D.DepartmentID = E.DepartmentID
group by DepartmentName
having avg(Salary) > 60000
order by avg_sal desc

---emp who earn more than avg dept salary---

select EmployeeName,Salary,DepartmentID
from Employees E where Salary >
(select avg(salary)
from Employees
where DepartmentID = E.DepartmentID)

--- classify emp as high,med,low earner---

select EmployeeName,Salary,
CASE
when Salary >=80000 then 'high'
when Salary between 50000 and 80000 then 'medium'
else 'low' end
as sal_range
from Employees

---row num on each dept on sal basis---
select DepartmentName,EmployeeName,Salary,
ROW_NUMBER() over (partition by E.DepartmentID order by Salary desc)
as row_num
from Employees E
inner join Departments D
on E.DepartmentID = D.DepartmentID

---all dept higher salaried emp---

with high_salary as
(select EmployeeName,DepartmentName,Salary,
ROW_NUMBER() over (partition by E.DepartmentID order by Salary desc)
as row_num
from Employees E
inner join Departments D
on E.DepartmentID = D.DepartmentID)
select EmployeeName,DepartmentName,Salary from high_salary where row_num = 1

---difference b/w rank,dense_rank,rownumber---

select EmployeeName,Salary,
rank() over(order by Salary desc)as rank_num,
dense_rank() over(order by Salary desc)as denserank_num,
ROW_NUMBER() over(order by Salary desc)as rownum
from Employees

---orders in the last 30 days---

select * from Orders
where OrderDate >= cast(dateadd(day,-30,getdate()) as date)

--- customers who did not order in the last 30 days or ever---

select CustomerName,C.CustomerID from Customers C
where not exists
(select * from Orders O
where O.CustomerID = C.CustomerID
and OrderDate >= dateadd(day,-30,getdate()))

---find all @gmail.com customers also trim spaces from name---

select trim(CustomerName) as [clean name],Email
from Customers where
Email like '%@gmail.com'

---month over month revenue growth---

with monthlyrevenue as 
(select month(OrderDate) as month_,sum(Amount) as revenue
from Orders
group by month(OrderDate))
select * ,lag(revenue) over(order by month_)as prev_mon_revenue,
lead(revenue)over (order by month_)as nex_mon_rev
from monthlyrevenue

---top 2 highest paid emp by dept---

with highemp as
(select *,DENSE_RANK()over(partition by DepartmentID order by Salary desc) as RN
from Employees)
select * from highemp where RN <=2

---emp who earn more than their manager---

select e.EmployeeName,e.Salary as emp_salary,
m.EmployeeName as man_name,m.Salary as man_salary
from Employees e
join Employees m
on e.ManagerID = m.EmployeeID
where e.Salary > M.Salary

---running total of sales by date---

select OrderID,OrderDate,Amount,sum(Amount) 
over (order by Orderdate) as running_total
from Orders

---order details with customer name ---

select OrderId,OrderDate,Amount,CustomerName
from Orders O
join Customers C on O.CustomerID = C.CustomerID
order by OrderDate desc
