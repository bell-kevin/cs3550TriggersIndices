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
