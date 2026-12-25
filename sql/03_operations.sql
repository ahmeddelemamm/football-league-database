use football_league;
go

-- Show all rows from every table (14 tables)
select * from appearances
select * from cards
select * from clubs
select * from coaches
select * from contracts
select * from goals
select * from matches
select * from persons
select * from player_positions
select * from players
select * from referees
select * from season_clubs
select * from seasons
select * from stadiums

-- People who are two-footed players (using a subquery)
select * 
from PERSONS p
where p.Person_ID in (
		select p.Player_ID
		from PLAYERS p
		where p.Preferred_Foot ='both'
		)

-- Same result using a join, with selected columns only (ID, name, birthdate, nationality)
select p.person_id , p.firstname , p.lastname , p.birthdate , p.nationality
from persons p inner join players p1 on p.person_id = p1.player_id 
where p1.preferred_foot = 'both'

-- Right-footed players
select * 
from PERSONS p
where p.Person_ID in (
		select p.Player_ID
		from PLAYERS p
		where p.Preferred_Foot ='right'
		)

-- Left-footed players
select * 
from PERSONS p
where p.Person_ID in (
		select p.Player_ID
		from PLAYERS p
		where p.Preferred_Foot ='left'
		)

-- Number of goals scored by each player
select pr.Person_ID ,pr.FirstName,pr.LastName ,COUNT(pr.Person_ID) as no_of_goals
from GOALS g join PLAYERS p
on g.Scorer_ID=p.Player_ID
join PERSONS pr
on pr.Person_ID=p.Player_ID
where g.GoalType <> 'Own Goal'
group by pr.Person_ID ,pr.FirstName,pr.LastName

-- Number of assists made by each player
select pr.Person_ID ,pr.FirstName,pr.LastName ,COUNT(pr.Person_ID) as no_of_assist
from GOALS g join PLAYERS p
on g.Assist_ID=p.Player_ID
join PERSONS pr
on pr.Person_ID=p.Player_ID
group by pr.Person_ID ,pr.FirstName,pr.LastName

-- Player name, club, and salary, sorted from highest to lowest salary
select pr.FirstName,pr.LastName,ClubName,Salary
from PERSONS pr join PLAYERS p
on pr.Person_ID = p.Player_ID
join CONTRACTS c on c.Player_ID=p.Player_ID
join CLUBS cb on cb.Club_ID = c.Club_ID 
order by c.Salary desc

-- Person data for the highest-paid player (including ties)
select * 
from PERSONS pr
where pr.Person_ID in (
		select top 1 with ties pr.Person_ID
		from PERSONS pr join PLAYERS p
		on pr.Person_ID = p.Player_ID
		join CONTRACTS c on c.Player_ID=p.Player_ID
		join CLUBS cb on cb.Club_ID = c.Club_ID 
		order by c.Salary desc
		)

-- Average salary per club
select cb.ClubName,cast(avg(c.Salary * 1.0) as decimal(12,2)) avr_salary
from PERSONS pr join PLAYERS p
on pr.Person_ID = p.Player_ID
join CONTRACTS c on c.Player_ID=p.Player_ID
join CLUBS cb on cb.Club_ID = c.Club_ID 
group by cb.ClubName

-- Number of wins per club (played matches only), highest first
select c.club_id,c.clubname,count(m.match_id) as wins
from clubs c left join matches m
        on  m.status = 'Played'
        and ((m.home_club_id = c.club_id and m.homegoals > m.awaygoals)
                 or (m.away_club_id = c.club_id and m.awaygoals > m.homegoals))
group by c.club_id, c.clubname
order by wins desc;

-- Number of losses per club, highest first
select c.club_id,c.clubname,count(m.match_id) as losses
from clubs c left join matches m
        on  m.status = 'Played'
        and ((m.home_club_id = c.club_id and m.homegoals < m.awaygoals)
                 or (m.away_club_id = c.club_id and m.awaygoals < m.homegoals))
group by c.club_id, c.clubname
order by losses desc;

-- Number of draws per club, highest first
select c.club_id,c.clubname,count(m.match_id) as draws
from clubs c left join matches m
        on  m.status = 'Played'
        and ((m.home_club_id = c.club_id and m.homegoals = m.awaygoals)
                 or (m.away_club_id = c.club_id and m.awaygoals = m.homegoals))
group by c.club_id, c.clubname
order by draws desc;

-- Matches that have not been played yet (Scheduled)
select *
from matches
where status = 'Scheduled'

-- Contracts with salary above 30000
select *
from contracts
where salary > 30000

-- Distinct nationalities (no duplicates)
select distinct nationality
from persons;

-- People whose first name starts with 'A'
select *
from persons
where firstname like 'A%'

-- Clubs located in Tanta
select *
from clubs
where city = 'Tanta'

-- Monthly and annual salary per contract, sorted by annual salary descending
select player_id, salary, salary * 12 as annualsalary
from contracts
order by annualsalary desc

-- Minimum, maximum, average, and total salary across all contracts
select min(salary) as minimumsalary,
       max(salary) as maximumsalary,
       avg(salary) as averagesalary,
       sum(salary) as totalsalary
from contracts;

-- Each player with their name and the club they are contracted with
select p.player_id, n.firstname, n.lastname, c.clubname
from players p
join persons n
on p.player_id = n.person_id
join contracts ct
on ct.player_id = p.player_id
join clubs c
on c.club_id = ct.club_id;

-- Players whose salary is above the average salary
select player_id, salary
from contracts
where salary > (
    select avg(salary)
    from contracts
)

-- Number of yellow cards shown in matches officiated by each referee
select m.referee_id,pr.firstname,pr.lastname,COUNT(card_id) as no_of_yellow_cards
from matches m
join cards c on c.match_id = m.match_id
join persons pr on pr.person_id =m.referee_id
where c.cardtype='yellow'
group by m.referee_id,pr.firstname,pr.lastname

-- Players who have not scored any goal
select player_id,pr.firstname,pr.lastname
from players,persons pr
where player_id not in (
    select scorer_id
    from goals
    where goaltype <> 'Own Goal'
)
and players.player_id = pr.person_id

-- Clubs that played in season 1 or season 2 (union removes duplicates)
select club_id
from season_clubs
where season_id = 1
union
select club_id
from season_clubs
where season_id = 2;

-- Result of each match: Home Win / Away Win / Draw, or its status if not played
select match_id,
       case
           when status <> 'Played' then status
           when homegoals > awaygoals then 'Home Win'
           when homegoals < awaygoals then 'Away Win'
           else 'Draw'
       end as result
from matches;

-- If club 3 exists, show its contracts; otherwise print 'Club not found'
declare @club int = 3;
if @club in (
    select c.club_id
    from clubs c
)
    select *
    from contracts
    where club_id = @club;
else
    print 'Club not found'

-- Stored procedure: list a club's players (name, shirt number, salary) or print a message if the club does not exist
go
create procedure getclubplayers @club_id int
as
if exists (select 1 from clubs where club_id = @club_id)
    begin
        select p.player_id, n.firstname, n.lastname,
           ct.shirtnumber, ct.salary
        from players p
        join persons n
             on p.player_id = n.person_id
        join contracts ct
            on ct.player_id = p.player_id
        where club_id=@club_id
    end
else 
    print 'club not found'
go

-- Run the procedure: club 1 returns its players, club 10 prints 'club not found'
exec getclubplayers 1
exec getclubplayers 10

-- Stored procedure: update the salary of a specific contract
go
create procedure updateplayersalary @contract_id int, @salary decimal(12, 2)
as
begin
    update contracts
    set salary = @salary
    where contract_id = @contract_id;
end
go

-- Set the salary of contract 31 to 12500
exec updateplayersalary 31,12500

-- Trigger: blocks any insert on clubs and prints a message instead
go
create trigger protectclubs
on clubs
instead of insert
as
begin
    print 'you should disable trigger to insert'
end;
go

-- Disable the trigger so inserts are allowed
disable trigger protectclubs on clubs
go
-- Re-enable the trigger
enable trigger protectclubs on clubs
go

-- Try to insert Al Ahly (blocked and prints the message if the trigger is enabled)
insert into clubs(club_id,clubname,city,foundedyear,stadium_id)
values (7,'Al Ahly','Cairo',1911,99)

-- Remove the demo trigger
drop trigger protectclubs
go

-- Delete club 7
delete from clubs
where clubs.club_id=7

-- Show all clubs after the changes
select * from clubs

-- Transaction: insert a stadium, update its capacity to 6000, display it, then commit
begin transaction;
insert into stadiums
values (99, 'Training Stadium', 'Tanta', 5000);
update stadiums
set capacity = 6000
where stadium_id = 99;
select *
from stadiums
where stadium_id = 99;
commit transaction;
go

-- Delete the training stadium (ID 99)
delete from stadiums
where stadium_id = 99;