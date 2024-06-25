CREATE DATABASE sample;








-- This Transact-SQL script creates all tables that are used
-- in the book "SQL Server 2016: A Beginner's guide".
-- It loads also all data in the four existing tables.

-- NOTE, please !!
-- Create first the database (sample), using CREATE DATABASE statement 

USE sample;
CREATE TABLE employee  (emp_no INTEGER NOT NULL, 
                        emp_fname CHAR(20) NOT NULL,
                        emp_lname CHAR(20) NOT NULL,
                        dept_no CHAR(4) NULL);

CREATE TABLE department(dept_no CHAR(4) NOT NULL,
                        dept_name CHAR(25) NOT NULL,
                        location CHAR(30) NULL);

CREATE TABLE project   (project_no CHAR(4) NOT NULL,
                        project_name CHAR(15) NOT NULL,
                        budget FLOAT NULL);

CREATE TABLE works_on	(emp_no INTEGER NOT NULL,
                        project_no CHAR(4) NOT NULL,
                        job CHAR (15) NULL,
                        enter_date DATE NULL);

insert into employee values(25348, 'Matthew', 'Smith',    'd3');
insert into employee values(10102, 'Ann',     'Jones',    'd3');
insert into employee values(18316, 'John',    'Barrimore','d1');
insert into employee values(29346, 'James',   'James',    'd2');
insert into employee values(9031,  'Elke',    'Hansel',   'd2');
insert into employee values(2581,  'Elsa',    'Bertoni',  'd2');
insert into employee values(28559, 'Sybill',  'Moser',    'd1');

insert into department values ('d1', 'Research',   'Dallas');
insert into department values ('d2', 'Accounting', 'Seattle');
insert into department values ('d3', 'Marketing',  'Dallas');

insert into project values ('p1', 'Apollo', 120000.00);
insert into project values ('p2', 'Gemini', 95000.00);
insert into project values ('p3', 'Mercury', 186500.00);

insert into works_on values (10102, 'p1',  'Analyst',   '2006.10.1');
insert into works_on values (10102, 'p3',  'Manager',   '2008.1.1');
insert into works_on values (25348, 'p2',  'Clerk',     '2007.2.15');
insert into works_on values (18316, 'p2',  NULL,        '2007.6.1');
insert into works_on values (29346, 'p2',  NULL,        '2006.12.15');
insert into works_on values (2581,  'p3',  'Analyst',   '2007.10.15');
insert into works_on values (9031,  'p1',  'Manager',   '2007.4.15');
insert into works_on values (28559, 'p1',  NULL,        '2007.8.1');
insert into works_on values (28559, 'p2',  'Clerk',     '2008.2.1')
insert into works_on values (9031,  'p3',  'Clerk',     '2006.11.15');  
insert into works_on values (29346, 'p1',  'Clerk',     '2007.1.4');












/* DML trigger application area 1
creating audit trails.
(1) Create an audit trail table
(2) Enter entries into audit trail table upon update, delete and insert
Whenever budget gets updated in the project table,
we want to keep track of old values, recent value, user who performed the action
and
time when the action was performed.
*/
use sample
GO
create table audit_budget
(project_no char(4) NULL,
user_name char(16) NULL,
date Datetime NULL,
budget_old float NULL,
budget_new float NULL);
GO
use sample
GO
create trigger modify_budget
on project AFTER UPDATE
as
If UPDATE (budget)
Begin
declare @budget_old float
declare @budget_new float
declare @project_number char(4)
select @budget_old = (select budget from deleted)
select @budget_new = (select budget from inserted)
select @project_number = (select project_no from deleted)
/*
set @budget_old = (select budget from deleted)
set @budget_new = (select budget from inserted)
set @project_no = (select project_no from inserted) -- or deleted
*/
insert into audit_budget values (@project_number, USER_NAME(),GETDATE(),
@budget_old, @budget_new)
end
GO
update project
set budget = 190000
where project_no = 'p3'
update project
set budget = 186500
where project_no = 'p3'


/* 

(1 row affected)

(1 row affected)

(1 row affected)

(1 row affected)

Completion time: 2024-06-25T15:44:30.0397163-06:00
*/






/* DML trigger application area 2
creating business rules.
Trigger total_budget tests every modification of the budget and
allows only those modifications where the modification does not increase
the sum of all budgets by more than 50%.
Otherwise the update is rolled back.
Example: budget for p1, p2 and p3 are 1000$ each
we are allowed to increase budget of any project upto 4500 (50% of 3000)
Roll back transaction if a user tries to update budget of p3 to 5000
*/
use sample;
GO
create trigger total_budget
on project AFTER UPDATE
as
if update(budget)
begin
declare @sum_old1 float
declare @sum_old2 float
declare @sum_new float
select @sum_new = (select sum(budget) from inserted)
select @sum_old1 = (select sum(p.budget)
from project p
where p.project_no not in (select d.project_no
from deleted d)
)
select @sum_old2 = (select sum(budget) from deleted)
if @sum_new > (@sum_old1 + @sum_old2) * 1.5
begin
print 'no modification of budget'
rollback transaction
end
else
print 'The modification of budget executed'
end
GO
/*
Testing the trigger:
*/
update project
set budget = 1000000
where project_no = 'p2'



/*

(1 row affected)
no modification of budget
Msg 3609, Level 16, State 1, Line 44
The transaction ended in the trigger. The batch has been aborted.

Completion time: 2024-06-25T15:45:45.2813216-06:00







  Certainly! Let's break down the DML trigger you've provided and explain its purpose:

1. **Trigger Purpose**:
   - The trigger named `total_budget` is designed to enforce a business rule related to budget modifications.
   - It activates after an `UPDATE` operation on the `project` table.

2. **Business Rule**:
   - The trigger ensures that any budget modification does not increase the total sum of all budgets by more than 50%.
   - For example, if the initial budgets for projects 'p1,' 'p2,' and 'p3' are $1000 each, the total initial budget is $3000.
   - The trigger allows budget increases up to 50% of this total (i.e., up to $4500).

3. **Implementation**:
   - The trigger calculates the sum of budgets before and after the modification.
   - If the new total budget exceeds 150% of the original total budget, the trigger rolls back the transaction (cancels the update).
   - Otherwise, it allows the budget modification to proceed.

4. **Testing**:
   - You've provided an example where the budget for project 'p2' is updated to $1,000,000.
   - Since this exceeds the allowed 50% increase (which would be $4500), the trigger rolls back the transaction.

5. **Output**:
   - The message "no modification of budget" indicates that the update was blocked due to the business rule.
   - The error message "Msg 3609, Level 16, State 1, Line 44. The transaction ended in the trigger. The batch has been aborted." confirms the rollback.

Remember that DML triggers are powerful tools for enforcing business rules and maintaining data integrity. If you have any further questions or need additional assistance, feel free to ask! 😊¹²

Source: Conversation with Copilot, 6/25/2024
(1) DML Triggers - SQL Server | Microsoft Learn. https://learn.microsoft.com/en-us/sql/relational-databases/triggers/dml-triggers?view=sql-server-ver16.
(2) Create a DML Trigger in SQL Server - Database.Guide. https://database.guide/create-a-dml-trigger-in-sql-server/.
(3) How to write triggers to enforce business rules? - Stack Overflow. https://stackoverflow.com/questions/56312792/how-to-write-triggers-to-enforce-business-rules.
*/





/*
Trigger as integrity constraint
When an employee number is updated into works_on table
we want to ensure that the corrosponding employee
exists in employee table.
*/
/*
Usage of referential integritiy trigger
*/
-- inner join inserted table with employee table
-- select count(*) = 0 rollback transaction.
use sample;
GO
create trigger works_integrity
on works_on
AFTER UPDATE
as
if update(emp_no)
begin
if(select count(*) from employee
inner join inserted on employee.emp_no = inserted.emp_no) = 0
begin
print 'Rollback Transaction. No rows modified.';
rollback transaction;
end
else
print 'Transaction is sucessful. Rows modified.'
end
GO
select * from employee
select * from works_on
-- inserted: 12, p1, anayst, date ; 12, p3, Manager, date
-- deleted: 10102, p1, anayst, date ; 10102, p3, Manager, date
GO
update works_on set emp_no = 13 where emp_no = 12
GO
/*
More integrity constraint trigger checks
when employee number gets updated, we don't want update to take place
if there exists an entry in works_on table
*/
USE sample;
GO
create trigger refint_workson2
on employee
AFTER UPDATE
as
if update(emp_no)
begin
if( select count(*) from works_on
inner join deleted on works_on.emp_no = deleted.emp_no ) > 0
begin
print 'no modificaiton or update on rows. rollback transaction.'
rollback transaction
end
else
print 'rows modified successfully.'
end
GO
/* checking trigger */
update employee set emp_no = 4 where emp_no = 18316
-- inserted: 4, John, Barrimore, d1
-- deleted : 18316, John, Barrimore, d1
-- algorithm:
-- join deleted table with works_on table
-- if count > 0 rollback
-- else allow the transaction.

/*

(7 rows affected)

(11 rows affected)
Rollback Transaction. No rows modified.
Msg 3609, Level 16, State 1, Line 36
The transaction ended in the trigger. The batch has been aborted.
no modificaiton or update on rows. rollback transaction.
Msg 3609, Level 16, State 1, Line 62
The transaction ended in the trigger. The batch has been aborted.

Completion time: 2024-06-25T15:52:17.9311022-06:00
*/
