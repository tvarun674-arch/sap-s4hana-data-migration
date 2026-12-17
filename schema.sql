create table if not exists cases(id integer primary key,
legacy_id integer not null check(legacy_id>=0),
tax_key integer not null check(tax_key>=0),
company integer not null check(company>=0),
source_balance integer not null check(source_balance>=0),
target_balance integer not null check(target_balance>=0));
create table if not exists changes(stamp text, case_id int, action text, payload text);
create trigger if not exists log_insert after insert on cases
begin
  insert into changes values(datetime('now'),new.id,'insert',json_array(new.legacy_id,new.tax_key,new.company,new.source_balance,new.target_balance));
end;
create trigger if not exists log_update after update on cases
begin
  insert into changes values(datetime('now'),new.id,'update',json_array(new.legacy_id,new.tax_key,new.company,new.source_balance,new.target_balance));
end;
create view if not exists report as
with stage as (select *,count(*) over(partition by tax_key) hits,count(*) over(partition by legacy_id) ids from cases)
select *,printf('BP%010d',legacy_id) partner,target_balance-source_balance delta,
case when company=0 or tax_key=0 or legacy_id=0 then 'Missing key' when hits>1 or ids>1 then 'Duplicate' when target_balance<>source_balance then 'Mismatch' else 'Ready' end status from stage;
